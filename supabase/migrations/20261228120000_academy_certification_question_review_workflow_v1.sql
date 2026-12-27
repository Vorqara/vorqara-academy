alter table public.academy_certification_questions
  add column if not exists technical_review_status text not null default 'pending',
  add column if not exists owner_approval_status text not null default 'pending',
  add column if not exists sme_validation_status text not null default 'pending',
  add column if not exists sme_reviewer_name text,
  add column if not exists sme_review_reference text,
  add column if not exists review_notes text;

alter table public.academy_certification_questions
  drop constraint if exists academy_certification_questions_technical_review_status_check,
  add constraint academy_certification_questions_technical_review_status_check
    check (technical_review_status in ('pending','passed','needs_revision')),
  drop constraint if exists academy_certification_questions_owner_approval_status_check,
  add constraint academy_certification_questions_owner_approval_status_check
    check (owner_approval_status in ('pending','approved','rejected')),
  drop constraint if exists academy_certification_questions_sme_validation_status_check,
  add constraint academy_certification_questions_sme_validation_status_check
    check (sme_validation_status in ('pending','approved','rejected'));

create or replace function public.academy_admin_certification_programs()
returns jsonb language plpgsql stable security definer set search_path=''
as $function$
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 return coalesce((
  select jsonb_agg(jsonb_build_object(
   'id',p.id,'credential_code',p.credential_code,'title',p.title,'level',p.level,
   'product',pr.name,'is_published',p.is_published,'question_count',p.question_count,
   'duration_minutes',p.duration_minutes,'pass_mark',p.pass_mark,
   'total_questions',coalesce(q.total,0),'technical_reviewed',coalesce(q.technical_reviewed,0),
   'owner_approved',coalesce(q.owner_approved,0),'sme_approved',coalesce(q.sme_approved,0),
   'release_approved',coalesce(q.release_approved,0),'needs_revision',coalesce(q.needs_revision,0)
  ) order by pr.sort_order,case p.level when 'associate' then 1 when 'professional' then 2 else 3 end)
  from public.academy_certification_programs p
  join public.products pr on pr.id=p.product_id
  left join lateral (
   select count(*) total,
    count(*) filter(where technical_review_status='passed') technical_reviewed,
    count(*) filter(where owner_approval_status='approved') owner_approved,
    count(*) filter(where sme_validation_status='approved') sme_approved,
    count(*) filter(where review_status in ('approved','published')) release_approved,
    count(*) filter(where technical_review_status='needs_revision' or owner_approval_status='rejected' or sme_validation_status='rejected') needs_revision
   from public.academy_certification_questions where program_id=p.id
  ) q on true
 ),'[]'::jsonb);
end
$function$;

create or replace function public.academy_admin_certification_questions(p_program_id uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $function$
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if not exists(select 1 from public.academy_certification_programs where id=p_program_id) then raise exception 'Certification programme not found'; end if;
 return coalesce((
  select jsonb_agg(jsonb_build_object(
   'id',q.id,'prompt',q.prompt,'options',q.options,'answer_key',q.answer_key,
   'explanation',q.explanation,'domain',q.domain,'difficulty',q.difficulty,
   'review_status',q.review_status,'technical_review_status',q.technical_review_status,
   'owner_approval_status',q.owner_approval_status,'sme_validation_status',q.sme_validation_status,
   'sme_reviewer_name',q.sme_reviewer_name,'sme_review_reference',q.sme_review_reference,
   'review_notes',q.review_notes,'reviewed_by',q.reviewed_by,'reviewed_at',q.reviewed_at,
   'created_at',q.created_at
  ) order by q.created_at,q.id)
  from public.academy_certification_questions q where q.program_id=p_program_id
 ),'[]'::jsonb);
end
$function$;

create or replace function public.academy_admin_review_certification_question(
 p_question_id uuid,
 p_technical_review_status text,
 p_owner_approval_status text,
 p_sme_validation_status text,
 p_sme_reviewer_name text,
 p_sme_review_reference text,
 p_review_notes text
)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare
 v_q public.academy_certification_questions%rowtype;
 v_review_status text;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if p_technical_review_status not in ('pending','passed','needs_revision') then raise exception 'Invalid technical review status'; end if;
 if p_owner_approval_status not in ('pending','approved','rejected') then raise exception 'Invalid owner approval status'; end if;
 if p_sme_validation_status not in ('pending','approved','rejected') then raise exception 'Invalid SME validation status'; end if;
 if p_owner_approval_status='approved' and p_technical_review_status<>'passed' then raise exception 'Complete the technical review before owner approval'; end if;
 if p_sme_validation_status='approved' and (length(trim(coalesce(p_sme_reviewer_name,'')))<3 or length(trim(coalesce(p_sme_review_reference,'')))<5) then
  raise exception 'Record the qualified SME name and validation reference before marking SME validation approved';
 end if;
 if length(trim(coalesce(p_review_notes,'')))<10 then raise exception 'Review notes must contain at least 10 characters'; end if;
 select * into v_q from public.academy_certification_questions where id=p_question_id for update;
 if not found then raise exception 'Certification question not found'; end if;
 v_review_status:=case
  when p_technical_review_status='passed' and p_owner_approval_status='approved' and p_sme_validation_status='approved' then 'approved'
  when p_technical_review_status='needs_revision' or p_owner_approval_status='rejected' or p_sme_validation_status='rejected' then 'rejected'
  else 'draft' end;
 update public.academy_certification_questions
 set technical_review_status=p_technical_review_status,
     owner_approval_status=p_owner_approval_status,
     sme_validation_status=p_sme_validation_status,
     sme_reviewer_name=nullif(trim(coalesce(p_sme_reviewer_name,'')),''),
     sme_review_reference=nullif(trim(coalesce(p_sme_review_reference,'')),''),
     review_notes=left(trim(p_review_notes),5000),
     review_status=v_review_status,
     reviewed_by=(select auth.uid()),
     reviewed_at=now(),
     updated_at=now()
 where id=p_question_id;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values((select auth.uid()),'certification.question.reviewed','academy_certification_question',p_question_id::text,
  jsonb_build_object('technical_review_status',p_technical_review_status,'owner_approval_status',p_owner_approval_status,
   'sme_validation_status',p_sme_validation_status,'review_status',v_review_status,
   'sme_reviewer_name',nullif(trim(coalesce(p_sme_reviewer_name,'')),''),
   'sme_review_reference',nullif(trim(coalesce(p_sme_review_reference,'')),''),
   'review_notes',left(trim(p_review_notes),1000)));
 return jsonb_build_object('id',p_question_id,'review_status',v_review_status,
  'technical_review_status',p_technical_review_status,'owner_approval_status',p_owner_approval_status,
  'sme_validation_status',p_sme_validation_status);
end
$function$;

create or replace function public.academy_admin_set_certification_program_published(p_program_id uuid,p_published boolean)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare
 v_total integer;v_technical integer;v_architecture integer;v_scenario integer;v_program public.academy_certification_programs%rowtype;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 select * into v_program from public.academy_certification_programs where id=p_program_id for update;
 if not found then raise exception 'Certification programme not found'; end if;
 if p_published then
  if v_program.question_count<>100 or v_program.duration_minutes<>80 or v_program.pass_mark<>80 or v_program.validity_days<>730 then
   raise exception 'Programme settings must match the approved 100-question, 80-minute, 80%%, two-year standard';
  end if;
  select count(*),
   count(*) filter(where domain='technical'),
   count(*) filter(where domain='architecture'),
   count(*) filter(where domain='scenario')
  into v_total,v_technical,v_architecture,v_scenario
  from public.academy_certification_questions where program_id=p_program_id and review_status='approved';
  if v_total<200 then raise exception 'At least 200 fully reviewed and approved questions are required'; end if;
  if v_technical<ceil(v_total*0.30) or v_architecture<ceil(v_total*0.30) or v_scenario<ceil(v_total*0.40) then
   raise exception 'Question bank must meet the 30%% technical, 30%% architecture and 40%% scenario blueprint';
  end if;
  if exists(select 1 from public.academy_certification_questions where program_id=p_program_id and review_status='approved'
    and (jsonb_typeof(options)<>'array' or jsonb_array_length(options)<>4 or answer_key not in ('A','B','C','D') or length(trim(explanation))<20)) then
   raise exception 'Question bank contains an invalid approved question';
  end if;
 end if;
 update public.academy_certification_programs set is_published=p_published,updated_at=now() where id=p_program_id;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values((select auth.uid()),case when p_published then 'certification.program.published' else 'certification.program.unpublished' end,
  'academy_certification_program',p_program_id::text,jsonb_build_object('approved_questions',case when p_published then v_total else null end));
 return jsonb_build_object('program_id',p_program_id,'is_published',p_published,'approved_questions',v_total);
end
$function$;

revoke all on function public.academy_admin_certification_programs() from public,anon;
revoke all on function public.academy_admin_certification_questions(uuid) from public,anon;
revoke all on function public.academy_admin_review_certification_question(uuid,text,text,text,text,text,text) from public,anon;
revoke all on function public.academy_admin_set_certification_program_published(uuid,boolean) from public,anon;
grant execute on function public.academy_admin_certification_programs() to authenticated;
grant execute on function public.academy_admin_certification_questions(uuid) to authenticated;
grant execute on function public.academy_admin_review_certification_question(uuid,text,text,text,text,text,text) to authenticated;
grant execute on function public.academy_admin_set_certification_program_published(uuid,boolean) to authenticated;
