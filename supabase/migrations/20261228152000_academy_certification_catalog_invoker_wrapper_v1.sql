create or replace function private.academy_certification_catalog_impl()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $function$
  select coalesce(jsonb_agg(jsonb_build_object(
    'id',p.id,
    'product',pr.name,
    'product_slug',pr.slug,
    'level',p.level,
    'title',p.title,
    'credential_code',p.credential_code,
    'duration_minutes',p.duration_minutes,
    'question_count',p.question_count,
    'pass_mark',p.pass_mark,
    'attempts_per_purchase',p.attempts_per_purchase,
    'validity_days',p.validity_days,
    'currency',p.currency,
    'price_minor',p.price_minor
  ) order by pr.sort_order,
    case p.level when 'associate' then 1 when 'professional' then 2 else 3 end),'[]'::jsonb)
  from public.academy_certification_programs p
  join public.products pr on pr.id=p.product_id
  where p.is_published=true
$function$;

revoke all on function private.academy_certification_catalog_impl() from public;
grant execute on function private.academy_certification_catalog_impl() to anon, authenticated;

create or replace function public.academy_certification_catalog()
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $function$
  select private.academy_certification_catalog_impl()
$function$;

revoke all on function public.academy_certification_catalog() from public;
grant execute on function public.academy_certification_catalog() to anon, authenticated;
