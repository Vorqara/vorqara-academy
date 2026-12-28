create or replace function public.academy_admin_bulk_owner_certification_approval(
 p_program_id uuid,p_status text,p_notes text
)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare v_count integer;v_program public.academy_certification_programs%rowtype;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if p_status not in ('approved','rejected') then raise exception 'Owner decision must be approved or rejected'; end if;
 if length(trim(coalesce(p_notes,'')))<10 then raise exception 'Owner decision notes must contain at least 10 characters'; end if;
 select * into v_program from public.academy_certification_programs where id=p_program_id for update;
 if not found or v_program.is_published then raise exception 'Select an existing unpublished programme'; end if;
 update public.academy_certification_questions
 set owner_approval_status=p_status,
     review_status=case when p_status='rejected' then 'rejected'
       when sme_validation_status='approved' and technical_review_status='passed' then 'approved'
       else 'draft' end,
     review_notes=left(trim(p_notes),5000),
     reviewed_by=(select auth.uid()),reviewed_at=now(),updated_at=now()
 where program_id=p_program_id and technical_review_status='passed'
   and owner_approval_status='pending';
 get diagnostics v_count=row_count;
 if v_count=0 then raise exception 'No technically reviewed questions are awaiting owner decision'; end if;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values((select auth.uid()),'certification.questions.owner_bulk_decision','academy_certification_program',p_program_id::text,
  jsonb_build_object('owner_decision',p_status,'question_count',v_count,'notes',left(trim(p_notes),1000)));
 return jsonb_build_object('program_id',p_program_id,'owner_decision',p_status,'questions_updated',v_count);
end
$function$;
revoke all on function public.academy_admin_bulk_owner_certification_approval(uuid,text,text) from public,anon;
grant execute on function public.academy_admin_bulk_owner_certification_approval(uuid,text,text) to authenticated;
