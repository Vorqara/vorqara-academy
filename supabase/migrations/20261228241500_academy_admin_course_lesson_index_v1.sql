-- Admin-only lesson index with unit readiness counts.
create or replace function public.academy_admin_list_course_lessons(p_course_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_result jsonb;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',l.id,'title',l.title,'module_title',m.title,'sort_order',l.sort_order,
 'unit_count',(select count(*) from public.academy_lesson_units u where u.lesson_id=l.id),
 'published_unit_count',(select count(*) from public.academy_lesson_units u where u.lesson_id=l.id and u.status='published'))
 order by m.sort_order,l.sort_order),'[]'::jsonb) into v_result from public.lessons l join public.course_modules m on m.id=l.module_id where m.course_id=p_course_id;
 return v_result;
end; $$;
revoke all on function public.academy_admin_list_course_lessons(uuid) from public,anon;
grant execute on function public.academy_admin_list_course_lessons(uuid) to authenticated;