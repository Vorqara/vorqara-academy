-- Trigger-only badge award functions are not public RPC endpoints.
revoke all on function public.academy_award_course_completion_badge() from public, anon, authenticated;
revoke all on function public.academy_award_practical_skill_badge() from public, anon, authenticated;