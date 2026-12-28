create or replace function public.academy_admin_update_certification_question(
 p_question_id uuid,p_prompt text,p_options jsonb,p_answer_key text,p_explanation text,p_domain text,p_difficulty text
)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare v_program_id uuid;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if length(trim(coalesce(p_prompt,'')))<20 or length(p_prompt)>2000 then raise exception 'Question prompt must be 20–2000 characters'; end if;
 if jsonb_typeof(p_options)<>'array' or jsonb_array_length(p_options)<>4 then raise exception 'Exactly four answer options are required'; end if;
 if exists(select 1 from jsonb_array_elements_text(p_options) x where length(trim(x))<2 or length(x)>500) then raise exception 'Each answer option must be 2–500 characters'; end if;
 if (select count(distinct lower(trim(x))) from jsonb_array_elements_text(p_options) x)<>4 then raise exception 'All four answer options must be distinct'; end if;
 if p_answer_key not in ('A','B','C','D') then raise exception 'Correct answer must be A, B, C or D'; end if;
 if length(trim(coalesce(p_explanation,'')))<20 or length(p_explanation)>3000 then raise exception 'Answer explanation must be 20–3000 characters'; end if;
 if p_domain not in ('technical','architecture','scenario') then raise exception 'Invalid question domain'; end if;
 if p_difficulty not in ('associate','professional','expert') then raise exception 'Invalid difficulty level'; end if;
 update public.academy_certification_questions
 set prompt=trim(p_prompt),options=p_options,answer_key=p_answer_key,explanation=trim(p_explanation),
     domain=p_domain,difficulty=p_difficulty,review_status='draft',
     technical_review_status='pending',owner_approval_status='pending',sme_validation_status='pending',
     sme_reviewer_name=null,sme_review_reference=null,review_notes=null,reviewed_by=null,reviewed_at=null,updated_at=now()
 where id=p_question_id returning program_id into v_program_id;
 if v_program_id is null then raise exception 'Certification question not found'; end if;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values((select auth.uid()),'certification.question.edited','academy_certification_question',p_question_id::text,
  jsonb_build_object('program_id',v_program_id,'review_reset',true,'domain',p_domain,'difficulty',p_difficulty));
 return jsonb_build_object('id',p_question_id,'program_id',v_program_id,'review_status','draft');
end
$function$;
revoke all on function public.academy_admin_update_certification_question(uuid,text,jsonb,text,text,text,text) from public,anon;
grant execute on function public.academy_admin_update_certification_question(uuid,text,jsonb,text,text,text,text) to authenticated;
