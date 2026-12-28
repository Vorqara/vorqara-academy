-- Staff review workflow for instructional units and answer-key quality.
create or replace function public.academy_admin_get_lesson_units(p_lesson_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_result jsonb;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',u.id,'lesson_id',u.lesson_id,'unit_order',u.unit_order,'title',u.title,'learning_objectives',u.learning_objectives,'content_md',u.content_md,'estimated_minutes',u.estimated_minutes,'status',u.status,
 'questions',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'question_order',q.question_order,'prompt',q.prompt,'options',q.options,'difficulty',q.difficulty,'status',q.status,'answer_key',k.answer_key,'explanation',k.explanation,'option_explanations',k.option_explanations) order by q.question_order) from public.academy_unit_questions q left join private.academy_unit_answer_keys k on k.question_id=q.id where q.unit_id=u.id),'[]'::jsonb)) order by u.unit_order),'[]'::jsonb)
 into v_result from public.academy_lesson_units u where u.lesson_id=p_lesson_id;
 return v_result;
end; $$;
revoke all on function public.academy_admin_get_lesson_units(uuid) from public,anon;
grant execute on function public.academy_admin_get_lesson_units(uuid) to authenticated;
create or replace function public.academy_admin_review_lesson_unit(p_unit_id uuid,p_decision text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_lesson_id uuid; v_q_count integer;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if p_decision not in ('approve','return_to_draft') then raise exception 'Unsupported review decision'; end if;
 select lesson_id into v_lesson_id from public.academy_lesson_units where id=p_unit_id for update;
 if v_lesson_id is null then raise exception 'Unit not found'; end if;
 if p_decision='approve' then
  select count(*) into v_q_count from public.academy_unit_questions q join private.academy_unit_answer_keys k on k.question_id=q.id
  where q.unit_id=p_unit_id and q.status='in_review' and length(trim(k.explanation))>=40;
  if v_q_count<3 then raise exception 'At least three complete questions with explanations are required before approval'; end if;
  update public.academy_lesson_units set status='approved',updated_at=now() where id=p_unit_id;
  update public.academy_unit_questions set status='approved',updated_at=now() where unit_id=p_unit_id and status='in_review';
  update private.academy_unit_answer_keys set reviewed_by=auth.uid(),reviewed_at=now(),updated_at=now()
  where question_id in (select id from public.academy_unit_questions where unit_id=p_unit_id and status='approved');
 else
  update public.academy_lesson_units set status='draft',updated_at=now() where id=p_unit_id;
  update public.academy_unit_questions set status='draft',updated_at=now() where unit_id=p_unit_id and status in ('in_review','approved');
 end if;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values(auth.uid(),'lesson.unit.reviewed','lesson_unit',p_unit_id::text,jsonb_build_object('decision',p_decision));
 return jsonb_build_object('unit_id',p_unit_id,'decision',p_decision,'lesson_id',v_lesson_id);
end; $$;
revoke all on function public.academy_admin_review_lesson_unit(uuid,text) from public,anon;
grant execute on function public.academy_admin_review_lesson_unit(uuid,text) to authenticated;
