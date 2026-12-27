-- Award course-completion and assessed practical-skill badges separately from professional certificates.
insert into public.academy_badge_definitions(slug,title,description,badge_type,course_id,published)
select 'course-completion-'||c.slug,'Course Completed: '||c.title,
 'Awarded after completing the published course and all required lessons. This is a learning badge, not a professional certification.',
 'course_completion',c.id,true
from public.courses c where c.status='published' on conflict(slug) do nothing;

create or replace function public.academy_award_course_completion_badge()
returns trigger language plpgsql security definer set search_path=public,pg_temp as $$
begin
 if new.status='completed' or coalesce(new.progress_percent,0)>=100 then
  insert into public.academy_learner_badges(badge_id,user_id,evidence)
  select b.id,new.learner_id,jsonb_build_object('course_id',new.course_id,'enrollment_id',new.id,'awarded_by','course_completion')
  from public.academy_badge_definitions b where b.course_id=new.course_id and b.badge_type='course_completion' and b.published
  on conflict(badge_id,user_id) do nothing;
 end if;
 return new;
end;
$$;
drop trigger if exists academy_course_completion_badge on public.enrollments;
create trigger academy_course_completion_badge after insert or update of status,progress_percent on public.enrollments
for each row execute function public.academy_award_course_completion_badge();

create or replace function public.academy_award_practical_skill_badge()
returns trigger language plpgsql security definer set search_path=public,pg_temp as $$
begin
 if new.status='passed' then
  insert into public.academy_learner_badges(badge_id,user_id,evidence)
  select b.id,new.user_id,jsonb_build_object('lab_id',new.lab_id,'submission_id',new.id,'awarded_by','assessed_lab')
  from public.academy_badge_definitions b where b.lab_id=new.lab_id and b.badge_type='practical_skill' and b.published
  on conflict(badge_id,user_id) do nothing;
 end if;
 return new;
end;
$$;
drop trigger if exists academy_practical_skill_badge on public.academy_lab_submissions;
create trigger academy_practical_skill_badge after insert or update of status on public.academy_lab_submissions
for each row execute function public.academy_award_practical_skill_badge();
