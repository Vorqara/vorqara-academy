create table public.academy_foundation_unit_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  path_id uuid not null references public.academy_foundation_paths(id) on delete cascade,
  module_index integer not null check (module_index >= 0),
  completed_at timestamptz not null default now(),
  primary key (user_id, path_id, module_index)
);

alter table public.academy_foundation_unit_progress enable row level security;
revoke all on table public.academy_foundation_unit_progress from anon, authenticated;

create or replace function public.academy_mark_foundation_unit_complete(
  p_path_id uuid,
  p_module_index integer
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := (select auth.uid());
  v_total integer;
  v_completed integer;
  v_inserted integer;
begin
  if v_user is null then
    raise exception 'Authentication required';
  end if;

  select jsonb_array_length(p.modules)
  into v_total
  from public.academy_foundation_paths p
  where p.id = p_path_id and p.published = true;

  if v_total is null then
    raise exception 'Published foundation pathway not found';
  end if;

  if p_module_index < 0 or p_module_index >= v_total then
    raise exception 'Foundation unit index is outside this pathway';
  end if;

  insert into public.academy_foundation_unit_progress(user_id, path_id, module_index)
  values (v_user, p_path_id, p_module_index)
  on conflict (user_id, path_id, module_index) do nothing;

  get diagnostics v_inserted = row_count;

  if v_inserted > 0 then
    insert into public.audit_events(actor_id, action, resource_type, resource_id, metadata)
    values (
      v_user,
      'academy.foundation_unit.completed',
      'academy_foundation_path',
      p_path_id::text,
      jsonb_build_object('module_index', p_module_index)
    );
  end if;

  select count(*) into v_completed
  from public.academy_foundation_unit_progress up
  where up.user_id = v_user and up.path_id = p_path_id;

  return jsonb_build_object(
    'path_id', p_path_id,
    'module_index', p_module_index,
    'completed_count', v_completed,
    'total_count', v_total,
    'is_complete', v_completed = v_total
  );
end
$function$;

create or replace function public.academy_get_foundation_progress()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := (select auth.uid());
begin
  if v_user is null then
    raise exception 'Authentication required';
  end if;

  return coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'path_id', p.id,
        'path_slug', p.slug,
        'path_title', p.title,
        'total_units', jsonb_array_length(p.modules),
        'completed_unit_indexes', coalesce((
          select jsonb_agg(up.module_index order by up.module_index)
          from public.academy_foundation_unit_progress up
          where up.user_id = v_user and up.path_id = p.id
        ), '[]'::jsonb),
        'completed_count', (
          select count(*) from public.academy_foundation_unit_progress up
          where up.user_id = v_user and up.path_id = p.id
        )
      )
      order by p.title
    )
    from public.academy_foundation_paths p
    where p.published = true
  ), '[]'::jsonb);
end
$function$;

revoke all on function public.academy_mark_foundation_unit_complete(uuid, integer) from public, anon;
grant execute on function public.academy_mark_foundation_unit_complete(uuid, integer) to authenticated;
revoke all on function public.academy_get_foundation_progress() from public, anon;
grant execute on function public.academy_get_foundation_progress() to authenticated;
