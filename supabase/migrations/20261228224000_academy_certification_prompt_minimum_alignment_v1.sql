create or replace function public.academy_admin_import_certification_questions(
  p_program_id uuid,
  p_questions jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_item jsonb;
  v_prompt text;
  v_options jsonb;
  v_answer text;
  v_explanation text;
  v_domain text;
  v_difficulty text;
  v_technical_status text;
  v_review_notes text;
  v_count integer := 0;
  v_passed integer := 0;
  v_pending integer := 0;
  v_needs_revision integer := 0;
  v_seen text[] := '{}';
  v_hash text;
  v_level text;
begin
  if not public.academy_is_staff() then
    raise exception 'Academy administrator access required';
  end if;

  select level into v_level
  from public.academy_certification_programs
  where id = p_program_id and is_published = false;

  if v_level is null then
    raise exception 'Questions can only be imported into an unpublished programme';
  end if;

  if jsonb_typeof(p_questions) <> 'array'
     or jsonb_array_length(p_questions) < 1
     or jsonb_array_length(p_questions) > 200 then
    raise exception 'Import between 1 and 200 questions per batch';
  end if;

  for v_item in select value from jsonb_array_elements(p_questions)
  loop
    v_prompt := trim(coalesce(v_item->>'prompt',''));
    v_options := v_item->'options';
    v_answer := upper(trim(coalesce(v_item->>'answer_key','')));
    v_explanation := trim(coalesce(v_item->>'explanation',''));
    v_domain := trim(coalesce(v_item->>'domain',''));
    v_difficulty := trim(coalesce(v_item->>'difficulty',''));
    v_technical_status := lower(trim(coalesce(v_item->>'technical_review_status','pending')));
    v_review_notes := trim(coalesce(v_item->>'review_notes',''));

    if length(v_prompt) < 40 or length(v_prompt) > 2000 then
      raise exception 'Question %: prompt must be 40–2000 characters',v_count+1;
    end if;
    if jsonb_typeof(v_options) <> 'array' or jsonb_array_length(v_options) <> 4 then
      raise exception 'Question %: exactly four options are required',v_count+1;
    end if;
    if exists(select 1 from jsonb_array_elements_text(v_options) x where length(trim(x)) < 2 or length(x) > 500) then
      raise exception 'Question %: answer options must be 2–500 characters',v_count+1;
    end if;
    if (select count(distinct lower(trim(x))) from jsonb_array_elements_text(v_options) x) <> 4 then
      raise exception 'Question %: answer options must be unique',v_count+1;
    end if;
    if v_answer not in ('A','B','C','D') then
      raise exception 'Question %: answer key must be A, B, C or D',v_count+1;
    end if;
    if length(v_explanation) < 20 or length(v_explanation) > 3000 then
      raise exception 'Question %: explanation must be 20–3000 characters',v_count+1;
    end if;
    if v_domain not in ('technical','architecture','scenario') then
      raise exception 'Question %: invalid domain',v_count+1;
    end if;
    if v_difficulty <> v_level then
      raise exception 'Question %: difficulty must match the selected certification level (%).',v_count+1,v_level;
    end if;
    if v_technical_status not in ('pending','passed','needs_revision') then
      raise exception 'Question %: invalid internal technical-review status',v_count+1;
    end if;
    if length(v_review_notes) > 2000 then
      raise exception 'Question %: review notes exceed 2000 characters',v_count+1;
    end if;

    v_hash := md5(lower(regexp_replace(v_prompt,'\s+',' ','g')));
    if v_hash = any(v_seen) then
      raise exception 'Duplicate question prompt found within import batch';
    end if;
    if exists(
      select 1
      from public.academy_certification_questions q
      where q.program_id = p_program_id
        and md5(lower(regexp_replace(q.prompt,'\s+',' ','g'))) = v_hash
    ) then
      raise exception 'A question with this prompt already exists in the selected programme';
    end if;

    v_seen := array_append(v_seen,v_hash);
    v_count := v_count + 1;
    if v_technical_status = 'passed' then
      v_passed := v_passed + 1;
    elsif v_technical_status = 'needs_revision' then
      v_needs_revision := v_needs_revision + 1;
    else
      v_pending := v_pending + 1;
    end if;
  end loop;

  for v_item in select value from jsonb_array_elements(p_questions)
  loop
    insert into public.academy_certification_questions(
      program_id,prompt,options,answer_key,explanation,domain,difficulty,
      review_status,technical_review_status,owner_approval_status,
      sme_validation_status,review_notes
    )
    values(
      p_program_id,
      trim(v_item->>'prompt'),
      v_item->'options',
      upper(trim(v_item->>'answer_key')),
      trim(v_item->>'explanation'),
      trim(v_item->>'domain'),
      trim(v_item->>'difficulty'),
      'draft',
      coalesce(nullif(lower(trim(v_item->>'technical_review_status')),''),'pending'),
      'pending',
      'pending',
      nullif(trim(coalesce(v_item->>'review_notes','')),'')
    );
  end loop;

  insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
  values(
    (select auth.uid()),
    'certification.questions.imported',
    'academy_certification_program',
    p_program_id::text,
    jsonb_build_object(
      'question_count',v_count,
      'status','draft',
      'internal_technical_review_passed',v_passed,
      'internal_technical_review_pending',v_pending,
      'internal_technical_review_needs_revision',v_needs_revision,
      'owner_approval','pending',
      'sme_validation','pending'
    )
  );

  return jsonb_build_object(
    'program_id',p_program_id,
    'imported',v_count,
    'review_status','draft',
    'internal_technical_review_passed',v_passed,
    'internal_technical_review_pending',v_pending,
    'internal_technical_review_needs_revision',v_needs_revision,
    'owner_approval','pending',
    'sme_validation','pending'
  );
end
$function$;

revoke all on function public.academy_admin_import_certification_questions(uuid,jsonb) from public,anon;
grant execute on function public.academy_admin_import_certification_questions(uuid,jsonb) to authenticated;

create or replace function public.academy_admin_update_certification_question(
  p_question_id uuid,
  p_prompt text,
  p_options jsonb,
  p_answer_key text,
  p_explanation text,
  p_domain text,
  p_difficulty text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_program_id uuid;
  v_level text;
begin
  if not public.academy_is_staff() then
    raise exception 'Academy administrator access required';
  end if;

  select q.program_id,p.level
  into v_program_id,v_level
  from public.academy_certification_questions q
  join public.academy_certification_programs p on p.id=q.program_id
  where q.id=p_question_id;

  if v_program_id is null then
    raise exception 'Certification question not found';
  end if;
  if length(trim(coalesce(p_prompt,''))) < 40 or length(p_prompt) > 2000 then
    raise exception 'Question prompt must be 40–2000 characters';
  end if;
  if jsonb_typeof(p_options) <> 'array' or jsonb_array_length(p_options) <> 4 then
    raise exception 'Exactly four answer options are required';
  end if;
  if exists(select 1 from jsonb_array_elements_text(p_options) x where length(trim(x)) < 2 or length(x) > 500) then
    raise exception 'Each answer option must be 2–500 characters';
  end if;
  if (select count(distinct lower(trim(x))) from jsonb_array_elements_text(p_options) x) <> 4 then
    raise exception 'All four answer options must be distinct';
  end if;
  if p_answer_key not in ('A','B','C','D') then
    raise exception 'Correct answer must be A, B, C or D';
  end if;
  if length(trim(coalesce(p_explanation,''))) < 20 or length(p_explanation) > 3000 then
    raise exception 'Answer explanation must be 20–3000 characters';
  end if;
  if p_domain not in ('technical','architecture','scenario') then
    raise exception 'Invalid question domain';
  end if;
  if p_difficulty <> v_level then
    raise exception 'Difficulty must match this certification programme level (%)',v_level;
  end if;

  update public.academy_certification_questions
  set prompt=trim(p_prompt),
      options=p_options,
      answer_key=upper(trim(p_answer_key)),
      explanation=trim(p_explanation),
      domain=p_domain,
      difficulty=p_difficulty,
      review_status='draft',
      technical_review_status='pending',
      owner_approval_status='pending',
      sme_validation_status='pending',
      sme_reviewer_name=null,
      sme_review_reference=null,
      review_notes=null,
      reviewed_by=null,
      reviewed_at=null,
      updated_at=now()
  where id=p_question_id;

  insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
  values(
    (select auth.uid()),
    'certification.question.edited',
    'academy_certification_question',
    p_question_id::text,
    jsonb_build_object('program_id',v_program_id,'review_reset',true,'domain',p_domain,'difficulty',p_difficulty)
  );

  return jsonb_build_object('id',p_question_id,'program_id',v_program_id,'review_status','draft');
end
$function$;

revoke all on function public.academy_admin_update_certification_question(uuid,text,jsonb,text,text,text,text) from public,anon;
grant execute on function public.academy_admin_update_certification_question(uuid,text,jsonb,text,text,text,text) to authenticated;
