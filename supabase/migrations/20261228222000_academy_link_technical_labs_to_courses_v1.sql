update public.academy_practical_labs l
set course_id=c.id,updated_at=now()
from public.courses c
where (l.slug,c.slug) in (
 ('beacon-alert-investigation-tabletop','beacon-technical-associate'),
 ('entry-identity-lifecycle-design','entry-technical-associate'),
 ('flock-endpoint-triage-simulation','flock-technical-associate'),
 ('forge-secure-code-review','forge-technical-associate'),
 ('keybox-privileged-access-workflow','keybox-technical-associate'),
 ('spark-ai-output-risk-review','spark-technical-associate')
)
and l.course_id is null
and c.status='published';
