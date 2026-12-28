create or replace function private.academy_public_live_events_impl()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $function$
  select coalesce(jsonb_agg(
    jsonb_build_object(
      'id', e.id,
      'slug', e.slug,
      'title', e.title,
      'description', e.description,
      'event_type', e.event_type,
      'is_free', e.is_free,
      'price_minor', e.price_minor,
      'currency', e.currency,
      'starts_at', e.starts_at,
      'ends_at', e.ends_at,
      'capacity', e.capacity
    )
    order by e.starts_at asc
  ), '[]'::jsonb)
  from public.academy_live_events e
  where e.status = 'published'
    and e.ends_at > now()
$function$;

revoke all on function private.academy_public_live_events_impl() from public;
grant execute on function private.academy_public_live_events_impl() to anon, authenticated;

create or replace function public.academy_public_live_events()
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $function$
  select private.academy_public_live_events_impl()
$function$;

revoke all on function public.academy_public_live_events() from public;
grant execute on function public.academy_public_live_events() to anon, authenticated;

revoke all privileges on table public.academy_live_events from anon, authenticated;
