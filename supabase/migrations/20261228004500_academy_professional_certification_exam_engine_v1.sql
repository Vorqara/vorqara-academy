-- Separate, secure professional certification examination engine.
create table if not exists public.academy_certification_certificates (
 id uuid primary key default gen_random_uuid(),
 attempt_id uuid not null unique references public.academy_certification_attempts(id) on delete restrict,
 entitlement_id uuid not null references public.academy_certification_entitlements(id) on delete restrict,
 program_id uuid not null references public.academy_certification_programs(id) on delete restrict,
 user_id uuid not null references auth.users(id) on delete restrict,
 credential_number text not null unique,
 verification_token uuid not null unique default gen_random_uuid(),
 issued_at timestamptz not null default now(),
 expires_at timestamptz not null,
 revoked_at timestamptz,
 created_at timestamptz not null default now(),
 check(expires_at>issued_at)
);
alter table public.academy_certification_certificates enable row level security;
revoke all on public.academy_certification_certificates from anon,authenticated;
drop policy if exists "deny direct certification certificate access" on public.academy_certification_certificates;
create policy "deny direct certification certificate access" on public.academy_certification_certificates
 for all to anon,authenticated using(false) with check(false);
create unique index if not exists academy_certification_one_active_attempt_per_user_program
 on public.academy_certification_attempts(user_id,program_id) where status='in_progress';

create or replace function public.academy_certification_start(p_program_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare
 v_user uuid:=auth.uid(); v_program public.academy_certification_programs%rowtype;
 v_entitlement public.academy_certification_entitlements%rowtype; v_attempt_id uuid;
 v_question_ids uuid[]; v_questions jsonb; v_bank_count integer;
begin
 if v_user is null then raise exception 'Sign in required'; end if;
 select * into v_program from public.academy_certification_programs where id=p_program_id and is_published=true;
 if not found then raise exception 'Professional certification programme is not available'; end if;
 update public.academy_certification_attempts a set status='expired',submitted_at=now(),answers='{}'::jsonb
 where a.user_id=v_user and a.program_id=p_program_id and a.status='in_progress' and a.deadline_at<=now();
 if exists(select 1 from public.academy_certification_attempts a where a.user_id=v_user and a.program_id=p_program_id and a.status='in_progress')
 then raise exception 'A professional certification attempt is already in progress'; end if;
 select count(*) into v_bank_count from public.academy_certification_questions q
 where q.program_id=p_program_id and q.review_status in('approved','published');
 if v_bank_count<200 then raise exception 'This certification examination is not yet ready for delivery'; end if;
 select * into v_entitlement from public.academy_certification_entitlements e
 where e.user_id=v_user and e.program_id=p_program_id and e.status='active'
 and e.attempts_consumed<e.attempts_included and (e.expires_at is null or e.expires_at>now())
 order by e.purchased_at asc nulls last,e.created_at asc limit 1 for update skip locked;
 if not found then raise exception 'No active professional certification examination entitlement is available for this account'; end if;
 if v_entitlement.attempts_included<>v_program.attempts_per_purchase then
  raise exception 'The examination entitlement does not match the programme attempt policy'; end if;
 select array_agg(x.id order by x.random_order) into v_question_ids from(
  select q.id,row_number() over(order by random()) random_order
  from public.academy_certification_questions q
  where q.program_id=p_program_id and q.review_status in('approved','published')
  order by random() limit 100
 ) x;
 if coalesce(array_length(v_question_ids,1),0)<>100 then raise exception 'Unable to prepare the professional certification examination'; end if;
 update public.academy_certification_entitlements set attempts_consumed=attempts_consumed+1
 where id=v_entitlement.id returning * into v_entitlement;
 insert into public.academy_certification_attempts(entitlement_id,program_id,user_id,status,started_at,deadline_at,question_ids,answers)
 values(v_entitlement.id,p_program_id,v_user,'in_progress',now(),
  now()+make_interval(mins=>v_program.duration_minutes),v_question_ids,'{}'::jsonb)
 returning id into v_attempt_id;
 select coalesce(jsonb_agg(jsonb_build_object('id',q.id,'prompt',q.prompt,'options',q.options,
  'domain',q.domain,'difficulty',q.difficulty) order by array_position(v_question_ids,q.id)),'[]'::jsonb)
 into v_questions from public.academy_certification_questions q where q.id=any(v_question_ids);
 insert into public.audit_events(actor_id,organization_id,action,resource_type,resource_id,metadata)
 values(v_user,v_entitlement.organization_id,'certification.exam.started','academy_certification_attempt',
  v_attempt_id::text,jsonb_build_object('program_id',p_program_id,'entitlement_id',v_entitlement.id,
  'question_count',100,'deadline_at',now()+make_interval(mins=>v_program.duration_minutes)));
 return jsonb_build_object('attempt_id',v_attempt_id,'program_id',p_program_id,'title',v_program.title,
  'credential_code',v_program.credential_code,'duration_minutes',v_program.duration_minutes,
  'deadline_at',now()+make_interval(mins=>v_program.duration_minutes),'question_count',100,
  'questions',v_questions,'attempts_consumed',v_entitlement.attempts_consumed,
  'attempts_included',v_entitlement.attempts_included);
exception when unique_violation then raise exception 'A professional certification attempt is already in progress';
end $function$;

create or replace function public.academy_certification_submit(p_attempt_id uuid,p_answers jsonb)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare
 v_user uuid:=auth.uid(); v_attempt public.academy_certification_attempts%rowtype;
 v_program public.academy_certification_programs%rowtype;
 v_entitlement public.academy_certification_entitlements%rowtype;
 v_question record; v_total integer:=0; v_correct integer:=0; v_score numeric; v_passed boolean;
 v_certificate_id uuid; v_credential_number text; v_verification_token uuid; v_expires_at timestamptz;
begin
 if v_user is null then raise exception 'Sign in required'; end if;
 if p_answers is null or jsonb_typeof(p_answers)<>'object' then raise exception 'Answers must be submitted as an object'; end if;
 select * into v_attempt from public.academy_certification_attempts where id=p_attempt_id and user_id=v_user for update;
 if not found or v_attempt.status<>'in_progress' then raise exception 'Active professional certification attempt not found'; end if;
 select * into v_program from public.academy_certification_programs where id=v_attempt.program_id;
 select * into v_entitlement from public.academy_certification_entitlements where id=v_attempt.entitlement_id for update;
 if now()>v_attempt.deadline_at then
  update public.academy_certification_attempts set status='expired',submitted_at=now(),answers='{}'::jsonb where id=p_attempt_id;
  update public.academy_certification_entitlements set status=case when attempts_consumed>=attempts_included then 'exhausted' else status end where id=v_entitlement.id;
  insert into public.audit_events(actor_id,organization_id,action,resource_type,resource_id,metadata)
  values(v_user,v_entitlement.organization_id,'certification.exam.expired','academy_certification_attempt',
   p_attempt_id::text,jsonb_build_object('program_id',v_program.id));
  return jsonb_build_object('expired',true,'passed',false,
   'message','The examination time limit expired. The attempt has been consumed under the programme attempt policy.');
 end if;
 if coalesce(array_length(v_attempt.question_ids,1),0)<>100 then raise exception 'Certification examination question selection is invalid'; end if;
 if exists(select 1 from jsonb_each_text(p_answers) a
  where not(a.key=any(select unnest(v_attempt.question_ids)::text))
   or upper(trim(a.value)) not in('A','B','C','D'))
 then raise exception 'Submission contains an invalid question or answer option'; end if;
 for v_question in select id,answer_key from public.academy_certification_questions
  where id=any(v_attempt.question_ids) and program_id=v_attempt.program_id and review_status in('approved','published')
 loop
  v_total:=v_total+1;
  if upper(trim(coalesce(p_answers->>v_question.id::text,'')))=v_question.answer_key then v_correct:=v_correct+1; end if;
 end loop;
 if v_total<>100 then raise exception 'The assigned certification question set is no longer valid'; end if;
 v_score:=round((v_correct::numeric/100)*100,2); v_passed:=v_score>=v_program.pass_mark;
 update public.academy_certification_attempts set status='graded',submitted_at=now(),score=v_score,passed=v_passed,answers=p_answers where id=p_attempt_id;
 if v_passed then
  v_credential_number:='VQ-'||v_program.credential_code||'-'||to_char(now(),'YYYY')||'-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,12));
  v_verification_token:=gen_random_uuid(); v_expires_at:=now()+make_interval(days=>v_program.validity_days);
  insert into public.academy_certification_certificates(attempt_id,entitlement_id,program_id,user_id,
   credential_number,verification_token,issued_at,expires_at)
  values(p_attempt_id,v_entitlement.id,v_program.id,v_user,v_credential_number,v_verification_token,now(),v_expires_at)
  returning id into v_certificate_id;
 end if;
 update public.academy_certification_entitlements set status=case
  when v_passed or attempts_consumed>=attempts_included then 'exhausted' else 'active' end where id=v_entitlement.id;
 insert into public.audit_events(actor_id,organization_id,action,resource_type,resource_id,metadata)
 values(v_user,v_entitlement.organization_id,'certification.exam.submitted','academy_certification_attempt',
  p_attempt_id::text,jsonb_build_object('program_id',v_program.id,'score',v_score,'passed',v_passed,
   'question_count',v_total,'certificate_id',v_certificate_id));
 return jsonb_build_object('score',v_score,'correct',v_correct,'total',v_total,'passed',v_passed,
  'pass_mark',v_program.pass_mark,'certificate_id',v_certificate_id,'credential_number',v_credential_number,
  'verification_token',v_verification_token,'expires_at',v_expires_at,
  'attempts_consumed',v_entitlement.attempts_consumed,'attempts_included',v_entitlement.attempts_included,
  'message',case when v_passed then 'Congratulations. You have earned this Vorqara professional certification.'
   when v_entitlement.attempts_consumed<v_entitlement.attempts_included then 'You did not reach the pass mark. One included attempt remains.'
   else 'You did not reach the pass mark. A new paid examination entitlement is required.' end);
end $function$;

create or replace function private.academy_certification_certificate_verify(p_token uuid)
returns jsonb language plpgsql security definer set search_path=''
as $function$
declare
 v_certificate public.academy_certification_certificates%rowtype;
 v_program public.academy_certification_programs%rowtype; v_product public.products%rowtype;
begin
 select * into v_certificate from public.academy_certification_certificates where verification_token=p_token;
 if not found then return jsonb_build_object('valid',false,'status','not_found'); end if;
 select * into v_program from public.academy_certification_programs where id=v_certificate.program_id;
 select * into v_product from public.products where id=v_program.product_id;
 if v_certificate.revoked_at is not null then
  return jsonb_build_object('valid',false,'status','revoked','credential_number',v_certificate.credential_number,
   'programme',v_program.title,'product',v_product.name,'level',v_program.level,
   'issued_at',v_certificate.issued_at,'expires_at',v_certificate.expires_at);
 end if;
 if v_certificate.expires_at<=now() then
  return jsonb_build_object('valid',false,'status','expired','credential_number',v_certificate.credential_number,
   'programme',v_program.title,'product',v_product.name,'level',v_program.level,
   'issued_at',v_certificate.issued_at,'expires_at',v_certificate.expires_at);
 end if;
 return jsonb_build_object('valid',true,'status','active','credential_number',v_certificate.credential_number,
  'programme',v_program.title,'product',v_product.name,'level',v_program.level,
  'issued_at',v_certificate.issued_at,'expires_at',v_certificate.expires_at);
end $function$;

create or replace function public.academy_certification_certificate_verify(p_token uuid)
returns jsonb language sql security invoker set search_path=''
as $function$ select private.academy_certification_certificate_verify(p_token); $function$;

revoke all on function public.academy_certification_start(uuid) from public,anon;
revoke all on function public.academy_certification_submit(uuid,jsonb) from public,anon;
grant execute on function public.academy_certification_start(uuid) to authenticated;
grant execute on function public.academy_certification_submit(uuid,jsonb) to authenticated;
revoke all on function private.academy_certification_certificate_verify(uuid) from public;
grant usage on schema private to anon,authenticated;
grant execute on function private.academy_certification_certificate_verify(uuid) to anon,authenticated;
revoke all on function public.academy_certification_certificate_verify(uuid) from public;
grant execute on function public.academy_certification_certificate_verify(uuid) to anon,authenticated;
