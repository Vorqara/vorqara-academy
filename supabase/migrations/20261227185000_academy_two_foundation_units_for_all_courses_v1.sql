-- Put two shared, role-aware foundation units at the beginning of all 18 published product courses.
-- Existing product-specific modules are shifted down, not overwritten.
with eligible as (
 select c.id
 from public.courses c
 where c.status='published'
   and not exists (select 1 from public.course_modules m where m.course_id=c.id and m.title='Cybersecurity Fundamentals, Risk & Controls')
)
update public.course_modules m
set sort_order=m.sort_order+2
where m.course_id in (select id from eligible);

with inserted as (
 insert into public.course_modules(course_id,title,description,sort_order)
 select c.id,'Cybersecurity Fundamentals, Risk & Controls',
        'Foundation unit 1: core cybersecurity principles, threats, risk, controls and evidence, tailored to this product and learner role.',1
 from public.courses c
 where c.status='published'
   and not exists(select 1 from public.course_modules m where m.course_id=c.id and m.title='Cybersecurity Fundamentals, Risk & Controls')
 returning id,course_id
)
insert into public.lessons(module_id,title,content_md,sort_order,estimated_minutes,is_preview)
select i.id,v.title,
       format('# %s

## Learning outcomes
By the end of this lesson, you should be able to explain confidentiality, integrity and availability; distinguish an asset, threat, vulnerability, likelihood, impact and risk; and connect a security control to evidence that it works.

## Core concepts
Cybersecurity protects information, systems and business services against accidental and malicious harm. A vulnerability is a weakness; a threat may exploit it; risk expresses the likelihood and impact of that event. Preventive, detective and corrective controls work together. Least privilege, secure configuration, identity assurance, segmentation, monitoring, backup and tested response are complementary controls, not substitutes for one another.

## Applying this to %s
%s operates in the %s domain. Consider what the organisation must protect, which actors and failure modes could affect it, what control is appropriate, and what evidence demonstrates that the control is effective. Do not assume a feature exists merely because it is common in the industry: distinguish currently released product capability from a planned capability.

## Role-based application
%s

## Knowledge check
1. Identify one critical asset and one plausible threat.
2. Explain the difference between a vulnerability and a risk.
3. Name one preventive and one detective control.
4. State what evidence would demonstrate that the control is operating as intended.

## Practical reflection
Write a short risk statement for a realistic organisation using %s. Include the asset, threat, weakness, business impact, proposed control and measurable evidence.',
       v.title,p.name,p.name,case p.slug when 'flock' then 'endpoint security' when 'entry' then 'identity and access management' when 'keybox' then 'privileged access management' when 'forge' then 'application and code security' when 'beacon' then 'security detection and operations' when 'spark' then 'AI and security intelligence' else 'cybersecurity' end,
       case c.track
        when 'sales' then 'Translate technical risk into business impact. Ask about the affected service, regulatory or contractual obligations, current controls, ownership, urgency and measurable success. Avoid fear-based selling or unsupported promises.'
        when 'sales_technical' then 'Translate requirements into a solution design. Identify assets, trust boundaries, identity dependencies, network paths, data flows, integrations, availability needs and operational owners. Validate every proposed capability against the approved release scope.'
        else 'Translate the risk into an implementation and operations plan. Identify prerequisites, permissions, configuration baselines, monitoring evidence, change control, rollback, incident ownership and the audit trail.'
       end,p.name),
       v.lesson_order,18,false
from inserted i
join public.courses c on c.id=i.course_id
join public.products p on p.id=c.product_id
cross join (values
 ('Cybersecurity Fundamentals and the Enterprise Risk Model',1),
 ('Threats, Vulnerabilities, Controls and Assurance',2)
) v(title,lesson_order);

with inserted as (
 insert into public.course_modules(course_id,title,description,sort_order)
 select c.id,'Networking, Operating Systems & Enterprise Infrastructure',
        'Foundation unit 2: networking, systems, infrastructure, trust boundaries and deployment context, tailored to this product and learner role.',2
 from public.courses c
 where c.status='published'
   and exists(select 1 from public.course_modules m where m.course_id=c.id and m.title='Cybersecurity Fundamentals, Risk & Controls')
   and not exists(select 1 from public.course_modules m where m.course_id=c.id and m.title='Networking, Operating Systems & Enterprise Infrastructure')
 returning id,course_id
)
insert into public.lessons(module_id,title,content_md,sort_order,estimated_minutes,is_preview)
select i.id,v.title,
       format('# %s

## Learning outcomes
Explain the network and infrastructure concepts that underpin secure enterprise services; identify the dependencies a solution needs; and recognise how deployment choices affect security, resilience, operations and cost.

## Networking essentials
Understand the purpose of the OSI and TCP/IP models, IP addressing and subnetting, DNS, DHCP, routing, switching, firewalls, VPNs and network segmentation. Know how endpoints, identity providers, applications, management planes and telemetry pipelines communicate. Troubleshooting begins with a documented flow: source, destination, protocol, port, name resolution, route, policy and observed evidence.

## Systems and infrastructure
Understand Windows and Linux administration concepts, server and virtualisation fundamentals, directory services, databases, storage, backups, cloud infrastructure and secure connectivity. Apply secure baselines, patching, time synchronisation, certificate management, logging and recovery planning.

## Applying this to %s
For %s in the %s domain, map the users, devices, workloads, control plane, data stores, integrations and network boundaries. Compare SaaS, dedicated cloud, customer-managed private cloud, on-premises and hybrid models only where the product release and architecture support them. Assess data residency, connectivity, identity, availability, backup, monitoring, upgrades and customer operating responsibility.

## Role-based application
%s

## Knowledge check
1. Trace a user or system request across the relevant network and identity dependencies.
2. Identify two infrastructure prerequisites and one likely failure point.
3. Explain one security trade-off between deployment models.
4. List the evidence needed to validate connectivity and service health.

## Practical reflection
Create a high-level deployment diagram for a fictional customer. Mark trust boundaries, identities, network paths, integrations, data flows, logging and operational ownership. Label any assumption that needs product-team validation.',
       v.title,p.name,p.name,case p.slug when 'flock' then 'endpoint security' when 'entry' then 'identity and access management' when 'keybox' then 'privileged access management' when 'forge' then 'application and code security' when 'beacon' then 'security detection and operations' when 'spark' then 'AI and security intelligence' else 'cybersecurity' end,
       case c.track
        when 'sales' then 'Use infrastructure literacy to ask better discovery questions. Establish the customer environment, remote workforce, sites, identity sources, critical services, data-residency requirements and preferred operating model without prescribing unsupported architecture.'
        when 'sales_technical' then 'Build a defensible high-level design. Capture topology, identity and directory dependencies, ports/protocols to validate, data flows, integration points, deployment constraints, resilience requirements and a proof-of-concept acceptance plan.'
        else 'Prepare an implementation checklist covering network reachability, DNS, certificates, time, identity, service accounts, host hardening, logging, backup, monitoring, change windows and rollback. Validate all prerequisites in a non-production environment first.'
       end),
       v.lesson_order,22,false
from inserted i
join public.courses c on c.id=i.course_id
join public.products p on p.id=c.product_id
cross join (values
 ('Networking, Protocols and Secure Connectivity',1),
 ('Operating Systems, Enterprise Infrastructure and Deployment Models',2)
) v(title,lesson_order);

update public.courses c
set estimated_minutes=greatest(c.estimated_minutes,coalesce((
  select sum(l.estimated_minutes)
  from public.course_modules m join public.lessons l on l.module_id=m.id
  where m.course_id=c.id
),0))
where c.status='published'
  and exists(select 1 from public.course_modules m where m.course_id=c.id and m.title='Cybersecurity Fundamentals, Risk & Controls');