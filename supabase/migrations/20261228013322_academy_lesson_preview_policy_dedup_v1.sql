drop policy if exists "read preview lessons" on public.lessons;

create policy "read preview lessons"
  on public.lessons
  for select
  to anon
  using (
    is_preview = true
    and exists (
      select 1
      from public.course_modules m
      join public.courses c on c.id = m.course_id
      where m.id = lessons.module_id
        and c.status = 'published'
    )
  );
