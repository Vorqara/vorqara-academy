insert into public.academy_badge_definitions
  (id, slug, title, description, badge_type, course_id, lab_id, published)
select
  gen_random_uuid(),
  'course-completion-' || c.slug,
  c.title || ' — Course Completion Badge',
  'Awarded when the learner completes this Academy course. This learning badge is not a professional certification.',
  'course_completion',
  c.id,
  null,
  true
from public.courses c
where c.status = 'published'
on conflict (slug) do update set
  title = excluded.title,
  description = excluded.description,
  badge_type = excluded.badge_type,
  course_id = excluded.course_id,
  lab_id = null,
  published = true;

create or replace function public.academy_award_course_completion_badge()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_award_id uuid;
  v_badge_id uuid;
begin
  if new.status = 'completed' or coalesce(new.progress_percent, 0) >= 100 then
    insert into public.academy_learner_badges(badge_id, user_id, evidence)
    select
      b.id,
      new.learner_id,
      jsonb_build_object(
        'source', 'course_completion',
        'course_id', new.course_id,
        'enrollment_id', new.id,
        'progress_percent', new.progress_percent,
        'completed_at', now()
      )
    from public.academy_badge_definitions b
    where b.course_id = new.course_id
      and b.badge_type = 'course_completion'
      and b.published = true
    on conflict (badge_id, user_id) do nothing
    returning id, badge_id into v_award_id, v_badge_id;

    if v_award_id is not null then
      insert into public.audit_events(actor_id, action, resource_type, resource_id, metadata)
      values (
        new.learner_id,
        'academy.course_completion_badge.awarded',
        'academy_learner_badge',
        v_award_id::text,
        jsonb_build_object(
          'learner_id', new.learner_id,
          'badge_id', v_badge_id,
          'course_id', new.course_id,
          'enrollment_id', new.id
        )
      );
    end if;
  end if;

  return new;
end
$function$;

revoke all on function public.academy_award_course_completion_badge() from public, anon, authenticated;
