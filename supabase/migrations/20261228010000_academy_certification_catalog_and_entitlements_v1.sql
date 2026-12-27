create or replace function public.academy_certification_catalog()
returns jsonb language sql stable security definer set search_path=''
as $function$
 select coalesce(jsonb_agg(jsonb_build_object(
  'id',p.id,'product',pr.name,'product_slug',pr.slug,'level',p.level,'title',p.title,
  'credential_code',p.credential_code,'duration_minutes',p.duration_minutes,
  'question_count',p.question_count,'pass_mark',p.pass_mark,
  'attempts_per_purchase',p.attempts_per_purchase,'validity_days',p.validity_days,
  'currency',p.currency,'price_minor',p.price_minor
 ) order by pr.sort_order,case p.level when 'associate' then 1 when 'professional' then 2 else 3 end),'[]'::jsonb)
 from public.academy_certification_programs p join public.products pr on pr.id=p.product_id
 where p.is_published=true
$function$;

create or replace function public.academy_certification_my_entitlements()
returns jsonb language plpgsql stable security definer set search_path=''
as $function$
declare v_user uuid:=auth.uid();
begin
 if v_user is null then raise exception 'Sign in required'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object(
  'id',e.id,'program_id',e.program_id,'credential_code',p.credential_code,'title',p.title,
  'level',p.level,'attempts_included',e.attempts_included,'attempts_consumed',e.attempts_consumed,
  'attempts_remaining',greatest(e.attempts_included-e.attempts_consumed,0),
  'status',e.status,'expires_at',e.expires_at
 ) order by e.created_at desc)
 from public.academy_certification_entitlements e
 join public.academy_certification_programs p on p.id=e.program_id
 where e.user_id=v_user),'[]'::jsonb);
end
$function$;

revoke all on function public.academy_certification_catalog() from public;
grant execute on function public.academy_certification_catalog() to anon,authenticated;
revoke all on function public.academy_certification_my_entitlements() from public,anon;
grant execute on function public.academy_certification_my_entitlements() to authenticated;
