-- Include author-managed source references in the staff lesson-unit editor.
create or replace function public.academy_admin_get_lesson_units(p_lesson_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_result jsonb;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',u.id,'lesson_id',u.lesson_id,'unit_order',u.unit_order,'title',u.title,
 'learning_objectives',u.learning_objectives,'content_md',u.content_md,'sources',u.sources,'estimated_minutes',u.estimated_minutes,'status',u.status,
 'questions',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'question_order',q.question_order,'prompt',q.prompt,'options',q.options,'difficulty',q.difficulty,'status',q.status,'answer_key',k.answer_key,'explanation',k.explanation,'option_explanations',k.option_explanations)
 order by q.question_order) from public.academy_unit_questions q left join private.academy_unit_answer_keys k on k.question_id=q.id where q.unit_id=u.id),'[]'::jsonb))
 order by u.unit_order),'[]'::jsonb) into v_result from public.academy_lesson_units u where u.lesson_id=p_lesson_id;
 return v_result;
end; $$;
revoke all on function public.academy_admin_get_lesson_units(uuid) from public,anon;
grant execute on function public.academy_admin_get_lesson_units(uuid) to authenticated;