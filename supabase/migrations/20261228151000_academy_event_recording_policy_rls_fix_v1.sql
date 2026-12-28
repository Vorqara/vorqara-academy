create or replace function private.academy_can_read_event_recording(
  p_event_id text,
  p_storage_path text
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select (select auth.uid()) is not null
    and exists (
      select 1
      from public.academy_live_events e
      join public.academy_live_event_registrations r on r.event_id = e.id
      where e.id::text = p_event_id
        and e.recording_storage_path = p_storage_path
        and e.status = 'completed'
        and r.user_id = (select auth.uid())
        and r.status = 'attended'
    );
$function$;

revoke all on function private.academy_can_read_event_recording(text, text) from public, anon;
grant execute on function private.academy_can_read_event_recording(text, text) to authenticated;

drop policy if exists "Attended learners read completed event recordings" on storage.objects;
create policy "Attended learners read completed event recordings"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'academy-instructor-content'
  and (storage.foldername(name))[1] = 'events'
  and (select private.academy_can_read_event_recording((storage.foldername(name))[2], name))
);
