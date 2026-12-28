-- Tighten answer-option validation and ensure learner submissions select a real option.
create or replace function public.academy_submit_unit_quiz(p_unit_id uuid,p_answers jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_uid uuid:=auth.uid(); v_count integer; v_correct integer:=0; v_score numeric(5,2); v_feedback jsonb; v_attempt_id uuid;
begin
 if v_uid is null then raise exception 'Authentication required'; end if;
 if jsonb_typeof(p_answers)<>'object' then raise exception 'Answers must be an object'; end if;
 if not exists(select 1 from public.academy_lesson_units u join public.lessons l on l.id=u.lesson_id join public.course_modules m on m.id=l.module_id join public.courses c on c.id=m.course_id
 where u.id=p_unit_id and u.status='published' and c.status='published' and (l.is_preview=true or exists(select 1 from public.enrollments e where e.course_id=c.id and e.learner_id=v_uid and e.status in ('active','completed'))))
 then raise exception 'Unit is unavailable'; end if;
 select count(*) into v_count from public.academy_unit_questions q join private.academy_unit_answer_keys k on k.question_id=q.id where q.unit_id=p_unit_id and q.status='published';
 if v_count=0 then raise exception 'This unit assessment is not available yet'; end if;
 if (select count(*) from jsonb_object_keys(p_answers))<>v_count then raise exception 'Submit an answer for every published question'; end if;
 if exists(select 1 from jsonb_each_text(p_answers) a where not exists(select 1 from public.academy_unit_questions q,jsonb_array_elements(q.options) opt where q.id::text=a.key and q.unit_id=p_unit_id and q.status='published' and opt->>'key'=a.value))
 then raise exception 'An answer selection is invalid'; end if;
 select count(*) into v_correct from public.academy_unit_questions q join private.academy_unit_answer_keys k on k.question_id=q.id join jsonb_each_text(p_answers) a on a.key=q.id::text and a.value=k.answer_key where q.unit_id=p_unit_id and q.status='published';
 v_score:=round((v_correct::numeric/v_count::numeric)*100,2);
 select jsonb_agg(jsonb_build_object('question_id',q.id,'correct',coalesce(a.value=k.answer_key,false),'correct_option',k.answer_key,'explanation',k.explanation,'option_explanations',k.option_explanations) order by q.question_order) into v_feedback
 from public.academy_unit_questions q join private.academy_unit_answer_keys k on k.question_id=q.id left join jsonb_each_text(p_answers) a on a.key=q.id::text where q.unit_id=p_unit_id and q.status='published';
 insert into public.academy_unit_quiz_attempts(unit_id,learner_id,answers,score,question_count,correct_count,feedback) values(p_unit_id,v_uid,p_answers,v_score,v_count,v_correct,v_feedback) returning id into v_attempt_id;
 return jsonb_build_object('attempt_id',v_attempt_id,'score',v_score,'correct_count',v_correct,'question_count',v_count,'passed',v_score>=70,'feedback',v_feedback);
end; $$;
revoke all on function public.academy_submit_unit_quiz(uuid,jsonb) from public,anon;
grant execute on function public.academy_submit_unit_quiz(uuid,jsonb) to authenticated;

create or replace function public.academy_admin_save_lesson_unit(p_lesson_id uuid,p_unit jsonb,p_questions jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_unit_id uuid; v_q jsonb; v_question_id uuid; v_saved integer:=0;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if jsonb_typeof(p_unit)<>'object' or jsonb_typeof(p_questions)<>'array' then raise exception 'Invalid unit payload'; end if;
 if length(trim(coalesce(p_unit->>'title','')))<8 or length(trim(coalesce(p_unit->>'content_md','')))<300 then raise exception 'Unit title or instructional content is too short'; end if;
 if jsonb_array_length(p_questions)<3 then raise exception 'Each unit requires at least three assessment questions'; end if;
 if not exists(select 1 from public.lessons where id=p_lesson_id) then raise exception 'Lesson not found'; end if;
 insert into public.academy_lesson_units(lesson_id,unit_order,title,learning_objectives,content_md,estimated_minutes,status)
 values(p_lesson_id,(p_unit->>'unit_order')::int,left(trim(p_unit->>'title'),180),coalesce(array(select jsonb_array_elements_text(coalesce(p_unit->'learning_objectives','[]'::jsonb))),'{}'),
 trim(p_unit->>'content_md'),greatest(5,least(180,coalesce((p_unit->>'estimated_minutes')::int,15))),'in_review')
 on conflict(lesson_id,unit_order) do update set title=excluded.title,learning_objectives=excluded.learning_objectives,content_md=excluded.content_md,estimated_minutes=excluded.estimated_minutes,status='in_review',updated_at=now()
 returning id into v_unit_id;
 for v_q in select value from jsonb_array_elements(p_questions) loop
  if length(trim(coalesce(v_q->>'prompt','')))<30 or jsonb_typeof(v_q->'options')<>'array' or jsonb_array_length(v_q->'options')<3
  or v_q->>'answer_key' not in ('A','B','C','D','E','F') or length(trim(coalesce(v_q->>'explanation','')))<40
  or not exists(select 1 from jsonb_array_elements(v_q->'options') opt where opt->>'key'=v_q->>'answer_key' and length(trim(coalesce(opt->>'text','')))>0)
  or exists(select 1 from jsonb_array_elements(v_q->'options') opt where opt->>'key' not in ('A','B','C','D','E','F') or length(trim(coalesce(opt->>'text','')))=0)
  then raise exception 'Each question needs unique keyed answer options, a valid correct option and explanatory rationale'; end if;
  insert into public.academy_unit_questions(unit_id,question_order,prompt,options,difficulty,status)
  values(v_unit_id,coalesce((v_q->>'question_order')::int,v_saved+1),trim(v_q->>'prompt'),v_q->'options',coalesce(v_q->>'difficulty','application'),'in_review')
  on conflict(unit_id,question_order) do update set prompt=excluded.prompt,options=excluded.options,difficulty=excluded.difficulty,status='in_review',updated_at=now() returning id into v_question_id;
  insert into private.academy_unit_answer_keys(question_id,answer_key,explanation,option_explanations,reviewed_by,reviewed_at)
  values(v_question_id,v_q->>'answer_key',trim(v_q->>'explanation'),coalesce(v_q->'option_explanations','{}'::jsonb),null,null)
  on conflict(question_id) do update set answer_key=excluded.answer_key,explanation=excluded.explanation,option_explanations=excluded.option_explanations,reviewed_by=null,reviewed_at=null,updated_at=now();
  v_saved:=v_saved+1;
 end loop;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata) values(auth.uid(),'lesson.unit.saved','lesson_unit',v_unit_id::text,jsonb_build_object('questions_saved',v_saved,'status','in_review'));
 return jsonb_build_object('unit_id',v_unit_id,'questions_saved',v_saved,'status','in_review');
end; $$;
revoke all on function public.academy_admin_save_lesson_unit(uuid,jsonb,jsonb) from public,anon;
grant execute on function public.academy_admin_save_lesson_unit(uuid,jsonb,jsonb) to authenticated;
