-- Professional lesson architecture: three or more authored units per lesson,
-- unit-level formative MCQs, protected answer keys, learner feedback and history.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
create table if not exists public.academy_lesson_units (
 id uuid primary key default gen_random_uuid(), lesson_id uuid not null references public.lessons(id) on delete cascade,
 unit_order integer not null check(unit_order between 1 and 20), title text not null check(length(trim(title)) >= 8),
 learning_objectives text[] not null default '{}', content_md text not null check(length(trim(content_md)) >= 300),
 estimated_minutes integer not null default 15 check(estimated_minutes between 5 and 180),
 status text not null default 'draft' check(status in ('draft','in_review','approved','published','retired')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(lesson_id,unit_order)
);
create index if not exists academy_lesson_units_lesson_idx on public.academy_lesson_units(lesson_id,unit_order);
create table if not exists public.academy_unit_questions (
 id uuid primary key default gen_random_uuid(), unit_id uuid not null references public.academy_lesson_units(id) on delete cascade,
 question_order integer not null check(question_order between 1 and 30), prompt text not null check(length(trim(prompt)) >= 30),
 options jsonb not null check(jsonb_typeof(options)='array' and jsonb_array_length(options) between 3 and 6),
 difficulty text not null default 'application' check(difficulty in ('knowledge','application','analysis')),
 status text not null default 'draft' check(status in ('draft','in_review','approved','published','retired')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(unit_id,question_order)
);
create index if not exists academy_unit_questions_unit_idx on public.academy_unit_questions(unit_id,question_order);
create table if not exists private.academy_unit_answer_keys (
 question_id uuid primary key references public.academy_unit_questions(id) on delete cascade,
 answer_key text not null check(answer_key in ('A','B','C','D','E','F')),
 explanation text not null check(length(trim(explanation)) >= 40),
 option_explanations jsonb not null default '{}'::jsonb,
 reviewed_by uuid references auth.users(id) on delete set null, reviewed_at timestamptz,
 updated_at timestamptz not null default now()
);
revoke all on private.academy_unit_answer_keys from public, anon, authenticated;
create table if not exists public.academy_unit_quiz_attempts (
 id uuid primary key default gen_random_uuid(), unit_id uuid not null references public.academy_lesson_units(id) on delete cascade,
 learner_id uuid not null references auth.users(id) on delete cascade, answers jsonb not null default '{}'::jsonb,
 score numeric(5,2) not null check(score between 0 and 100), question_count integer not null check(question_count > 0),
 correct_count integer not null check(correct_count between 0 and question_count), feedback jsonb not null default '[]'::jsonb,
 submitted_at timestamptz not null default now()
);
create index if not exists academy_unit_attempts_learner_idx on public.academy_unit_quiz_attempts(learner_id,unit_id,submitted_at desc);
alter table public.academy_lesson_units enable row level security;
alter table public.academy_unit_questions enable row level security;
alter table public.academy_unit_quiz_attempts enable row level security;
revoke all on public.academy_lesson_units, public.academy_unit_questions, public.academy_unit_quiz_attempts from anon, authenticated;
grant select on public.academy_lesson_units, public.academy_unit_questions to authenticated;
grant select on public.academy_unit_quiz_attempts to authenticated;
create policy "learners read published units for visible lessons" on public.academy_lesson_units for select to authenticated using (
 status='published' and exists (select 1 from public.lessons l join public.course_modules m on m.id=l.module_id join public.courses c on c.id=m.course_id
 where l.id=academy_lesson_units.lesson_id and c.status='published' and (l.is_preview=true or exists (
 select 1 from public.enrollments e where e.course_id=c.id and e.learner_id=(select auth.uid()) and e.status in ('active','completed'))))
);
create policy "learners read published questions for visible units" on public.academy_unit_questions for select to authenticated using (
 status='published' and exists (select 1 from public.academy_lesson_units u where u.id=academy_unit_questions.unit_id and u.status='published')
);
create policy "learners read own unit quiz attempts" on public.academy_unit_quiz_attempts for select to authenticated using (learner_id=(select auth.uid()));
create or replace function public.academy_submit_unit_quiz(p_unit_id uuid,p_answers jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := auth.uid(); v_count integer; v_correct integer := 0; v_score numeric(5,2); v_feedback jsonb; v_attempt_id uuid;
begin
 if v_uid is null then raise exception 'Authentication required'; end if;
 if jsonb_typeof(p_answers) <> 'object' then raise exception 'Answers must be an object'; end if;
 if not exists (select 1 from public.academy_lesson_units u join public.lessons l on l.id=u.lesson_id join public.course_modules m on m.id=l.module_id join public.courses c on c.id=m.course_id
 where u.id=p_unit_id and u.status='published' and c.status='published' and (l.is_preview=true or exists (
 select 1 from public.enrollments e where e.course_id=c.id and e.learner_id=v_uid and e.status in ('active','completed'))))
 then raise exception 'Unit is unavailable'; end if;
 select count(*) into v_count from public.academy_unit_questions q join private.academy_unit_answer_keys k on k.question_id=q.id
 where q.unit_id=p_unit_id and q.status='published';
 if v_count=0 then raise exception 'This unit assessment is not available yet'; end if;
 if (select count(*) from jsonb_object_keys(p_answers)) <> v_count then raise exception 'Submit an answer for every published question'; end if;
 if exists (select 1 from jsonb_each_text(p_answers) a where a.value not in ('A','B','C','D','E','F')
 or not exists (select 1 from public.academy_unit_questions q where q.id::text=a.key and q.unit_id=p_unit_id and q.status='published'))
 then raise exception 'Invalid answer selection'; end if;
 select count(*) into v_correct from public.academy_unit_questions q join private.academy_unit_answer_keys k on k.question_id=q.id
 join jsonb_each_text(p_answers) a on a.key=q.id::text and a.value=k.answer_key where q.unit_id=p_unit_id and q.status='published';
 v_score := round((v_correct::numeric / v_count::numeric)*100,2);
 select jsonb_agg(jsonb_build_object('question_id',q.id,'correct',coalesce(a.value=k.answer_key,false),'correct_option',k.answer_key,
 'explanation',k.explanation,'option_explanations',k.option_explanations) order by q.question_order) into v_feedback
 from public.academy_unit_questions q join private.academy_unit_answer_keys k on k.question_id=q.id
 left join jsonb_each_text(p_answers) a on a.key=q.id::text where q.unit_id=p_unit_id and q.status='published';
 insert into public.academy_unit_quiz_attempts(unit_id,learner_id,answers,score,question_count,correct_count,feedback)
 values(p_unit_id,v_uid,p_answers,v_score,v_count,v_correct,v_feedback) returning id into v_attempt_id;
 return jsonb_build_object('attempt_id',v_attempt_id,'score',v_score,'correct_count',v_correct,'question_count',v_count,'passed',v_score>=70,'feedback',v_feedback);
end; $$;
revoke all on function public.academy_submit_unit_quiz(uuid,jsonb) from public, anon;
grant execute on function public.academy_submit_unit_quiz(uuid,jsonb) to authenticated;
