-- Track-aligned practical simulations: sales and sales-technical curricula for all six products.
-- These are safe, synthetic, instructor-reviewed learning exercises; they do not execute against customer systems.
with lab_data(slug,course_slug,product_slug,title,summary,lab_type,difficulty,instructions_md,estimated_minutes,environment_type) as (
values
('beacon-sales-discovery','beacon-sales-associate','beacon',
 'Discovery Lab: Turning Alert Noise into a Security Operations Story',
 'Practise qualifying a customer’s detection, telemetry and investigation challenges without overstating product capabilities.',
 'scenario','associate',
 $lab$## Scenario
A mid-sized financial services company has a small security operations team. It receives alerts from endpoint tools, firewalls and cloud services, but analysts spend too much time switching consoles and manually assembling incident context.

## Your task
1. Identify the business impact behind the customer’s alert-volume complaint.
2. Prepare at least six discovery questions covering telemetry sources, critical assets, alert triage, investigation handoffs, reporting and current integrations.
3. Separate confirmed requirements from assumptions.
4. Identify the stakeholders who should participate in a technical discovery session.
5. Explain how a central detection and investigation workflow could help, while clearly stating that source support and integrations must be validated against the current Beacon release baseline.
6. Define three measurable pilot success criteria.

## Deliverable
Submit a discovery brief with customer pains, evidence to collect, stakeholders, qualification gaps, proposed next meeting and measurable outcomes.

## Guardrails
Do not promise unsupported connectors, automated response or advanced SIEM/SOAR features. Do not use real customer logs or personal data.$lab$,25,'simulation'),
('beacon-presales-design','beacon-sales-technical-associate','beacon',
 'Solution Design Lab: Sizing a Beacon Detection Pilot',
 'Create a pre-sales architecture and validation plan for a synthetic security telemetry pilot.',
 'architecture','associate',
 $lab$## Scenario
The customer from the discovery exercise wants to evaluate Beacon using a small, representative set of telemetry sources. The security lead needs a defensible design before approving a pilot.

## Your task
1. Draw or describe the source-to-ingestion-to-analysis-to-investigation data flow.
2. List the source details that must be confirmed: format, volume, timestamps, transport, credentials, ownership and retention.
3. Define a pilot scope that avoids ingesting unnecessary sensitive data.
4. Propose role boundaries for analysts, administrators and auditors.
5. Describe how alert context, evidence and investigation ownership should be recorded.
6. Identify failure modes: disconnected source, parsing error, clock skew, duplicate events and ingestion backlog.
7. Define acceptance tests and a rollback/stop condition.

## Deliverable
Submit a one-page logical architecture, assumptions register, integration checklist, role matrix and pilot acceptance plan.

## Guardrails
Treat integrations as subject to compatibility validation. Do not claim unverified source support or enable automated response without explicit approval.$lab$,35,'simulation'),
('entry-sales-discovery','entry-sales-associate','entry',
 'Discovery Lab: Mapping the Identity Lifecycle',
 'Practise identifying workforce identity risks and qualifying identity lifecycle requirements.',
 'scenario','associate',
 $lab$## Scenario
A growing enterprise has several directories and business applications. Joiners wait too long for access, role changes are not consistently reflected, and departed employees sometimes retain accounts longer than expected.

## Your task
1. Map the joiner, mover and leaver lifecycle from authoritative identity source to target application.
2. Prepare discovery questions about directories, HR sources, authentication, MFA, SSO, provisioning, access reviews and delegated administration.
3. Identify high-risk application groups and privileged identities that require separate treatment.
4. Distinguish identity governance requirements from authentication requirements.
5. Identify migration constraints, business owners and approval points.
6. Define measurable outcomes for a first deployment phase.

## Deliverable
Submit a lifecycle map, discovery questionnaire, stakeholder list, risk summary and phased qualification plan.

## Guardrails
Do not promise adaptive authentication, passwordless or automated orchestration unless confirmed in the current Entry release baseline.$lab$,25,'simulation'),
('entry-presales-design','entry-sales-technical-associate','entry',
 'Solution Design Lab: Designing a Workforce Identity Rollout',
 'Design a standards-aware identity rollout with lifecycle, federation and access-governance controls.',
 'architecture','associate',
 $lab$## Scenario
The customer has selected two business applications for an initial identity rollout. One supports SAML federation and the other supports OpenID Connect. The customer also wants to reduce manual account provisioning.

## Your task
1. Identify the authoritative identity source and required identity attributes.
2. Describe the federation flow for each application and the trust material that must be exchanged.
3. Define how provisioning and deprovisioning requirements should be validated, including SCIM support where applicable.
4. Design MFA, recovery and break-glass considerations appropriate to the risk.
5. Map roles and delegated administration boundaries.
6. Define access review, audit and exception workflows.
7. Propose a staged rollout, test plan and rollback criteria.

## Deliverable
Submit a logical architecture, attribute mapping, application integration checklist, role matrix and phased test plan.

## Guardrails
Do not assume every target supports the same protocol or provisioning method. Validate protocol and feature support before making a commitment.$lab$,35,'simulation'),
('flock-sales-discovery','flock-sales-associate','flock',
 'Discovery Lab: Qualifying an Enterprise Endpoint Security Programme',
 'Practise endpoint-security discovery, deployment qualification and value articulation.',
 'scenario','associate',
 $lab$## Scenario
A distributed enterprise manages a mix of employee laptops and shared workstations. Endpoint inventory is incomplete, security teams have inconsistent visibility, and rollout planning is difficult across business units.

## Your task
1. Build an endpoint estate discovery checklist: operating systems, ownership, connectivity, criticality and existing controls.
2. Ask about enrolment, inventory accuracy, health reporting, policy management and security event workflows.
3. Identify deployment constraints such as bandwidth, remote users, change windows and endpoint ownership.
4. Separate initial Windows scope from Linux/macOS requirements that must be confirmed against release readiness.
5. Identify data-minimisation, privacy and employee communication requirements.
6. Define pilot groups, success metrics and rollout risks.

## Deliverable
Submit a discovery brief, endpoint segmentation plan, assumptions register and pilot proposal.

## Guardrails
Do not promise platform availability beyond the current release. Flock does not provide arbitrary remote command execution; describe sensitive actions only within approved policy and human-approval boundaries.$lab$,25,'simulation'),
('flock-presales-design','flock-sales-technical-associate','flock',
 'Solution Design Lab: Planning a Governed Flock Deployment',
 'Create an endpoint deployment design covering enrolment, policy, tenant boundaries and operational controls.',
 'architecture','associate',
 $lab$## Scenario
The customer wants a controlled endpoint pilot across two departments, with central security oversight and delegated local support.

## Your task
1. Describe the enrolment lifecycle and secure credential handling.
2. Define endpoint groups, ownership and policy inheritance assumptions.
3. Map administrator, security analyst and auditor roles using least privilege.
4. Describe the intended telemetry scope and data-minimisation controls.
5. Identify network, proxy, update, offline and change-window dependencies.
6. Define what happens when an endpoint is unhealthy, unenrolled or reassigned.
7. Specify audit evidence, acceptance tests and a rollback plan.

## Deliverable
Submit a logical deployment diagram, policy and role matrix, dependency checklist and pilot validation plan.

## Guardrails
Do not design arbitrary command execution. Do not claim Linux/macOS or isolation/restore capabilities are generally available unless confirmed for the target release.$lab$,35,'simulation'),
('forge-sales-discovery','forge-sales-associate','forge',
 'Discovery Lab: Finding the Business Case for Secure Software Delivery',
 'Practise qualifying secure SDLC risks, developer workflows and application security priorities.',
 'scenario','associate',
 $lab$## Scenario
A software company releases frequently. Security reviews happen late, dependency risks are difficult to prioritise, and developers receive findings from several disconnected tools.

## Your task
1. Map the customer’s software delivery lifecycle from repository to production.
2. Ask about source control, CI/CD, application types, languages, dependencies and infrastructure-as-code.
3. Identify current SAST, SCA, secrets detection, container and API security practices.
4. Understand developer ownership, remediation SLAs, exception handling and reporting needs.
5. Identify the most valuable first repositories or pipelines for a pilot.
6. Define metrics such as coverage, time to triage and remediation turnaround.

## Deliverable
Submit a secure-SDLC discovery map, stakeholder matrix, use-case prioritisation and pilot success criteria.

## Guardrails
Do not promise language, repository or scanner coverage without confirming the current Forge release and integration matrix.$lab$,25,'simulation'),
('forge-presales-design','forge-sales-technical-associate','forge',
 'Solution Design Lab: Integrating Forge into a CI/CD Workflow',
 'Design a safe application-security integration and findings workflow for a synthetic development pipeline.',
 'architecture','associate',
 $lab$## Scenario
A customer wants security feedback earlier in development without making every pipeline fail on an unreviewed finding.

## Your task
1. Map repository, build, scan, findings, developer triage and remediation stages.
2. Identify where SAST, SCA, secrets and infrastructure-as-code checks fit, subject to supported product scope.
3. Define service identities, token scope, secret storage and rotation requirements.
4. Propose severity thresholds and human-reviewed pipeline gates.
5. Describe how findings link to code owners, tickets and remediation evidence.
6. Include false-positive handling, exception expiry and audit.
7. Define test repositories and safe sample findings.

## Deliverable
Submit an integration diagram, permissions checklist, pipeline policy proposal and acceptance test matrix.

## Guardrails
Use synthetic repositories and secrets only. Do not introduce live credentials or block production pipelines based on unvalidated rules.$lab$,35,'simulation'),
('keybox-sales-discovery','keybox-sales-associate','keybox',
 'Discovery Lab: Understanding Privileged Access Risk',
 'Practise discovering privileged accounts, credential exposure and access approval requirements.',
 'scenario','associate',
 $lab$## Scenario
An enterprise has administrator credentials stored in team documents and shared vaults. Access approvals vary by department, and the security team cannot easily reconstruct who accessed sensitive systems.

## Your task
1. Identify privileged account types, owners, target systems and service accounts.
2. Ask how credentials are stored, rotated, retrieved and revoked today.
3. Map access request, approval, time-bounded access and emergency access processes.
4. Identify session accountability and recording requirements where supported.
5. Understand secrets used by workloads and automation.
6. Prioritise critical accounts and define a phased onboarding approach.

## Deliverable
Submit a privileged access discovery inventory template, risk ranking, stakeholder map and qualification summary.

## Guardrails
Do not collect actual passwords, keys or secrets. Do not promise session recording or automated rotation unless confirmed in the current Keybox release baseline.$lab$,25,'simulation'),
('keybox-presales-design','keybox-sales-technical-associate','keybox',
 'Solution Design Lab: Designing a Controlled Privileged Access Workflow',
 'Create a privileged access architecture with credential custody, approvals, least privilege and audit.',
 'architecture','associate',
 $lab$## Scenario
The customer wants to onboard a small set of administrator accounts and a workload secret into a controlled privileged-access process.

## Your task
1. Classify human privileged accounts, service accounts and workload secrets.
2. Define credential ownership, custody, retrieval and rotation requirements.
3. Design request, approval, expiry and emergency-access workflows.
4. Define role separation between vault administrators, approvers, users and auditors.
5. Describe how privileged sessions and evidence should be handled where supported.
6. Identify integrations with Entry identity workflows and target systems.
7. Specify recovery, break-glass, audit and acceptance tests.

## Deliverable
Submit a logical architecture, access workflow, role matrix, onboarding checklist and risk register.

## Guardrails
Use placeholder secrets only. Do not assume every protocol, target system or session recording mode is supported without validation.$lab$,35,'simulation'),
('spark-sales-discovery','spark-sales-associate','spark',
 'Discovery Lab: Qualifying Responsible AI for Security Teams',
 'Practise discovering security-team AI use cases while addressing data boundaries and human oversight.',
 'scenario','associate',
 $lab$## Scenario
A security leader is evaluating an AI assistant to help summarise threat intelligence, organise investigations and draft reports. The organisation is concerned about sensitive data exposure and inaccurate recommendations.

## Your task
1. Identify the intended users and the decisions the assistant may or may not influence.
2. Ask what data sources are in scope and whether sensitive data can be minimised or excluded.
3. Explore model/provider governance, audit, retention and access controls.
4. Define where human review and approval are mandatory.
5. Identify prompt-injection, hallucination and data-exfiltration concerns.
6. Prioritise low-risk pilot use cases and measurable outcomes.

## Deliverable
Submit a use-case qualification matrix, data-boundary questions, risk register and human-oversight plan.

## Guardrails
Do not position AI output as authoritative or autonomous decision-making. Confirm provider, model and data-processing terms before deployment.$lab$,25,'simulation'),
('spark-presales-design','spark-sales-technical-associate','spark',
 'Solution Design Lab: Architecting a Governed Security AI Copilot',
 'Design a controlled AI-assistance workflow with data boundaries, audit and human approval.',
 'architecture','associate',
 $lab$## Scenario
The customer wants a pilot that summarises synthetic threat-intelligence reports and drafts an investigation brief for analyst review.

## Your task
1. Map the user request, authorised context retrieval, model/provider, generated response and analyst approval flow.
2. Define identity and role checks before any data retrieval.
3. Specify data minimisation, tenant boundaries, retention and redaction controls.
4. Identify prompt-injection and untrusted-content handling requirements.
5. Define output provenance, confidence/limitations and evidence links.
6. Ensure no sensitive action executes without a separate authorised human approval.
7. Define evaluation cases, refusal cases, logging and rollback criteria.

## Deliverable
Submit a trust-boundary diagram, data-flow inventory, threat model, approval workflow and pilot evaluation plan.

## Guardrails
Use synthetic data only. Do not expose model credentials, send customer data to an unapproved provider or allow generated output to trigger autonomous changes.$lab$,35,'simulation')
)
insert into public.academy_practical_labs(
 course_id,product_id,slug,title,summary,lab_type,difficulty,instructions_md,
 estimated_minutes,environment_type,resource_limits,published
)
select c.id,p.id,d.slug,d.title,d.summary,d.lab_type,d.difficulty,d.instructions_md,
 d.estimated_minutes,d.environment_type,
 jsonb_build_object('execution','none','data','synthetic_only','external_network',false,'customer_system_access',false,'max_submission_characters',12000),
 true
from lab_data d
join public.courses c on c.slug=d.course_slug and c.status='published'
join public.products p on p.slug=d.product_slug
on conflict(slug) do update set
 course_id=excluded.course_id,
 product_id=excluded.product_id,
 title=excluded.title,
 summary=excluded.summary,
 lab_type=excluded.lab_type,
 difficulty=excluded.difficulty,
 instructions_md=excluded.instructions_md,
 estimated_minutes=excluded.estimated_minutes,
 environment_type=excluded.environment_type,
 resource_limits=excluded.resource_limits,
 published=true,
 updated_at=now();
