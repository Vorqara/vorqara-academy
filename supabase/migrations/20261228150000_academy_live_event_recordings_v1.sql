create policy "Academy administrators upload event recordings"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'academy-instructor-content'
  and (storage.foldername(name))[1] = 'events'
  and (select private.academy_is_admin())
);

create policy "Attended learners read completed event recordings"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'academy-instructor-content'
  and (storage.foldername(name))[1] = 'events'
  and exists (
    select 1
    from public.academy_live_events e
    join public.academy_live_event_registrations r on r.event_id = e.id
    where e.id::text = (storage.foldername(name))[2]
      and e.recording_storage_path = objects.name
      and e.status = 'completed'
      and r.user_id = (select auth.uid())
      and r.status = 'attended'
  )
);

create or replace function public.academy_admin_list_live_events()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if not exists (
    select 1 from private.academy_staff s
    where s.user_id = (select auth.uid()) and s.role = 'admin'
  ) then
    raise exception 'Administrator access required';
  end if;

  return coalesce((
    select jsonb_agg(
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
        'capacity', e.capacity,
        'meeting_provider', e.meeting_provider,
        'meeting_url', e.meeting_url,
        'has_recording', e.recording_storage_path is not null,
        'status', e.status,
        'registrations', (
          select count(*) from public.academy_live_event_registrations r
          where r.event_id = e.id and r.status in ('registered', 'attended')
        )
      )
      order by e.starts_at desc
    )
    from public.academy_live_events e
  ), '[]'::jsonb);
end
$function$;

create or replace function public.academy_admin_attach_live_event_recording(
  p_event_id uuid,
  p_storage_path text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_mime text;
begin
  if not exists (
    select 1 from private.academy_staff s
    where s.user_id = (select auth.uid()) and s.role = 'admin'
  ) then
    raise exception 'Administrator access required';
  end if;

  if p_storage_path is null
     or p_storage_path !~ ('^events/' || p_event_id::text || '/[^/]+$') then
    raise exception 'Recording path is not valid for this event';
  end if;

  select o.metadata ->> 'mimetype'
  into v_mime
  from storage.objects o
  where o.bucket_id = 'academy-instructor-content'
    and o.name = p_storage_path
    and coalesce(o.metadata ->> 'mimetype', '') in ('video/mp4', 'video/webm')
  limit 1;

  if v_mime is null then
    raise exception 'Uploaded MP4 or WebM recording was not found';
  end if;

  update public.academy_live_events
  set recording_storage_path = p_storage_path,
      updated_at = now()
  where id = p_event_id;

  if not found then
    raise exception 'Event not found';
  end if;

  return jsonb_build_object('event_id', p_event_id, 'has_recording', true);
end
$function$;

create or replace function public.academy_list_attended_event_recordings()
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
        'id', e.id,
        'slug', e.slug,
        'title', e.title,
        'description', e.description,
        'ends_at', e.ends_at
      )
      order by e.ends_at desc
    )
    from public.academy_live_events e
    join public.academy_live_event_registrations r on r.event_id = e.id
    where r.user_id = v_user
      and r.status = 'attended'
      and e.status = 'completed'
      and e.recording_storage_path is not null
  ), '[]'::jsonb);
end
$function$;

create or replace function public.academy_get_live_event_recording_path(p_event_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user uuid := (select auth.uid());
  v_path text;
begin
  if v_user is null then
    raise exception 'Authentication required';
  end if;

  select e.recording_storage_path
  into v_path
  from public.academy_live_events e
  join public.academy_live_event_registrations r on r.event_id = e.id
  where e.id = p_event_id
    and e.status = 'completed'
    and r.user_id = v_user
    and r.status = 'attended'
  limit 1;

  if v_path is null then
    raise exception 'Recording is unavailable or you are not eligible to view it';
  end if;

  return jsonb_build_object('storage_path', v_path);
end
$function$;

revoke all on function public.academy_admin_attach_live_event_recording(uuid, text) from public, anon;
grant execute on function public.academy_admin_attach_live_event_recording(uuid, text) to authenticated;
revoke all on function public.academy_list_attended_event_recordings() from public, anon;
grant execute on function public.academy_list_attended_event_recordings() to authenticated;
revoke all on function public.academy_get_live_event_recording_path(uuid) from public, anon;
grant execute on function public.academy_get_live_event_recording_path(uuid) to authenticated;
