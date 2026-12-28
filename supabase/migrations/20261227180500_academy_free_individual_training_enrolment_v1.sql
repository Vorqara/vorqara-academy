-- Free individual training: published course access is included with Academy registration.
-- Course assessments remain separate from paid professional certification examinations.
update public.courses set is_free=true where status='published';

create or replace function public.academy_enrol_free_course(p_course_id uuid)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare
 v_user_id uuid:=auth.uid();
 v_course public.courses%rowtype;
 v_enrollment public.enrollments%rowtype;
begin
 if v_user_id is null then raise exception 'Authentication required'; end if;
 select * into v_course from public.courses where id=p_course_id and status='published' and is_free=true;
 if not found then raise exception 'This course is not available for free individual enrolment'; end if;
 select * into v_enrollment from public.enrollments where learner_id=v_user_id and course_id=p_course_id limit 1;
 if found then
  if v_enrollment.status in ('active','completed') then
   return jsonb_build_object('enrollment_id',v_enrollment.id,'status',v_enrollment.status,'already_enrolled',true);
  end if;
  update public.enrollments set status='active' where id=v_enrollment.id returning * into v_enrollment;
 else
  insert into public.enrollments(course_id,learner_id,organization_id,status,progress_percent)
  values(p_course_id,v_user_id,null,'active',0) returning * into v_enrollment;
 end if;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values(v_user_id,'learner.free_course_enrolled','course',p_course_id::text,jsonb_build_object('enrollment_id',v_enrollment.id));
 return jsonb_build_object('enrollment_id',v_enrollment.id,'status',v_enrollment.status,'already_enrolled',false);
end;
$$;
revoke all on function public.academy_enrol_free_course(uuid) from public,anon;
grant execute on function public.academy_enrol_free_course(uuid) to authenticated;
