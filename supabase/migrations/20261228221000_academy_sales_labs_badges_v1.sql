with badge_data(lab_slug,badge_slug,title,description) as (
values
('beacon-sales-discovery','beacon-sales-discovery-practical','Beacon Sales Discovery Practitioner','Recognises a learner who successfully completes the synthetic Beacon customer-discovery exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('beacon-presales-design','beacon-solution-design-practical','Beacon Solution Design Practitioner','Recognises a learner who successfully completes the synthetic Beacon pilot architecture exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('entry-sales-discovery','entry-sales-discovery-practical','Entry Identity Discovery Practitioner','Recognises a learner who successfully completes the synthetic Entry identity-lifecycle discovery exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('entry-presales-design','entry-solution-design-practical','Entry Solution Design Practitioner','Recognises a learner who successfully completes the synthetic Entry workforce identity design exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('flock-sales-discovery','flock-sales-discovery-practical','Flock Endpoint Discovery Practitioner','Recognises a learner who successfully completes the synthetic Flock endpoint-security discovery exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('flock-presales-design','flock-solution-design-practical','Flock Deployment Design Practitioner','Recognises a learner who successfully completes the synthetic Flock governed deployment design exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('forge-sales-discovery','forge-sales-discovery-practical','Forge Secure SDLC Discovery Practitioner','Recognises a learner who successfully completes the synthetic Forge secure-SDLC discovery exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('forge-presales-design','forge-solution-design-practical','Forge CI/CD Design Practitioner','Recognises a learner who successfully completes the synthetic Forge CI/CD integration design exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('keybox-sales-discovery','keybox-sales-discovery-practical','Keybox Privileged Access Discovery Practitioner','Recognises a learner who successfully completes the synthetic Keybox privileged-access discovery exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('keybox-presales-design','keybox-solution-design-practical','Keybox Access Workflow Design Practitioner','Recognises a learner who successfully completes the synthetic Keybox privileged-access workflow design exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('spark-sales-discovery','spark-sales-discovery-practical','Spark Responsible AI Discovery Practitioner','Recognises a learner who successfully completes the synthetic Spark responsible-AI discovery exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.'),
('spark-presales-design','spark-solution-design-practical','Spark AI Governance Design Practitioner','Recognises a learner who successfully completes the synthetic Spark governed AI-copilot architecture exercise and receives a passing instructor review. This is a learning achievement, not a professional certification.')
)
insert into public.academy_badge_definitions(slug,title,description,badge_type,lab_id,published)
select d.badge_slug,d.title,d.description,'practical_skill',l.id,true
from badge_data d
join public.academy_practical_labs l on l.slug=d.lab_slug
on conflict(slug) do update set
 title=excluded.title,
 description=excluded.description,
 badge_type=excluded.badge_type,
 lab_id=excluded.lab_id,
 published=true;
