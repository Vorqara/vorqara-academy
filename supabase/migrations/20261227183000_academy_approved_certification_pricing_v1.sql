-- Approved USD list pricing for the 18 professional certification programmes.
-- price_minor stores cents because the authoritative list currency is USD.
-- NGN is a live checkout quote derived from a fresh FX rate; no fixed NGN price is stored.
update public.academy_certification_programs
set currency='USD',
    price_minor=case level
      when 'associate' then 9900
      when 'professional' then 17900
      when 'expert' then 27900
      else price_minor
    end,
    updated_at=now()
where level in ('associate','professional','expert');

-- Keep certification programmes unpublished until each exam has a reviewed,
-- approved bank of at least 200 questions and its secure exam workflow passes QA.
update public.academy_certification_programs cp
set is_published=false, updated_at=now()
where not exists (
  select 1 from public.academy_certification_questions q
  where q.program_id=cp.id and q.review_status='approved'
  group by q.program_id having count(*) >= 200
);
