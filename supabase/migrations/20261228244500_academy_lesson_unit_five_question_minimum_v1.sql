-- Raise the minimum formative assessment standard to five questions per instructional unit.
create or replace function public.academy_admin_save_lesson_unit(p_lesson_id uuid,p_unit jsonb,p_questions jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_unit_id uuid; v_q jsonb; v_question_id uuid; v_saved integer:=0;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 if jsonb_typeof(p_unit)<>'object' or jsonb_typeof(p_questions)<>'array' then raise exception 'Invalid unit payload'; end if;
 if length(trim(coalesce(p_unit->>'title','')))<8 or length(trim(coalesce(p_unit->>'content_md','')))<300 then raise exception 'Unit title or instructional content is too short'; end if;
 if jsonb_array_length(p_questions)<5 then raise exception 'Each instructional unit requires at least five knowledge-check questions'; end if;
 if not exists(select 1 from public.lessons where id=p_lesson_id) then raise exception 'Lesson not found'; end if;
 insert into public.academy_lesson_units(lesson_id,unit_order,title,learning_objectives,content_md,estimated_minutes,status)
 values(p_lesson_id,(p_unit->>'unit_order')::int,left(trim(p_unit->>'title'),180),
 coalesce(array(select jsonb_array_elements_text(coalesce(p_unit->'learning_objectives','[]'::jsonb))),'{}'),
 trim(p_unit->>'content_md'),greatest(5,least(180,coalesce((p_unit->>'estimated_minutes')::int,15))),'in_review')
 on conflict(lesson_id,unit_order) do update set title=excluded.title,learning_objectives=excluded.learning_objectives,
 content_md=excluded.content_md,estimated_minutes=excluded.estimated_minutes,status='in_review',updated_at=now()
 returning id into v_unit_id;
 for v_q in select value from jsonb_array_elements(p_questions) loop
  if length(trim(coalesce(v_q->>'prompt','')))<30 or jsonb_typeof(v_q->'options')<>'array' or jsonb_array_length(v_q->'options')<3
  or v_q->>'answer_key' not in ('A','B','C','D','E','F') or length(trim(coalesce(v_q->>'explanation','')))<40
  or not exists(select 1 from jsonb_array_elements(v_q->'options') opt where opt->>'key'=v_q->>'answer_key' and length(trim(coalesce(opt->>'text','')))>0)
  or exists(select 1 from jsonb_array_elements(v_q->'options') opt where opt->>'key' not in ('A','B','C','D','E','F') or length(trim(coalesce(opt->>'text','')))=0)
  then raise exception 'Each question needs a clear prompt, valid selectable options, a correct answer and explanatory rationale'; end if;
  insert into public.academy_unit_questions(unit_id,question_order,prompt,options,difficulty,status)
  values(v_unit_id,coalesce((v_q->>'question_order')::int,v_saved+1),trim(v_q->>'prompt'),v_q->'options',coalesce(v_q->>'difficulty','application'),'in_review')
  on conflict(unit_id,question_order) do update set prompt=excluded.prompt,options=excluded.options,difficulty=excluded.difficulty,status='in_review',updated_at=now()
  returning id into v_question_id;
  insert into private.academy_unit_answer_keys(question_id,answer_key,explanation,option_explanations,reviewed_by,reviewed_at)
  values(v_question_id,v_q->>'answer_key',trim(v_q->>'explanation'),coalesce(v_q->'option_explanations','{}'::jsonb),null,null)
  on conflict(question_id) do update set answer_key=excluded.answer_key,explanation=excluded.explanation,option_explanations=excluded.option_explanations,reviewed_by=null,reviewed_at=null,updated_at=now();
  v_saved:=v_saved+1;
 end loop;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values(auth.uid(),'lesson.unit.saved','lesson_unit',v_unit_id::text,jsonb_build_object('questions_saved',v_saved,'status','in_review'));
 return jsonb_build_object('unit_id',v_unit_id,'questions_saved',v_saved,'status','in_review');
end; $$;
revoke all on function public.academy_admin_save_lesson_unit(uuid,jsonb,jsonb) from public,anon;
grant execute on function public.academy_admin_save_lesson_unit(uuid,jsonb,jsonb) to authenticated;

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
  where q.unit_id=p_unit_id and q.status='in_review' and length(trim(k.explanation))>=40
   and jsonb_typeof(q.options)='array' and jsonb_array_length(q.options)>=3
   and exists(select 1 from jsonb_array_elements(q.options) opt where opt->>'key'=k.answer_key and length(trim(coalesce(opt->>'text','')))>0);
  if v_q_count<5 then raise exception 'At least five complete questions with reviewed answer keys are required before approval'; end if;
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

create or replace function public.academy_admin_publish_lesson_units(p_lesson_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_units integer; v_invalid integer;
begin
 if not public.academy_is_staff() then raise exception 'Academy administrator access required'; end if;
 select count(*) into v_units from public.academy_lesson_units where lesson_id=p_lesson_id and status='approved';
 if v_units<3 then raise exception 'A lesson requires at least three approved instructional units'; end if;
 select count(*) into v_invalid from public.academy_lesson_units u where u.lesson_id=p_lesson_id and u.status='approved' and (
  (select count(*) from public.academy_unit_questions q where q.unit_id=u.id and q.status='approved')<5
  or exists(select 1 from public.academy_unit_questions q where q.unit_id=u.id and q.status='approved'
   and not exists(select 1 from private.academy_unit_answer_keys k where k.question_id=q.id and length(trim(k.explanation))>=40 and k.reviewed_at is not null)));
 if v_invalid>0 then raise exception 'Every approved unit needs at least five approved questions with reviewed answer keys'; end if;
 update public.academy_lesson_units set status='published',updated_at=now() where lesson_id=p_lesson_id and status='approved';
 update public.academy_unit_questions q set status='published',updated_at=now() from public.academy_lesson_units u
 where q.unit_id=u.id and u.lesson_id=p_lesson_id and u.status='published' and q.status='approved';
 return jsonb_build_object('lesson_id',p_lesson_id,'published_units',v_units);
end; $$;
revoke all on function public.academy_admin_publish_lesson_units(uuid) from public,anon;
grant execute on function public.academy_admin_publish_lesson_units(uuid) to authenticated;