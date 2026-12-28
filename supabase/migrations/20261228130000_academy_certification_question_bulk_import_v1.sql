create or replace function public.academy_admin_import_certification_questions(p_program_id uuid,p_questions jsonb)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare
 v_item jsonb;v_prompt text;v_options jsonb;v_answer text;v_explanation text;v_domain text;v_difficulty text;
 v_count integer:=0;v_existing integer;v_seen text[]:='{}';v_hash text;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if not exists(select 1 from public.academy_certification_programs where id=p_program_id and is_published=false) then
  raise exception 'Questions can only be imported into an unpublished programme';
 end if;
 if jsonb_typeof(p_questions)<>'array' or jsonb_array_length(p_questions)<1 or jsonb_array_length(p_questions)>200 then
  raise exception 'Import between 1 and 200 questions per batch';
 end if;
 for v_item in select value from jsonb_array_elements(p_questions)
 loop
  v_prompt:=trim(coalesce(v_item->>'prompt',''));
  v_options:=v_item->'options';
  v_answer:=upper(trim(coalesce(v_item->>'answer_key','')));
  v_explanation:=trim(coalesce(v_item->>'explanation',''));
  v_domain:=trim(coalesce(v_item->>'domain',''));
  v_difficulty:=trim(coalesce(v_item->>'difficulty',''));
  if length(v_prompt)<20 or length(v_prompt)>2000 then raise exception 'Question %: prompt must be 20–2000 characters',v_count+1; end if;
  if jsonb_typeof(v_options)<>'array' or jsonb_array_length(v_options)<>4 then raise exception 'Question %: exactly four options are required',v_count+1; end if;
  if exists(select 1 from jsonb_array_elements_text(v_options) x where length(trim(x))<2 or length(x)>500) then raise exception 'Question %: answer options must be 2–500 characters',v_count+1; end if;
  if (select count(distinct lower(trim(x))) from jsonb_array_elements_text(v_options) x)<>4 then raise exception 'Question %: answer options must be unique',v_count+1; end if;
  if v_answer not in ('A','B','C','D') then raise exception 'Question %: answer key must be A, B, C or D',v_count+1; end if;
  if length(v_explanation)<20 or length(v_explanation)>3000 then raise exception 'Question %: explanation must be 20–3000 characters',v_count+1; end if;
  if v_domain not in ('technical','architecture','scenario') then raise exception 'Question %: invalid domain',v_count+1; end if;
  if v_difficulty not in ('associate','professional','expert') then raise exception 'Question %: invalid difficulty',v_count+1; end if;
  v_hash:=md5(lower(regexp_replace(v_prompt,'\s+',' ','g')));
  if v_hash=any(v_seen) then raise exception 'Duplicate question prompt found within import batch'; end if;
  if exists(select 1 from public.academy_certification_questions q where q.program_id=p_program_id and md5(lower(regexp_replace(q.prompt,'\s+',' ','g')))=v_hash) then
   raise exception 'A question with this prompt already exists in the selected programme';
  end if;
  v_seen:=array_append(v_seen,v_hash);
  v_count:=v_count+1;
 end loop;
 for v_item in select value from jsonb_array_elements(p_questions)
 loop
  insert into public.academy_certification_questions(
   program_id,prompt,options,answer_key,explanation,domain,difficulty,review_status,
   technical_review_status,owner_approval_status,sme_validation_status
  ) values(
   p_program_id,trim(v_item->>'prompt'),v_item->'options',upper(trim(v_item->>'answer_key')),
   trim(v_item->>'explanation'),trim(v_item->>'domain'),trim(v_item->>'difficulty'),'draft',
   'pending','pending','pending'
  );
 end loop;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values((select auth.uid()),'certification.questions.imported','academy_certification_program',p_program_id::text,
  jsonb_build_object('question_count',v_count,'status','draft'));
 return jsonb_build_object('program_id',p_program_id,'imported',v_count,'review_status','draft');
end
$function$;
revoke all on function public.academy_admin_import_certification_questions(uuid,jsonb) from public,anon;
grant execute on function public.academy_admin_import_certification_questions(uuid,jsonb) to authenticated;
