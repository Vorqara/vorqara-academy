alter table public.academy_lesson_units add column if not exists sources jsonb not null default '[]'::jsonb;
do $$ begin
 if not exists(select 1 from pg_constraint where conname='academy_lesson_units_sources_array_check') then
  alter table public.academy_lesson_units add constraint academy_lesson_units_sources_array_check check(jsonb_typeof(sources)='array');
 end if;
end $$;
create or replace function public.academy_admin_save_unit_sources(p_unit_id uuid,p_sources jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_count integer;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if jsonb_typeof(p_sources)<>'array' then raise exception 'Sources must be an array'; end if;
 if exists(select 1 from jsonb_array_elements(p_sources) s where length(trim(coalesce(s->>'title','')))<3 or coalesce(s->>'url','') !~ '^https://' or length(trim(coalesce(s->>'publisher','')))<2) then
  raise exception 'Each source needs a title, publisher and secure HTTPS URL';
 end if;
 update public.academy_lesson_units set sources=p_sources,updated_at=now() where id=p_unit_id;
 if not found then raise exception 'Unit not found'; end if;
 select jsonb_array_length(p_sources) into v_count;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values(auth.uid(),'lesson.unit.sources.saved','lesson_unit',p_unit_id::text,jsonb_build_object('source_count',v_count));
 return jsonb_build_object('unit_id',p_unit_id,'source_count',v_count);
end; $$;
revoke all on function public.academy_admin_save_unit_sources(uuid,jsonb) from public,anon;
grant execute on function public.academy_admin_save_unit_sources(uuid,jsonb) to authenticated;
