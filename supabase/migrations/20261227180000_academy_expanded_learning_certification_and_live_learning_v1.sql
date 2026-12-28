-- Vorqara Academy expanded learning and certification foundation.
-- Applied to the dedicated Academy Supabase project on 2026-12-27.
-- Sensitive question/answer data and write paths are service-role only.

create table if not exists public.academy_certification_programs (
 id uuid primary key default gen_random_uuid(), product_id uuid not null references public.products(id) on delete restrict,
 level text not null check(level in ('associate','professional','expert')), credential_code text not null unique,
 title text not null, duration_minutes integer not null default 80 check(duration_minutes=80),
 question_count integer not null default 100 check(question_count=100), pass_mark numeric(5,2) not null default 80 check(pass_mark=80),
 attempts_per_purchase integer not null check(attempts_per_purchase in (1,2)), validity_days integer not null default 730 check(validity_days=730),
 currency text check(currency in ('NGN','USD')), price_minor bigint check(price_minor is null or price_minor>=0),
 is_published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 unique(product_id,level), check((level='expert' and attempts_per_purchase=2) or (level<>'expert' and attempts_per_purchase=1))
);
create table if not exists public.academy_certification_questions (
 id uuid primary key default gen_random_uuid(), program_id uuid not null references public.academy_certification_programs(id) on delete cascade,
 prompt text not null check(length(trim(prompt))>=40), options jsonb not null check(jsonb_typeof(options)='array' and jsonb_array_length(options)>=4),
 answer_key text not null check(answer_key in ('A','B','C','D')), explanation text not null check(length(trim(explanation))>=20),
 domain text not null check(domain in ('technical','architecture','scenario')),
 difficulty text not null check(difficulty in ('associate','professional','expert')),
 review_status text not null default 'draft' check(review_status in ('draft','in_review','approved','published','retired')),
 reviewed_by uuid references auth.users(id) on delete set null, reviewed_at timestamptz,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index if not exists academy_cert_questions_program_status_idx on public.academy_certification_questions(program_id,review_status,domain,difficulty);
create table if not exists public.academy_certification_entitlements (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete restrict,
 program_id uuid not null references public.academy_certification_programs(id) on delete restrict,
 organization_id uuid references public.organizations(id) on delete set null, order_id uuid references public.commerce_orders(id) on delete set null,
 payment_reference text unique, attempts_included integer not null check(attempts_included in (1,2)),
 attempts_consumed integer not null default 0 check(attempts_consumed>=0 and attempts_consumed<=attempts_included),
 status text not null default 'active' check(status in ('pending_payment','active','exhausted','refunded','revoked','expired')),
 purchased_at timestamptz, expires_at timestamptz, created_at timestamptz not null default now()
);
create index if not exists academy_cert_entitlements_user_idx on public.academy_certification_entitlements(user_id,program_id,status);
create table if not exists public.academy_certification_attempts (
 id uuid primary key default gen_random_uuid(), entitlement_id uuid not null references public.academy_certification_entitlements(id) on delete restrict,
 program_id uuid not null references public.academy_certification_programs(id) on delete restrict,
 user_id uuid not null references auth.users(id) on delete restrict,
 status text not null default 'in_progress' check(status in ('in_progress','submitted','graded','expired','void')),
 started_at timestamptz not null default now(), deadline_at timestamptz not null, submitted_at timestamptz,
 question_ids uuid[] not null default '{}', answers jsonb not null default '{}'::jsonb, score numeric(5,2), passed boolean,
 created_at timestamptz not null default now(), check(deadline_at>started_at), check(score is null or (score>=0 and score<=100))
);
create index if not exists academy_cert_attempts_user_idx on public.academy_certification_attempts(user_id,program_id,started_at desc);
create table if not exists public.academy_learning_entitlements (
 id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete cascade,
 organization_id uuid references public.organizations(id) on delete cascade, product_id uuid references public.products(id) on delete cascade,
 course_id uuid references public.courses(id) on delete cascade,
 access_source text not null check(access_source in ('individual_free','organization_subscription','admin_grant','corporate_programme')),
 status text not null default 'active' check(status in ('active','suspended','expired','revoked')),
 source_reference text, starts_at timestamptz not null default now(), ends_at timestamptz, created_at timestamptz not null default now(),
 check(user_id is not null or organization_id is not null), check(ends_at is null or ends_at>starts_at)
);
create unique index if not exists academy_learning_entitlement_user_course_uq on public.academy_learning_entitlements(user_id,course_id) where user_id is not null and course_id is not null;
create index if not exists academy_learning_entitlement_org_product_idx on public.academy_learning_entitlements(organization_id,product_id,status);
create table if not exists public.academy_foundation_paths (
 id uuid primary key default gen_random_uuid(), slug text not null unique, title text not null, summary text not null,
 target_tracks text[] not null default '{}', modules jsonb not null default '[]'::jsonb check(jsonb_typeof(modules)='array'),
 readiness_required boolean not null default true, published boolean not null default false, sort_order integer not null default 0,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.academy_practical_labs (
 id uuid primary key default gen_random_uuid(), course_id uuid references public.courses(id) on delete cascade,
 product_id uuid references public.products(id) on delete cascade, slug text not null unique, title text not null, summary text not null,
 lab_type text not null check(lab_type in ('guided','scenario','architecture','advanced_challenge')),
 difficulty text not null check(difficulty in ('foundation','associate','professional','expert')), instructions_md text not null default '',
 estimated_minutes integer not null default 30 check(estimated_minutes>0),
 environment_type text not null default 'instructor_led' check(environment_type in ('instructor_led','simulation','isolated_sandbox','local_guided')),
 resource_limits jsonb not null default '{}'::jsonb, published boolean not null default false,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.academy_lab_submissions (
 id uuid primary key default gen_random_uuid(), lab_id uuid not null references public.academy_practical_labs(id) on delete restrict,
 user_id uuid not null references auth.users(id) on delete cascade,
 status text not null default 'in_progress' check(status in ('in_progress','submitted','reviewed','passed','needs_revision')),
 submission jsonb not null default '{}'::jsonb, score numeric(5,2), instructor_feedback text,
 started_at timestamptz not null default now(), submitted_at timestamptz, reviewed_at timestamptz,
 reviewed_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now()
);
create table if not exists public.academy_badge_definitions (
 id uuid primary key default gen_random_uuid(), slug text not null unique, title text not null, description text not null,
 badge_type text not null check(badge_type in ('course_completion','practical_skill')),
 course_id uuid references public.courses(id) on delete cascade, lab_id uuid references public.academy_practical_labs(id) on delete cascade,
 published boolean not null default false, created_at timestamptz not null default now(),
 check((badge_type='course_completion' and course_id is not null) or (badge_type='practical_skill' and lab_id is not null))
);
create table if not exists public.academy_learner_badges (
 id uuid primary key default gen_random_uuid(), badge_id uuid not null references public.academy_badge_definitions(id) on delete restrict,
 user_id uuid not null references auth.users(id) on delete cascade, awarded_at timestamptz not null default now(),
 evidence jsonb not null default '{}'::jsonb, unique(badge_id,user_id)
);
create table if not exists public.academy_instructors (
 id uuid primary key default gen_random_uuid(), user_id uuid not null unique references auth.users(id) on delete cascade,
 display_name text not null, biography text not null default '', expertise text[] not null default '{}',
 instructor_type text not null check(instructor_type in ('product_instructor','professional_instructor','guest_instructor')),
 approval_status text not null default 'pending' check(approval_status in ('pending','approved','suspended')),
 published boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.academy_live_events (
 id uuid primary key default gen_random_uuid(), slug text not null unique, title text not null, description text not null,
 event_type text not null check(event_type in ('webinar','live_class','workshop','certification_prep','product_demo')),
 is_free boolean not null default true, price_minor bigint check(price_minor is null or price_minor>=0), currency text check(currency in ('NGN','USD')),
 starts_at timestamptz not null, ends_at timestamptz not null, capacity integer check(capacity is null or capacity>0),
 meeting_provider text, meeting_url text, recording_storage_path text,
 status text not null default 'draft' check(status in ('draft','published','completed','cancelled')),
 created_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check(ends_at>starts_at), check(is_free or price_minor is not null)
);
create table if not exists public.academy_live_event_registrations (
 id uuid primary key default gen_random_uuid(), event_id uuid not null references public.academy_live_events(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 status text not null default 'registered' check(status in ('registered','attended','no_show','cancelled','pending_payment')),
 registered_at timestamptz not null default now(), attended_at timestamptz, unique(event_id,user_id)
);
create table if not exists public.academy_instructor_sessions (
 id uuid primary key default gen_random_uuid(), instructor_id uuid not null references public.academy_instructors(id) on delete restrict,
 course_id uuid references public.courses(id) on delete set null, event_id uuid references public.academy_live_events(id) on delete set null,
 title text not null, description text not null default '', session_type text not null check(session_type in ('live','recorded')),
 starts_at timestamptz, duration_minutes integer check(duration_minutes is null or duration_minutes>0),
 recording_storage_path text, transcript text, captions_storage_path text, resources jsonb not null default '[]'::jsonb,
 status text not null default 'draft' check(status in ('draft','review','approved','published','archived')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check((session_type='live' and starts_at is not null) or session_type='recorded')
);

insert into public.academy_certification_programs(product_id,level,credential_code,title,attempts_per_purchase)
select p.id,v.level,v.code,p.name||' '||initcap(v.level)||' Certification',v.attempts
from public.products p cross join lateral(values
 ('associate','VFCA',1),('professional','VFCP',1),('expert','VFCE',2)
) v(level,code,attempts) where p.slug='flock' on conflict(product_id,level) do nothing;
insert into public.academy_certification_programs(product_id,level,credential_code,title,attempts_per_purchase)
select p.id,v.level,v.code,p.name||' '||initcap(v.level)||' Certification',v.attempts
from public.products p cross join lateral(values
 ('associate','VEICA',1),('professional','VEICP',1),('expert','VEICE',2)
) v(level,code,attempts) where p.slug='entry' on conflict(product_id,level) do nothing;
insert into public.academy_certification_programs(product_id,level,credential_code,title,attempts_per_purchase)
select p.id,v.level,v.code,p.name||' '||initcap(v.level)||' Certification',v.attempts
from public.products p cross join lateral(values
 ('associate','VKPCA',1),('professional','VKPCP',1),('expert','VKPCE',2)
) v(level,code,attempts) where p.slug='keybox' on conflict(product_id,level) do nothing;
insert into public.academy_certification_programs(product_id,level,credential_code,title,attempts_per_purchase)
select p.id,v.level,v.code,p.name||' '||initcap(v.level)||' Certification',v.attempts
from public.products p cross join lateral(values
 ('associate','VFACA',1),('professional','VFACP',1),('expert','VFACE',2)
) v(level,code,attempts) where p.slug='forge' on conflict(product_id,level) do nothing;
insert into public.academy_certification_programs(product_id,level,credential_code,title,attempts_per_purchase)
select p.id,v.level,v.code,p.name||' '||initcap(v.level)||' Certification',v.attempts
from public.products p cross join lateral(values
 ('associate','VBSA',1),('professional','VBSP',1),('expert','VBSE',2)
) v(level,code,attempts) where p.slug='beacon' on conflict(product_id,level) do nothing;
insert into public.academy_certification_programs(product_id,level,credential_code,title,attempts_per_purchase)
select p.id,v.level,v.code,p.name||' '||initcap(v.level)||' Certification',v.attempts
from public.products p cross join lateral(values
 ('associate','VSASCA',1),('professional','VSASCP',1),('expert','VSASCE',2)
) v(level,code,attempts) where p.slug='spark' on conflict(product_id,level) do nothing;

insert into public.academy_foundation_paths(slug,title,summary,target_tracks,modules,readiness_required,published,sort_order)
values
('cybersecurity-foundations','Cybersecurity Foundations','Core security concepts, threats, controls and operational principles for Academy learners.',array['sales','sales_technical','technical'],jsonb_build_array('Security principles and risk','Threats, vulnerabilities and controls','Identity, access and least privilege','Monitoring and incident response'),true,true,10),
('networking-infrastructure-foundations','Networking & Infrastructure Foundations','Networking, operating systems and infrastructure concepts for product learning.',array['sales_technical','technical'],jsonb_build_array('TCP/IP, OSI and addressing','DNS, DHCP, routing and switching','Firewalls, segmentation and VPNs','Windows, Linux, servers and cloud basics'),true,true,20),
('enterprise-technology-business-foundations','Enterprise Technology & Business Foundations','Enterprise environments, stakeholder discovery, risk and commercial context.',array['sales','sales_technical'],jsonb_build_array('Enterprise IT environments','Business risk and security requirements','Stakeholder discovery and procurement','Deployment and licensing concepts'),true,true,30)
on conflict(slug) do nothing;

alter table public.academy_certification_programs enable row level security;
alter table public.academy_certification_questions enable row level security;
alter table public.academy_certification_entitlements enable row level security;
alter table public.academy_certification_attempts enable row level security;
alter table public.academy_learning_entitlements enable row level security;
alter table public.academy_foundation_paths enable row level security;
alter table public.academy_practical_labs enable row level security;
alter table public.academy_lab_submissions enable row level security;
alter table public.academy_badge_definitions enable row level security;
alter table public.academy_learner_badges enable row level security;
alter table public.academy_instructors enable row level security;
alter table public.academy_live_events enable row level security;
alter table public.academy_live_event_registrations enable row level security;
alter table public.academy_instructor_sessions enable row level security;

revoke all on public.academy_certification_questions,public.academy_certification_attempts,public.academy_certification_entitlements,
 public.academy_learning_entitlements,public.academy_lab_submissions,public.academy_learner_badges,
 public.academy_live_event_registrations,public.academy_instructors,public.academy_instructor_sessions from anon,authenticated;
grant select on public.academy_certification_programs,public.academy_foundation_paths,public.academy_practical_labs,
 public.academy_badge_definitions,public.academy_live_events to anon,authenticated;
grant select on public.academy_certification_entitlements,public.academy_certification_attempts,public.academy_learning_entitlements,
 public.academy_lab_submissions,public.academy_learner_badges,public.academy_live_event_registrations,
 public.academy_instructors,public.academy_instructor_sessions to authenticated;

create policy "published certification programmes are visible" on public.academy_certification_programs for select to anon,authenticated using(is_published=true);
create policy "published foundation paths are visible" on public.academy_foundation_paths for select to anon,authenticated using(published=true);
create policy "published practical labs are visible" on public.academy_practical_labs for select to authenticated using(published=true);
create policy "published badge definitions are visible" on public.academy_badge_definitions for select to authenticated using(published=true);
create policy "published live events are visible" on public.academy_live_events for select to anon,authenticated using(status='published');
create policy "learners view own certification entitlements" on public.academy_certification_entitlements for select to authenticated using(user_id=(select auth.uid()));
create policy "learners view own certification attempts" on public.academy_certification_attempts for select to authenticated using(user_id=(select auth.uid()));
create policy "learners view own learning entitlements" on public.academy_learning_entitlements for select to authenticated using(user_id=(select auth.uid()) or exists(select 1 from public.organization_members m where m.organization_id=academy_learning_entitlements.organization_id and m.user_id=(select auth.uid())));
create policy "learners view own lab submissions" on public.academy_lab_submissions for select to authenticated using(user_id=(select auth.uid()));
create policy "learners view own badges" on public.academy_learner_badges for select to authenticated using(user_id=(select auth.uid()));
create policy "learners view own event registrations" on public.academy_live_event_registrations for select to authenticated using(user_id=(select auth.uid()));
create policy "approved instructors are visible" on public.academy_instructors for select to authenticated using(published=true and approval_status='approved');
create policy "published instructor sessions are visible" on public.academy_instructor_sessions for select to authenticated using(status='published');

grant all on public.academy_certification_questions,public.academy_certification_attempts,public.academy_certification_entitlements,
 public.academy_learning_entitlements,public.academy_lab_submissions,public.academy_learner_badges,
 public.academy_live_event_registrations,public.academy_instructors,public.academy_instructor_sessions,
 public.academy_certification_programs,public.academy_foundation_paths,public.academy_practical_labs,
 public.academy_badge_definitions,public.academy_live_events to service_role;
