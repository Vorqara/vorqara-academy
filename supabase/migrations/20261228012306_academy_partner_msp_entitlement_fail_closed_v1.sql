create table if not exists public.academy_learning_entitlements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  product_id uuid references public.products(id) on delete cascade,
  course_id uuid references public.courses(id) on delete cascade,
  access_source text not null check (access_source in ('individual_free','organization_subscription','admin_grant','corporate_programme')),
  status text not null default 'active' check (status in ('active','suspended','expired','revoked')),
  source_reference text,
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  created_at timestamptz not null default now(),
  check (user_id is not null or organization_id is not null),
  check (ends_at is null or ends_at > starts_at)
);

create unique index if not exists academy_learning_entitlement_user_course_uq
  on public.academy_learning_entitlements(user_id,course_id)
  where user_id is not null and course_id is not null;

create index if not exists academy_learning_entitlement_org_product_idx
  on public.academy_learning_entitlements(organization_id,product_id,status);

alter table public.academy_learning_entitlements enable row level security;

drop policy if exists "learners view own learning entitlements" on public.academy_learning_entitlements;
create policy "learners view own learning entitlements"
  on public.academy_learning_entitlements
  for select
  to authenticated
  using (
    user_id = (select auth.uid())
    or exists (
      select 1
      from public.organization_members m
      where m.organization_id = academy_learning_entitlements.organization_id
        and m.user_id = (select auth.uid())
    )
  );

revoke all on table public.academy_learning_entitlements from public, anon, authenticated;
grant select on table public.academy_learning_entitlements to authenticated;
grant all on table public.academy_learning_entitlements to service_role;

create or replace function public.academy_org_assign_free_course(
  p_organization_id uuid,
  p_course_id uuid,
  p_user_ids uuid[],
  p_due_at timestamptz default null,
  p_is_mandatory boolean default true
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_count integer;
  v_course public.courses;
  v_kind public.org_kind;
begin
  if (select auth.uid()) is null then
    raise exception 'Sign in required';
  end if;

  if not private.has_org_role(
    p_organization_id,
    array['owner'::public.org_role,'org_admin'::public.org_role,'training_admin'::public.org_role]
  ) then
    raise exception 'Organisation training administrator access required';
  end if;

  select o.kind into v_kind
  from public.organizations o
  where o.id = p_organization_id;

  if v_kind in ('partner','msp') then
    raise exception 'Partner/MSP organisation course assignments require verified active product entitlements from Vorqara One. Individual free training remains available; organisation-managed product training is not enabled until subscription verification is connected.';
  end if;

  select * into v_course
  from public.courses
  where id = p_course_id
    and status = 'published'
    and is_free = true;

  if v_course.id is null then
    raise exception 'Only published free courses can be assigned through this workflow';
  end if;

  if p_user_ids is null or cardinality(p_user_ids) = 0 or cardinality(p_user_ids) > 500 then
    raise exception 'Select between 1 and 500 employees';
  end if;

  if p_due_at is not null and p_due_at <= now() then
    raise exception 'Due date must be in the future';
  end if;

  if exists (
    select 1
    from unnest(p_user_ids) x
    where not exists (
      select 1
      from public.organization_members m
      where m.organization_id = p_organization_id
        and m.user_id = x
    )
  ) then
    raise exception 'Every selected learner must be an active organisation member';
  end if;

  insert into public.organization_course_assignments(
    organization_id,course_id,learner_id,assigned_by,due_at,is_mandatory
  )
  select p_organization_id,p_course_id,x,(select auth.uid()),p_due_at,coalesce(p_is_mandatory,true)
  from (select distinct unnest(p_user_ids) x) s
  on conflict(organization_id,course_id,learner_id)
  do update set
    assigned_by=excluded.assigned_by,
    assigned_at=now(),
    due_at=excluded.due_at,
    is_mandatory=excluded.is_mandatory;

  insert into public.enrollments(course_id,learner_id,organization_id,status,progress_percent)
  select p_course_id,x,p_organization_id,'active',0
  from (select distinct unnest(p_user_ids) x) s
  on conflict(course_id,learner_id)
  do update set organization_id=coalesce(public.enrollments.organization_id,excluded.organization_id);

  get diagnostics v_count = row_count;

  insert into public.audit_events(actor_id,organization_id,action,resource_type,resource_id,metadata)
  values(
    (select auth.uid()),
    p_organization_id,
    'organization.course.assigned',
    'course',
    p_course_id::text,
    jsonb_build_object(
      'course_slug',v_course.slug,
      'learner_count',cardinality(p_user_ids),
      'due_at',p_due_at,
      'mandatory',coalesce(p_is_mandatory,true)
    )
  );

  return jsonb_build_object(
    'course_id',p_course_id,
    'course_title',v_course.title,
    'learners_processed',cardinality(p_user_ids),
    'enrolments_created_or_linked',v_count,
    'due_at',p_due_at,
    'mandatory',coalesce(p_is_mandatory,true)
  );
end
$function$;

revoke all on function public.academy_org_assign_free_course(uuid,uuid,uuid[],timestamptz,boolean) from public, anon;
grant execute on function public.academy_org_assign_free_course(uuid,uuid,uuid[],timestamptz,boolean) to authenticated;


create or replace function public.academy_org_assignable_courses(p_organization_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_kind public.org_kind;
begin
  if auth.uid() is null or not private.is_org_member(p_organization_id) then
    raise exception 'Organisation membership required';
  end if;

  if not private.has_org_role(
    p_organization_id,
    array['owner'::public.org_role,'org_admin'::public.org_role,'training_admin'::public.org_role,'auditor'::public.org_role]
  ) then
    raise exception 'Organisation reporting access required';
  end if;

  select o.kind into v_kind
  from public.organizations o
  where o.id = p_organization_id;

  if v_kind in ('partner','msp') then
    return '[]'::jsonb;
  end if;

  return coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'id',c.id,
        'slug',c.slug,
        'title',c.title,
        'track',c.track,
        'level',c.level,
        'product_name',p.name,
        'product_slug',p.slug,
        'estimated_minutes',c.estimated_minutes
      )
      order by p.name,c.track,c.title
    )
    from public.courses c
    left join public.products p on p.id=c.product_id
    where c.status='published' and c.is_free=true
  ),'[]'::jsonb);
end
$function$;

revoke all on function public.academy_org_assignable_courses(uuid) from public, anon;
grant execute on function public.academy_org_assignable_courses(uuid) to authenticated, service_role;
