create or replace function public.academy_award_practical_skill_badge()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_award_id uuid;
  v_badge_id uuid;
begin
  if new.status = 'passed' then
    insert into public.academy_learner_badges(badge_id, user_id, evidence)
    select
      b.id,
      new.user_id,
      jsonb_build_object(
        'source', 'practical_lab_review',
        'lab_id', new.lab_id,
        'submission_id', new.id,
        'score', new.score,
        'reviewed_by', new.reviewed_by,
        'reviewed_at', new.reviewed_at
      )
    from public.academy_badge_definitions b
    where b.lab_id = new.lab_id
      and b.badge_type = 'practical_skill'
      and b.published = true
    on conflict (badge_id, user_id) do nothing
    returning id, badge_id into v_award_id, v_badge_id;

    if v_award_id is not null then
      insert into public.audit_events(actor_id, action, resource_type, resource_id, metadata)
      values (
        coalesce(new.reviewed_by, new.user_id),
        'academy.practical_skill_badge.awarded',
        'academy_learner_badge',
        v_award_id::text,
        jsonb_build_object(
          'learner_id', new.user_id,
          'badge_id', v_badge_id,
          'lab_id', new.lab_id,
          'submission_id', new.id
        )
      );
    end if;
  end if;

  return new;
end
$function$;

revoke all on function public.academy_award_practical_skill_badge() from public, anon, authenticated;

create or replace function public.academy_admin_review_lab_submission(
  p_submission_id uuid,
  p_status text,
  p_score numeric,
  p_feedback text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_id uuid;
  v_lab_id uuid;
  v_user_id uuid;
  v_badge_id uuid;
  v_badge_awarded boolean := false;
begin
  if not exists (
    select 1 from private.academy_staff s
    where s.user_id = (select auth.uid()) and s.role = 'admin'
  ) then
    raise exception 'Administrator access required';
  end if;

  if p_status not in ('reviewed','passed','needs_revision') then
    raise exception 'Invalid review outcome';
  end if;
  if p_score is not null and (p_score < 0 or p_score > 100) then
    raise exception 'Score must be between 0 and 100';
  end if;
  if length(trim(coalesce(p_feedback,''))) < 10 or length(p_feedback) > 5000 then
    raise exception 'Feedback must be 10–5000 characters';
  end if;

  update public.academy_lab_submissions
  set status = p_status,
      score = p_score,
      instructor_feedback = trim(p_feedback),
      reviewed_at = now(),
      reviewed_by = (select auth.uid())
  where id = p_submission_id
    and status in ('submitted','reviewed','needs_revision')
  returning id, lab_id, user_id into v_id, v_lab_id, v_user_id;

  if v_id is null then
    raise exception 'Submission not found or cannot be reviewed';
  end if;

  if p_status = 'passed' then
    select b.id into v_badge_id
    from public.academy_badge_definitions b
    join public.academy_learner_badges lb on lb.badge_id = b.id
    where b.lab_id = v_lab_id
      and b.badge_type = 'practical_skill'
      and b.published = true
      and lb.user_id = v_user_id
    limit 1;
    v_badge_awarded := v_badge_id is not null;
  end if;

  return jsonb_build_object(
    'id', v_id,
    'status', p_status,
    'score', p_score,
    'badge_awarded', v_badge_awarded,
    'badge_id', v_badge_id
  );
end
$function$;

revoke all on function public.academy_admin_review_lab_submission(uuid,text,numeric,text) from public, anon;
grant execute on function public.academy_admin_review_lab_submission(uuid,text,numeric,text) to authenticated;
