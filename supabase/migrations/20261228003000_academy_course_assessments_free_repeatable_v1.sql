-- Course assessments are free, repeatable learning checks, not professional certification exams.
create or replace function public.academy_exam_eligibility(p_exam_id uuid)
returns jsonb language plpgsql stable security definer set search_path = ''
as $function$
declare
  v_user uuid := auth.uid();
  v_exam public.exams%rowtype;
  v_course_completed boolean := false;
  v_active_attempt boolean := false;
begin
  if v_user is null then raise exception 'Sign in required'; end if;
  select * into v_exam from public.exams where id=p_exam_id and is_published=true;
  if not found then
    return jsonb_build_object('eligible',false,'reason','Course knowledge check is not available');
  end if;
  select exists(select 1 from public.enrollments where course_id=v_exam.course_id and learner_id=v_user and status='completed')
  into v_course_completed;
  select exists(
    select 1 from public.exam_attempts a
    where a.exam_id=p_exam_id and a.learner_id=v_user and a.status='in_progress'
      and a.started_at + make_interval(mins=>v_exam.duration_minutes)>now()
  ) into v_active_attempt;
  return jsonb_build_object(
    'eligible',v_course_completed and not v_active_attempt,
    'course_completed',v_course_completed,
    'active_attempt',v_active_attempt,
    'free_and_repeatable',true,
    'reason',case
      when not v_course_completed then 'Complete the course before starting its knowledge check'
      when v_active_attempt then 'A course knowledge-check attempt is already in progress'
      else null end
  );
end $function$;

create or replace function public.academy_exam_start(p_exam_id uuid)
returns jsonb language plpgsql security definer set search_path = ''
as $function$
declare
  v_user uuid:=auth.uid();
  v_exam public.exams%rowtype;
  v_attempt uuid;
  v_questions jsonb;
  v_bank_count integer;
  v_question_ids uuid[];
begin
  if v_user is null then raise exception 'Sign in required'; end if;
  select * into v_exam from public.exams where id=p_exam_id and is_published=true;
  if not found then raise exception 'Course knowledge check is not available'; end if;
  if not exists(
    select 1 from public.enrollments e
    where e.course_id=v_exam.course_id and e.learner_id=v_user and e.status='completed'
  ) then raise exception 'Complete the course before starting its knowledge check'; end if;

  update public.exam_attempts a
  set status='expired',submitted_at=now(),answers='{}'::jsonb
  where a.exam_id=p_exam_id and a.learner_id=v_user and a.status='in_progress'
    and exists(select 1 from public.exams e where e.id=a.exam_id
      and a.started_at + make_interval(mins=>e.duration_minutes)<=now());

  if exists(select 1 from public.exam_attempts a
    where a.exam_id=p_exam_id and a.learner_id=v_user and a.status='in_progress')
  then raise exception 'A course knowledge-check attempt is already in progress'; end if;

  select count(*) into v_bank_count from public.exam_questions where exam_id=p_exam_id;
  if v_bank_count<20 then raise exception 'The course knowledge-check bank is not ready'; end if;

  select array_agg(x.id order by x.random_order) into v_question_ids
  from (select id,row_number() over(order by random()) random_order
    from public.exam_questions where exam_id=p_exam_id order by random() limit 15) x;
  if coalesce(array_length(v_question_ids,1),0)<>15 then
    raise exception 'Unable to prepare the course knowledge check';
  end if;

  insert into public.exam_attempts(exam_id,learner_id,status,answers,question_ids)
  values(p_exam_id,v_user,'in_progress','{}'::jsonb,v_question_ids) returning id into v_attempt;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id',q.id,'prompt',q.prompt,'options',q.options,'points',q.points
  ) order by array_position(v_question_ids,q.id)),'[]'::jsonb)
  into v_questions from public.exam_questions q where q.id=any(v_question_ids);

  insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
  values(v_user,'course_knowledge_check.started','exam_attempt',v_attempt::text,
    jsonb_build_object('exam_id',p_exam_id,'question_count',15,'free_and_repeatable',true));

  return jsonb_build_object(
    'attempt_id',v_attempt,'duration_minutes',v_exam.duration_minutes,
    'questions',v_questions,'question_bank_size',v_bank_count,
    'assessment_type','course_knowledge_check','professional_certification',false
  );
end $function$;

create or replace function public.academy_exam_submit(p_attempt_id uuid,p_answers jsonb)
returns jsonb language plpgsql security definer set search_path = ''
as $function$
declare
  v_user uuid:=auth.uid();
  v_attempt public.exam_attempts%rowtype;
  v_exam public.exams%rowtype;
  v_q record;
  v_total numeric:=0;
  v_earned numeric:=0;
  v_score numeric;
  v_passed boolean;
begin
  if v_user is null then raise exception 'Sign in required'; end if;
  if p_answers is null or jsonb_typeof(p_answers)<>'object' then raise exception 'Answers must be an object'; end if;

  select * into v_attempt from public.exam_attempts
  where id=p_attempt_id and learner_id=v_user for update;
  if not found or v_attempt.status<>'in_progress' then
    raise exception 'Active course knowledge-check attempt not found';
  end if;
  select * into v_exam from public.exams where id=v_attempt.exam_id;

  if now()>v_attempt.started_at+make_interval(mins=>v_exam.duration_minutes) then
    update public.exam_attempts set status='expired',submitted_at=now(),answers='{}'::jsonb where id=p_attempt_id;
    insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
    values(v_user,'course_knowledge_check.expired','exam_attempt',p_attempt_id::text,'{}'::jsonb);
    return jsonb_build_object('expired',true,'passed',false,'professional_certification',false,
      'message','The time limit expired. You may start another free knowledge check.');
  end if;

  if coalesce(array_length(v_attempt.question_ids,1),0)<>15 then
    raise exception 'Knowledge-check question selection is invalid';
  end if;
  if exists(select 1 from jsonb_object_keys(p_answers) k
    where not (k=any(select unnest(v_attempt.question_ids)::text)))
  then raise exception 'Submission contains an answer for a question not assigned to this attempt'; end if;

  for v_q in select id,answer_key,points from public.exam_questions where id=any(v_attempt.question_ids)
  loop
    v_total:=v_total+v_q.points;
    if p_answers ? v_q.id::text and p_answers->>v_q.id::text=v_q.answer_key->>'correct'
    then v_earned:=v_earned+v_q.points; end if;
  end loop;
  if v_total=0 then raise exception 'Knowledge check has no valid questions'; end if;

  v_score:=round((v_earned/v_total)*100,2);
  v_passed:=v_score>=v_exam.pass_mark;
  update public.exam_attempts set status='graded',submitted_at=now(),score=v_score,
    passed=v_passed,answers=p_answers where id=p_attempt_id;

  insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
  values(v_user,'course_knowledge_check.submitted','exam_attempt',p_attempt_id::text,
    jsonb_build_object('score',v_score,'passed',v_passed,
      'question_count',array_length(v_attempt.question_ids,1),'professional_certification',false));

  return jsonb_build_object(
    'score',v_score,'passed',v_passed,'pass_mark',v_exam.pass_mark,
    'professional_certification',false,
    'message',case when v_passed
      then 'You passed the course knowledge check. This is a learning assessment, not a professional certification.'
      else 'Review the course material and retake this free knowledge check whenever you are ready.' end,
    'certificate_number',null,'certificate_id',null,'verification_token',null
  );
end $function$;

revoke all on function public.academy_exam_eligibility(uuid) from public,anon;
revoke all on function public.academy_exam_start(uuid) from public,anon;
revoke all on function public.academy_exam_submit(uuid,jsonb) from public,anon;
grant execute on function public.academy_exam_eligibility(uuid) to authenticated;
grant execute on function public.academy_exam_start(uuid) to authenticated;
grant execute on function public.academy_exam_submit(uuid,jsonb) to authenticated;
