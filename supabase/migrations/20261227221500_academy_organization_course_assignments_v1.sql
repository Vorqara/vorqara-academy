-- Organisation-level free-course assignment, employee enrolment and audit history.
create table if not exists public.organization_course_assignments (
 id uuid primary key default gen_random_uuid(),
 organization_id uuid not null references public.organizations(id) on delete cascade,
 course_id uuid not null references public.courses(id) on delete restrict,
 learner_id uuid not null,
 assigned_by uuid not null,
 assigned_at timestamptz not null default now(),
 unique(organization_id,course_id,learner_id),
 foreign key (organization_id,learner_id) references public.organization_members(organization_id,user_id) on delete cascade
);
alter table public.organization_course_assignments enable row level security;
revoke all on public.organization_course_assignments from anon,authenticated;
create index if not exists organization_course_assignments_org_idx on public.organization_course_assignments(organization_id,assigned_at desc);
create or replace function public.academy_org_assign_free_course(p_organization_id uuid,p_course_id uuid,p_user_ids uuid[])
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_count integer; v_course public.courses;
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 if not private.has_org_role(p_organization_id,array['owner'::public.org_role,'org_admin'::public.org_role,'training_admin'::public.org_role]) then raise exception 'Organisation training administrator access required'; end if;
 select * into v_course from public.courses where id=p_course_id and status='published' and is_free=true;
 if v_course.id is null then raise exception 'Only published free courses can be assigned through this workflow'; end if;
 if p_user_ids is null or cardinality(p_user_ids)=0 or cardinality(p_user_ids)>500 then raise exception 'Select between 1 and 500 employees'; end if;
 if exists(select 1 from unnest(p_user_ids) x where not exists(select 1 from public.organization_members m where m.organization_id=p_organization_id and m.user_id=x)) then raise exception 'Every selected learner must be an active organisation member'; end if;
 insert into public.organization_course_assignments(organization_id,course_id,learner_id,assigned_by)
 select p_organization_id,p_course_id,x,auth.uid() from (select distinct unnest(p_user_ids) x) s
 on conflict(organization_id,course_id,learner_id) do update set assigned_by=excluded.assigned_by,assigned_at=now();
 insert into public.enrollments(course_id,learner_id,organization_id,status,progress_percent)
 select p_course_id,x,p_organization_id,'active',0 from (select distinct unnest(p_user_ids) x) s
 on conflict(course_id,learner_id) do update set organization_id=coalesce(public.enrollments.organization_id,excluded.organization_id);
 get diagnostics v_count=row_count;
 insert into public.audit_events(actor_id,organization_id,action,resource_type,resource_id,metadata)
 values(auth.uid(),p_organization_id,'organization.course.assigned','course',p_course_id::text,jsonb_build_object('course_slug',v_course.slug,'learner_count',cardinality(p_user_ids)));
 return jsonb_build_object('course_id',p_course_id,'course_title',v_course.title,'learners_processed',cardinality(p_user_ids),'enrolments_created_or_linked',v_count);
end $$;
create or replace function public.academy_org_assignable_courses(p_organization_id uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $$
begin
 if auth.uid() is null or not private.is_org_member(p_organization_id) then raise exception 'Organisation membership required'; end if;
 if not private.has_org_role(p_organization_id,array['owner'::public.org_role,'org_admin'::public.org_role,'training_admin'::public.org_role,'auditor'::public.org_role]) then raise exception 'Organisation reporting access required'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',c.id,'slug',c.slug,'title',c.title,'track',c.track,'level',c.level,'product_name',p.name,'product_slug',p.slug,'estimated_minutes',c.estimated_minutes) order by p.name,c.track,c.title) from public.courses c left join public.products p on p.id=c.product_id where c.status='published' and c.is_free=true),'[]'::jsonb);
end $$;
create or replace function public.academy_org_assignment_history(p_organization_id uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $$
begin
 if auth.uid() is null or not private.is_org_member(p_organization_id) then raise exception 'Organisation membership required'; end if;
 if not private.has_org_role(p_organization_id,array['owner'::public.org_role,'org_admin'::public.org_role,'training_admin'::public.org_role,'auditor'::public.org_role]) then raise exception 'Organisation reporting access required'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('course_id',a.course_id,'course_title',c.title,'course_slug',c.slug,'learner_id',a.learner_id,'learner_name',p.full_name,'learner_email',u.email,'assigned_at',a.assigned_at,'progress_percent',coalesce(e.progress_percent,0),'status',coalesce(e.status::text,'assigned')) order by a.assigned_at desc) from public.organization_course_assignments a join public.courses c on c.id=a.course_id join auth.users u on u.id=a.learner_id left join public.profiles p on p.id=a.learner_id left join public.enrollments e on e.course_id=a.course_id and e.learner_id=a.learner_id where a.organization_id=p_organization_id),'[]'::jsonb);
end $$;
revoke all on function public.academy_org_assign_free_course(uuid,uuid,uuid[]) from public,anon;
revoke all on function public.academy_org_assignable_courses(uuid) from public,anon;
revoke all on function public.academy_org_assignment_history(uuid) from public,anon;
grant execute on function public.academy_org_assign_free_course(uuid,uuid,uuid[]) to authenticated;
grant execute on function public.academy_org_assignable_courses(uuid) to authenticated;
grant execute on function public.academy_org_assignment_history(uuid) to authenticated;

drop policy if exists "No direct client access to organisation course assignments" on public.organization_course_assignments;
create policy "No direct client access to organisation course assignments"
on public.organization_course_assignments for all to authenticated
using (false) with check (false);
