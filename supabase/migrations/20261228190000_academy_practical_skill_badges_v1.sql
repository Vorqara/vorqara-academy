insert into public.academy_badge_definitions
  (id, slug, title, description, badge_type, course_id, lab_id, published)
values
  ('4cdb2b26-2a12-4f15-a6e3-4a8e1f80d001','practical-skill-beacon-alert-investigation','Vorqara Beacon — Practical Skills Badge','Awarded after instructor review and a passing submission for the Beacon alert-investigation practical lab. This is a practical skills badge, not a professional certification.','practical_skill',null,'2c285959-00e5-4878-8f6a-5a6c9b9d63f4',true),
  ('4cdb2b26-2a12-4f15-a6e3-4a8e1f80d002','practical-skill-entry-identity-lifecycle','Vorqara Entry — Practical Skills Badge','Awarded after instructor review and a passing submission for the Entry identity-lifecycle practical lab. This is a practical skills badge, not a professional certification.','practical_skill',null,'9217f372-94fe-4f8c-8642-40db919bc811',true),
  ('4cdb2b26-2a12-4f15-a6e3-4a8e1f80d003','practical-skill-flock-endpoint-triage','Vorqara Flock — Practical Skills Badge','Awarded after instructor review and a passing submission for the Flock endpoint-triage practical lab. This is a practical skills badge, not a professional certification.','practical_skill',null,'2e39133b-70a6-4927-bf08-c18c563c4d1b',true),
  ('4cdb2b26-2a12-4f15-a6e3-4a8e1f80d004','practical-skill-forge-secure-code-review','Vorqara Forge — Practical Skills Badge','Awarded after instructor review and a passing submission for the Forge secure-code-review practical lab. This is a practical skills badge, not a professional certification.','practical_skill',null,'60871dca-0e80-47d5-bc2a-101df0da396e',true),
  ('4cdb2b26-2a12-4f15-a6e3-4a8e1f80d005','practical-skill-keybox-privileged-access','Vorqara Keybox — Practical Skills Badge','Awarded after instructor review and a passing submission for the Keybox privileged-access practical lab. This is a practical skills badge, not a professional certification.','practical_skill',null,'315723d7-1730-4ad6-9fb6-d0fe4dd458ff',true),
  ('4cdb2b26-2a12-4f15-a6e3-4a8e1f80d006','practical-skill-spark-ai-output-risk','Vorqara Spark — Practical Skills Badge','Awarded after instructor review and a passing submission for the Spark AI-output-risk practical lab. This is a practical skills badge, not a professional certification.','practical_skill',null,'0565cdb7-2ac4-4ed1-9fca-5d5e41b32f99',true)
on conflict (slug) do update set
  title=excluded.title,
  description=excluded.description,
  badge_type=excluded.badge_type,
  course_id=null,
  lab_id=excluded.lab_id,
  published=true;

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
  v_award_id uuid;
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
    where b.lab_id = v_lab_id
      and b.badge_type = 'practical_skill'
      and b.published = true
    limit 1;

    if v_badge_id is not null then
      insert into public.academy_learner_badges(badge_id, user_id, evidence)
      values (
        v_badge_id,
        v_user_id,
        jsonb_build_object(
          'source', 'practical_lab_review',
          'submission_id', v_id,
          'lab_id', v_lab_id,
          'score', p_score,
          'reviewed_by', (select auth.uid()),
          'reviewed_at', now()
        )
      )
      on conflict (badge_id, user_id) do nothing
      returning id into v_award_id;

      if v_award_id is not null then
        insert into public.audit_events(actor_id, action, resource_type, resource_id, metadata)
        values (
          (select auth.uid()),
          'academy.practical_skill_badge.awarded',
          'academy_learner_badge',
          v_award_id::text,
          jsonb_build_object('learner_id', v_user_id, 'badge_id', v_badge_id, 'submission_id', v_id)
        );
      end if;
    end if;
  end if;

  return jsonb_build_object(
    'id', v_id,
    'status', p_status,
    'score', p_score,
    'badge_awarded', v_award_id is not null,
    'badge_id', v_badge_id
  );
end
$function$;

revoke all on function public.academy_admin_review_lab_submission(uuid,text,numeric,text) from public, anon;
grant execute on function public.academy_admin_review_lab_submission(uuid,text,numeric,text) to authenticated;
