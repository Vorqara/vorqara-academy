create or replace function public.academy_foundation_assessment_history()
returns table (
  attempt_id uuid,
  foundation_path_id uuid,
  path_slug text,
  path_title text,
  score numeric,
  outcome text,
  started_at timestamptz,
  completed_at timestamptz,
  expires_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  return query
  select a.id, a.foundation_path_id, p.slug, p.title, a.score, a.outcome,
         a.started_at, a.completed_at, a.expires_at
  from public.academy_foundation_assessment_attempts a
  join public.academy_foundation_paths p on p.id = a.foundation_path_id
  where a.user_id = auth.uid()
    and a.completed_at is not null
  order by a.completed_at desc
  limit 50;
end;
$function$;

revoke all on function public.academy_foundation_assessment_history() from public, anon;
grant execute on function public.academy_foundation_assessment_history() to authenticated;