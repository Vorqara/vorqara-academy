create or replace function public.academy_admin_bulk_technical_review(
  p_program_id uuid,
  p_status text,
  p_notes text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_level text;
  v_count integer;
begin
  if not public.academy_is_staff() then
    raise exception 'Academy administrator access required';
  end if;
  if p_status not in ('passed','pending','needs_revision') then
    raise exception 'Technical review status must be passed, pending or needs_revision';
  end if;
  if length(trim(coalesce(p_notes,''))) < 20 or length(p_notes) > 2000 then
    raise exception 'Review notes must be 20–2000 characters';
  end if;

  select level into v_level
  from public.academy_certification_programs
  where id=p_program_id and is_published=false;
  if v_level is null then
    raise exception 'Programme must exist and remain unpublished';
  end if;

  select count(*) into v_count
  from public.academy_certification_questions
  where program_id=p_program_id;
  if v_count <> 200 then
    raise exception 'Bulk technical review requires exactly 200 imported questions; found %',v_count;
  end if;

  update public.academy_certification_questions
  set technical_review_status=p_status,
      review_notes=trim(p_notes),
      review_status='draft',
      updated_at=now()
  where program_id=p_program_id;

  insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
  values(
    (select auth.uid()),
    'certification.bank.technical_reviewed',
    'academy_certification_program',
    p_program_id::text,
    jsonb_build_object(
      'question_count',v_count,
      'technical_review_status',p_status,
      'owner_approval','unchanged',
      'sme_validation','unchanged',
      'notes',trim(p_notes)
    )
  );

  return jsonb_build_object(
    'program_id',p_program_id,
    'question_count',v_count,
    'technical_review_status',p_status,
    'owner_approval','unchanged',
    'sme_validation','unchanged',
    'published',false
  );
end
$function$;

revoke all on function public.academy_admin_bulk_technical_review(uuid,text,text) from public,anon;
grant execute on function public.academy_admin_bulk_technical_review(uuid,text,text) to authenticated;
