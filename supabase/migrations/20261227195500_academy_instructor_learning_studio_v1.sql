-- Instructor Learning Studio: private recording and learning-resource workflow.
create table if not exists public.academy_instructor_resources (
  id uuid primary key default gen_random_uuid(),
  instructor_id uuid not null references public.academy_instructors(id) on delete restrict,
  uploader_id uuid not null references auth.users(id) on delete restrict,
  title text not null check (char_length(title) between 4 and 180),
  description text not null default '' check (char_length(description) <= 3000),
  resource_type text not null check (resource_type in ('recorded_lesson','supporting_material','presentation','transcript','caption')),
  product_key text,
  course_slug text,
  storage_path text not null unique,
  file_name text not null check (char_length(file_name) between 1 and 240),
  mime_type text not null,
  file_size_bytes bigint not null check (file_size_bytes between 1 and 262144000),
  status text not null default 'draft' check (status in ('draft','submitted','approved','rejected','archived')),
  admin_feedback text,
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint academy_instructor_resource_product_key_check
    check (product_key is null or product_key in ('flock','entry','keybox','forge','beacon','spark'))
);
create index if not exists academy_instructor_resources_owner_idx on public.academy_instructor_resources(uploader_id, created_at desc);
create index if not exists academy_instructor_resources_status_idx on public.academy_instructor_resources(status, created_at desc);
alter table public.academy_instructor_resources enable row level security;
revoke all on public.academy_instructor_resources from anon, authenticated;
grant usage on schema private to authenticated;
create or replace function private.academy_is_approved_instructor()
returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.academy_instructors i where i.user_id=(select auth.uid()) and i.approval_status='approved' and i.published=true); $$;
revoke all on function private.academy_is_approved_instructor() from public, anon;
grant execute on function private.academy_is_approved_instructor() to authenticated;
create or replace function private.academy_is_admin()
returns boolean language sql stable security definer set search_path=''
as $ select exists(select 1 from private.academy_staff s where s.user_id=(select auth.uid()) and s.role='admin'); $;
revoke all on function private.academy_is_admin() from public,anon;
grant execute on function private.academy_is_admin() to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('academy-instructor-content','academy-instructor-content',false,262144000,
 array['video/mp4','video/webm','application/pdf','application/vnd.openxmlformats-officedocument.presentationml.presentation','application/vnd.openxmlformats-officedocument.wordprocessingml.document','text/vtt','text/plain'])
on conflict (id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;
drop policy if exists "Approved instructors upload Academy content" on storage.objects;
create policy "Approved instructors upload Academy content" on storage.objects for insert to authenticated
with check (bucket_id='academy-instructor-content' and (storage.foldername(name))[1]=(select auth.uid())::text and (select private.academy_is_approved_instructor()));
drop policy if exists "Instructors and admins read Academy content" on storage.objects;
create policy "Instructors and admins read Academy content" on storage.objects for select to authenticated
using (bucket_id='academy-instructor-content' and (((storage.foldername(name))[1]=(select auth.uid())::text and (select private.academy_is_approved_instructor())) or (select private.academy_is_admin())));
create or replace function public.academy_instructor_create_resource(
 p_title text,p_description text,p_resource_type text,p_product_key text,p_course_slug text,
 p_storage_path text,p_file_name text,p_mime_type text,p_file_size_bytes bigint
) returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_instructor_id uuid; v_id uuid;
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 select i.id into v_instructor_id from public.academy_instructors i where i.user_id=auth.uid() and i.approval_status='approved' and i.published=true;
 if v_instructor_id is null then raise exception 'Approved instructor access required'; end if;
 if p_title is null or char_length(trim(p_title)) not between 4 and 180 then raise exception 'Title must be 4 to 180 characters'; end if;
 if p_resource_type not in ('recorded_lesson','supporting_material','presentation','transcript','caption') then raise exception 'Invalid resource type'; end if;
 if p_product_key is not null and p_product_key not in ('flock','entry','keybox','forge','beacon','spark') then raise exception 'Invalid product'; end if;
 if p_storage_path is null or split_part(p_storage_path,'/',1)<>auth.uid()::text or p_storage_path !~ ('^'||auth.uid()::text||'/[0-9a-f-]{36}/[A-Za-z0-9._-]+$') then raise exception 'Invalid storage path'; end if;
 if p_file_size_bytes not between 1 and 262144000 then raise exception 'File exceeds 250 MB limit'; end if;
 if p_mime_type not in ('video/mp4','video/webm','application/pdf','application/vnd.openxmlformats-officedocument.presentationml.presentation','application/vnd.openxmlformats-officedocument.wordprocessingml.document','text/vtt','text/plain') then raise exception 'Unsupported file type'; end if;
 if not exists(select 1 from storage.objects o where o.bucket_id='academy-instructor-content' and o.name=p_storage_path ) then raise exception 'Upload not found or not owned by instructor'; end if;
 insert into public.academy_instructor_resources(instructor_id,uploader_id,title,description,resource_type,product_key,course_slug,storage_path,file_name,mime_type,file_size_bytes)
 values(v_instructor_id,auth.uid(),trim(p_title),coalesce(p_description,''),p_resource_type,p_product_key,nullif(trim(coalesce(p_course_slug,'')),''),p_storage_path,p_file_name,p_mime_type,p_file_size_bytes)
 returning id into v_id;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values(auth.uid(),'academy.instructor_resource.created','instructor_resource',v_id::text,jsonb_build_object('resource_type',p_resource_type,'mime_type',p_mime_type,'file_size_bytes',p_file_size_bytes));
 return jsonb_build_object('id',v_id,'status','draft');
end $$;
create or replace function public.academy_instructor_list_resources()
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 return coalesce((select jsonb_agg(to_jsonb(r) order by r.created_at desc) from public.academy_instructor_resources r where r.uploader_id=auth.uid()),'[]'::jsonb);
end $$;
create or replace function public.academy_admin_list_instructor_resources()
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
 if not exists(select 1 from private.academy_staff s where s.user_id=auth.uid() and s.role='admin') then raise exception 'Administrator access required'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',r.id,'instructor_id',r.instructor_id,'uploader_id',r.uploader_id,'instructor_name',i.display_name,'title',r.title,'description',r.description,'resource_type',r.resource_type,'product_key',r.product_key,'course_slug',r.course_slug,'lesson_id',r.lesson_id,'storage_path',r.storage_path,'file_name',r.file_name,'mime_type',r.mime_type,'file_size_bytes',r.file_size_bytes,'status',r.status,'admin_feedback',r.admin_feedback,'created_at',r.created_at,'reviewed_at',r.reviewed_at) order by r.created_at desc) from public.academy_instructor_resources r join public.academy_instructors i on i.id=r.instructor_id),'[]'::jsonb);
end $$;
create or replace function public.academy_admin_review_instructor_resource(p_resource_id uuid,p_status text,p_feedback text default null)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_row public.academy_instructor_resources;
begin
 if not exists(select 1 from private.academy_staff s where s.user_id=auth.uid() and s.role='admin') then raise exception 'Administrator access required'; end if;
 if p_status not in ('approved','rejected','draft') then raise exception 'Invalid review status'; end if;
 update public.academy_instructor_resources set status=p_status,admin_feedback=nullif(trim(coalesce(p_feedback,'')),''),reviewed_by=auth.uid(),reviewed_at=now(),updated_at=now() where id=p_resource_id returning * into v_row;
 if v_row.id is null then raise exception 'Resource not found'; end if;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata) values(auth.uid(),'academy.instructor_resource.reviewed','instructor_resource',v_row.id::text,jsonb_build_object('status',p_status,'instructor_id',v_row.instructor_id));
 return jsonb_build_object('id',v_row.id,'status',v_row.status,'admin_feedback',v_row.admin_feedback);
end $$;
revoke all on function public.academy_instructor_create_resource(text,text,text,text,text,text,text,text,bigint) from public,anon;
revoke all on function public.academy_instructor_list_resources() from public,anon;
revoke all on function public.academy_admin_list_instructor_resources() from public,anon;
revoke all on function public.academy_admin_review_instructor_resource(uuid,text,text) from public,anon;
grant execute on function public.academy_instructor_create_resource(text,text,text,text,text,text,text,text,bigint) to authenticated;
grant execute on function public.academy_instructor_list_resources() to authenticated;
grant execute on function public.academy_admin_list_instructor_resources() to authenticated;
grant execute on function public.academy_admin_review_instructor_resource(uuid,text,text) to authenticated;

create or replace function public.academy_instructor_submit_resource(p_resource_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_row public.academy_instructor_resources;
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 update public.academy_instructor_resources set status='submitted',updated_at=now()
 where id=p_resource_id and uploader_id=auth.uid() and status in ('draft','rejected')
 returning * into v_row;
 if v_row.id is null then raise exception 'Resource not found or cannot be submitted in its current state'; end if;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata)
 values(auth.uid(),'academy.instructor_resource.submitted','instructor_resource',v_row.id::text,jsonb_build_object('status','submitted'));
 return jsonb_build_object('id',v_row.id,'status',v_row.status);
end $$;
revoke all on function public.academy_instructor_submit_resource(uuid) from public,anon;
grant execute on function public.academy_instructor_submit_resource(uuid) to authenticated;

alter table public.academy_instructor_resources add column if not exists lesson_id uuid references public.lessons(id) on delete set null;
create index if not exists academy_instructor_resources_lesson_idx on public.academy_instructor_resources(lesson_id) where lesson_id is not null;
create or replace function private.academy_can_read_lesson_resource(p_path text)
returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.academy_instructor_resources r join public.lessons l on l.id=r.lesson_id join public.course_modules m on m.id=l.module_id join public.enrollments e on e.course_id=m.course_id where r.storage_path=p_path and r.status='approved' and e.learner_id=(select auth.uid())); $$;
revoke all on function private.academy_can_read_lesson_resource(text) from public,anon;
grant execute on function private.academy_can_read_lesson_resource(text) to authenticated;
drop policy if exists "Instructors and admins read Academy content" on storage.objects;
drop policy if exists "Instructors admins and enrolled learners read Academy content" on storage.objects;
create policy "Instructors admins and enrolled learners read Academy content" on storage.objects for select to authenticated
using (bucket_id='academy-instructor-content' and (((storage.foldername(name))[1]=(select auth.uid())::text and (select private.academy_is_approved_instructor())) or (select private.academy_is_admin()) or (select private.academy_can_read_lesson_resource(name))));
create or replace function public.academy_admin_list_lessons_for_resource_assignment()
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
 if not (select private.academy_is_admin()) then raise exception 'Administrator access required'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('lesson_id',l.id,'lesson_title',l.title,'module_title',m.title,'course_id',c.id,'course_title',c.title,'course_slug',c.slug,'product_slug',p.slug) order by c.title,m.sort_order,l.sort_order) from public.lessons l join public.course_modules m on m.id=l.module_id join public.courses c on c.id=m.course_id left join public.products p on p.id=c.product_id),'[]'::jsonb);
end $$;
create or replace function public.academy_admin_assign_resource_to_lesson(p_resource_id uuid,p_lesson_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_r public.academy_instructor_resources; v_course_slug text; v_product_slug text; v_lesson_title text;
begin
 if not (select private.academy_is_admin()) then raise exception 'Administrator access required'; end if;
 select c.slug,p.slug,l.title into v_course_slug,v_product_slug,v_lesson_title from public.lessons l join public.course_modules m on m.id=l.module_id join public.courses c on c.id=m.course_id left join public.products p on p.id=c.product_id where l.id=p_lesson_id;
 if v_lesson_title is null then raise exception 'Lesson not found'; end if;
 select * into v_r from public.academy_instructor_resources where id=p_resource_id and status='approved' for update;
 if v_r.id is null then raise exception 'Only approved resources can be assigned'; end if;
 if v_r.course_slug is not null and v_r.course_slug<>v_course_slug then raise exception 'Resource course pathway does not match this lesson'; end if;
 if v_r.product_key is not null and v_product_slug is not null and v_r.product_key<>v_product_slug then raise exception 'Resource product does not match this lesson'; end if;
 update public.academy_instructor_resources set lesson_id=p_lesson_id,course_slug=v_course_slug,updated_at=now() where id=p_resource_id;
 insert into public.audit_events(actor_id,action,resource_type,resource_id,metadata) values(auth.uid(),'academy.instructor_resource.assigned','instructor_resource',p_resource_id::text,jsonb_build_object('lesson_id',p_lesson_id,'course_slug',v_course_slug));
 return jsonb_build_object('resource_id',p_resource_id,'lesson_id',p_lesson_id,'lesson_title',v_lesson_title,'course_slug',v_course_slug);
end $$;
create or replace function public.academy_learner_lesson_resources(p_lesson_ids uuid[])
returns jsonb language plpgsql stable security definer set search_path=''
as $$
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',r.id,'lesson_id',r.lesson_id,'title',r.title,'description',r.description,'resource_type',r.resource_type,'storage_path',r.storage_path,'file_name',r.file_name,'mime_type',r.mime_type) order by r.created_at) from public.academy_instructor_resources r join public.lessons l on l.id=r.lesson_id join public.course_modules m on m.id=l.module_id join public.enrollments e on e.course_id=m.course_id and e.learner_id=auth.uid() where r.status='approved' and r.lesson_id=any(coalesce(p_lesson_ids,'{}'::uuid[]))),'[]'::jsonb);
end $$;
revoke all on function public.academy_admin_list_lessons_for_resource_assignment() from public,anon;
revoke all on function public.academy_admin_assign_resource_to_lesson(uuid,uuid) from public,anon;
revoke all on function public.academy_learner_lesson_resources(uuid[]) from public,anon;
grant execute on function public.academy_admin_list_lessons_for_resource_assignment() to authenticated;
grant execute on function public.academy_admin_assign_resource_to_lesson(uuid,uuid) to authenticated;
grant execute on function public.academy_learner_lesson_resources(uuid[]) to authenticated;
