create table if not exists public.academy_course_foundation_requirements (
  course_id uuid not null references public.courses(id) on delete cascade,
  foundation_path_id uuid not null references public.academy_foundation_paths(id) on delete restrict,
  is_required boolean not null default false,
  sequence_order integer not null default 1 check (sequence_order between 1 and 10),
  created_at timestamptz not null default now(),
  primary key (course_id, foundation_path_id)
);

alter table public.academy_course_foundation_requirements enable row level security;
revoke all on public.academy_course_foundation_requirements from anon, authenticated;
drop policy if exists "deny direct foundation requirement access" on public.academy_course_foundation_requirements;
create policy "deny direct foundation requirement access"
on public.academy_course_foundation_requirements
for all to anon, authenticated
using (false) with check (false);

insert into public.academy_course_foundation_requirements
  (course_id, foundation_path_id, is_required, sequence_order)
select c.id, f.id, false,
  case
    when f.slug = 'cybersecurity-foundations' then 1
    when f.slug = 'networking-infrastructure-foundations' then 2
    else 2
  end
from public.courses c
join public.academy_foundation_paths f
  on (
    f.slug = 'cybersecurity-foundations'
    or (f.slug = 'networking-infrastructure-foundations' and c.track::text in ('technical','sales_technical'))
    or (f.slug = 'enterprise-technology-business-foundations' and c.track::text = 'sales')
  )
where c.status = 'published'
on conflict (course_id, foundation_path_id) do update
set is_required = excluded.is_required, sequence_order = excluded.sequence_order;

create or replace function public.academy_course_foundation_readiness(p_course_id uuid)
returns table (
  foundation_path_id uuid,
  foundation_slug text,
  foundation_title text,
  sequence_order integer,
  is_required boolean,
  readiness_status text,
  latest_score numeric,
  latest_completed_at timestamptz,
  exemption_eligible boolean
)
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if not exists (
    select 1 from public.courses c
    where c.id = p_course_id and c.status = 'published'
  ) then
    raise exception 'Published course not found';
  end if;

  return query
  select
    f.id,
    f.slug,
    f.title,
    r.sequence_order,
    r.is_required,
    coalesce(a.outcome, 'not_assessed') as readiness_status,
    a.score,
    a.completed_at,
    coalesce(a.outcome = 'exemption_eligible', false) as exemption_eligible
  from public.academy_course_foundation_requirements r
  join public.academy_foundation_paths f on f.id = r.foundation_path_id
  left join lateral (
    select x.outcome, x.score, x.completed_at
    from public.academy_foundation_assessment_attempts x
    where x.foundation_path_id = f.id
      and x.user_id = v_user_id
      and x.completed_at is not null
    order by x.completed_at desc
    limit 1
  ) a on true
  where r.course_id = p_course_id
  order by r.sequence_order, f.title;
end;
$function$;

revoke all on function public.academy_course_foundation_readiness(uuid) from public, anon;
grant execute on function public.academy_course_foundation_readiness(uuid) to authenticated;