# Vorqara Academy — Consolidated Product, Learning & Certification Specification

**Status:** Approved product direction; implementation baseline  
**Date:** 27 December 2026  
**Application:** `academy.vorqara.com`  
**Repository:** `Vorqara/vorqara-academy`  
**Database:** Dedicated Vorqara Academy Supabase project

## 1. Purpose and operating principle

Vorqara Academy is the learning, practical-skills, professional-certification, instructor-led education and partner-enablement ecosystem for Vorqara. It is not merely a course catalogue.

**Learning should be accessible. Practical competence should be demonstrated. Professional certification should be independently assessed and earned.**

Training access and professional certification are separate products and entitlements. Completing a course or earning a course badge never automatically awards a professional certification.

## 2. Six-product portfolio

All Academy content must map to the approved Vorqara portfolio only:

1. **Vorqara Flock** — endpoint security and endpoint protection/management.
2. **Vorqara Entry** — identity and access management.
3. **Vorqara Keybox** — privileged access management.
4. **Vorqara Forge** — application, software and code security.
5. **Vorqara Beacon** — threat detection, investigation and security operations.
6. **Vorqara Spark** — AI-powered security intelligence.

Do not add retired product names or invent product capabilities. Product-specific lessons, labs, demos and certification questions must be checked against the current product specifications, implemented features and supported deployment models before publication. Where a feature is not yet implemented, content must label it as conceptual/future scope and must not present it as a working feature.

## 3. Learning divisions and audiences

The Academy supports seven learning divisions:

- **Sales Academy:** positioning, discovery, qualification, business value, objections, commercial packaging, proposals and cross-sell.
- **Sales Technical Academy:** technical discovery, architecture explanation, deployment choices, integrations, demonstrations, solution design and technical objections.
- **Technical Academy:** installation, configuration, administration, operations, monitoring, troubleshooting, security controls and enterprise implementation.
- **Partner Academy:** channel enablement and partner delivery capability.
- **MSP Academy:** multi-customer service delivery, staff enablement, product training, reporting and operational readiness.
- **Corporate Academy:** enterprise employee learning and organisation-level progress/reporting.
- **Academy Administration:** content, instructors, assessments, examinations, credentials, events, entitlements and reporting.

Each of the six products has Sales, Sales Technical and Technical learning tracks. The existing 18 published courses are the current baseline, not the limit of the future catalogue.

## 4. Optional foundation learning and readiness recommendations

Introduce three shared foundation pathways:

### 4.1 Cybersecurity Foundations
- Cybersecurity principles: confidentiality, integrity and availability.
- Threats, vulnerabilities, risks and security controls.
- Malware, phishing, social engineering and common attack patterns.
- Authentication, authorisation and least privilege.
- Security monitoring, incident response and risk awareness.

### 4.2 Networking and Infrastructure Foundations
- TCP/IP and OSI concepts.
- IP addressing, subnetting, DNS and DHCP.
- Routing, switching, firewalls and network segmentation.
- VPNs, secure connectivity and basic network troubleshooting.
- Windows and Linux fundamentals, servers, virtualisation and cloud concepts.

### 4.3 Enterprise Technology and Business Foundations
- Enterprise IT environments and common architectures.
- Business risk, security requirements and control objectives.
- Enterprise procurement and stakeholder discovery.
- Product deployment models, licensing and service operations.
- Communicating technical value to business and technical stakeholders.

Foundation pathways are optional supporting learning, not prerequisites. Where useful, product courses may recommend two relevant foundation units as pre-course preparation or supplementary study. Learners may start any Sales, Sales Technical or Technical course immediately without completing a foundation pathway or passing a readiness assessment. Foundations must be contextual and role-appropriate, not a barrier to enrolment, lesson access, assessment or certification.

Use readiness assessments only to help learners understand their current knowledge and receive tailored recommendations. Experienced learners can skip foundation material entirely; beginners can use the recommended pathways before or alongside product training. Assessment outcomes must never block course progression or certification eligibility.

## 5. Curriculum design and course naming

Course titles should be engaging, outcome-led and professional, not generic labels. Course design should use this progression:

1. Foundation and readiness.
2. Product fundamentals and operating model.
3. Core product capabilities and workflows.
4. Guided demonstrations and practical labs.
5. Enterprise use cases, integrations and operational considerations.
6. Advanced application, architecture and troubleshooting appropriate to the track.
7. Course knowledge checks and completion requirements.

### 5.1 Proposed product course catalogue

These are proposed course titles and curriculum directions. The detailed lesson plans must be reconciled with approved product specifications before publication.

**Vorqara Flock**
- Secure the Modern Endpoint: Foundations of Flock
- From Endpoint Visibility to Consistent Protection
- Engineering Endpoint Policy and Configuration
- Operating and Investigating Endpoint Security Events
- Designing Endpoint Security for Distributed Enterprises
- Flock Deployment, Operations and Advanced Troubleshooting

**Vorqara Entry**
- Identity Is the New Perimeter: Entry Foundations
- Mastering the Identity and Access Lifecycle
- Authentication, Authorisation and Access Policy Design
- Connecting Enterprise Identity Environments
- Engineering Identity Governance and Secure Access
- Entry Architecture for Complex Enterprise Environments

**Vorqara Keybox**
- The Privilege Problem: Foundations of Keybox
- Securing Administrative and Privileged Access
- Privileged Credential and Access Lifecycle Management
- Designing Controlled Privileged Workflows
- Auditing and Investigating Privileged Activity
- Keybox Enterprise Architecture and Advanced Operations

**Vorqara Forge**
- Secure Software Starts Here: Forge Foundations
- Bringing Security into the Software Development Lifecycle
- Finding, Prioritising and Remediating Application Risk
- Engineering Secure Development Workflows
- Application Security Architecture and Integration
- Forge Operations, Triage and Advanced Remediation

**Vorqara Beacon**
- See the Signal: Foundations of Beacon
- From Security Events to Actionable Detection
- Building Detection and Investigation Workflows
- Threat Analysis, Triage and Incident Response
- Engineering Security Operations at Enterprise Scale
- Beacon Architecture, Tuning and Advanced Investigation

**Vorqara Spark**
- Intelligence for the Modern Security Team: Spark Foundations
- Applying AI to Security Intelligence Workflows
- Evaluating AI-Assisted Security Findings
- Responsible AI, Data Boundaries and Human Oversight
- Designing AI-Augmented Security Operations
- Spark Architecture, Evaluation and Advanced Use Cases

### 5.2 Cross-product learning

Add cross-product programmes where they complement the product curricula:
- Enterprise Security Architecture.
- Zero-Trust Architecture and Implementation.
- Security Operations and Incident Response.
- Secure Software Engineering.
- Identity-Centric Security.
- Hybrid and Cloud Security Foundations.
- AI Security, Governance and Risk.
- Managed Security Services Operations.
- Cybersecurity Solution Selling.
- Security Leadership and Risk Communication.

Cross-product courses must teach industry concepts and clearly distinguish them from product-specific capabilities.

## 6. Practical learning and labs

Technical courses must include practical learning, not only video and reading content. Provide four lab types:

1. **Guided labs:** step-by-step exercises for core product workflows.
2. **Scenario labs:** realistic customer or operational problems to investigate and resolve.
3. **Architecture labs:** design exercises based on stated business, scale, security, availability and deployment requirements.
4. **Advanced challenge labs:** less-guided tasks requiring independent problem-solving.

Product lab directions, subject to feature validation:

- **Flock:** endpoint enrolment, policy configuration, endpoint health/visibility and investigation workflows.
- **Entry:** identity lifecycle, authentication/access policies, role design and supported integrations.
- **Keybox:** privileged identity lifecycle, access approval workflows, credential controls and audit review.
- **Forge:** secure development workflows, code/application risk review, prioritisation and remediation.
- **Beacon:** event triage, detection logic, investigation workflow and incident handling.
- **Spark:** AI-assisted security analysis, intelligence interpretation, evaluation and human review.

Labs must run in isolated, least-privilege environments with temporary credentials, resource/time limits, reset/restart, progress tracking, assignment submission and automatic cleanup. Never expose production systems or unrestricted command execution to learners. Simulations must be labelled as simulations; do not claim a lab exercises a live product capability unless it does.

Introduce **Vorqara Practical Skills Badges** for assessed lab achievement. Keep them distinct from course-completion badges and professional certificates.

## 7. Training access and badges

### 7.1 Individuals
- Academy registration is free.
- Individual product training is free.
- Course knowledge checks are free and repeatable.
- Learners may revisit lessons and repeat learning activities without an examination-seat purchase.
- Successful course completion awards a course badge.
- Assessed practical work may award a separate practical-skills badge.
- Training completion does not confer professional certification.

### 7.2 Partners and MSPs
- Partner/MSP training is included for products to which the organisation has an active Vorqara product subscription.
- Academy access should be automatically entitled from the authoritative Vorqara One/product subscription record.
- If an organisation subscribes to multiple products, eligible employees receive training access for those products.
- Access must be scoped to the organisation, its authorised members and subscribed products.
- Subscription cancellation/expiry changes access according to a defined grace-period policy.
- Do not require a separate training purchase for subscribed products.
- Professional certification examination seats remain separately paid.

### 7.3 Enterprise
Corporate learning supports organisation-managed cohorts, learning assignments, progress, completion and reporting. Commercial enterprise programmes/workshops may be priced separately; free product training entitlements remain distinct.

## 8. Professional certification framework

Professional certification is a separate paid assessment service. There are 18 technical certifications: six products multiplied by three levels.

| Product | Associate | Professional | Expert |
|---|---|---|---|
| Flock | VFCA | VFCP | VFCE |
| Entry | VEICA | VEICP | VEICE |
| Keybox | VKPCA | VKPCP | VKPCE |
| Forge | VFACA | VFACP | VFACE |
| Beacon | VBSA | VBSP | VBSE |
| Spark | VSASCA | VSASCP | VSASCE |

### 8.1 Examination standard
- 100 questions per examination attempt.
- 80 minutes.
- 80% passing score.
- Technical knowledge, architecture/design and real-world scenario-based questions.
- Recommended initial blueprint: 30% technical knowledge/implementation, 30% architecture/solution design, 40% scenario analysis/troubleshooting.
- Questions must test judgement and applied competence, not rote recall alone.
- Each exam level has a distinct blueprint and increasing complexity.
- Use a bank larger than 100 questions wherever feasible; randomly select 100 for each attempt.
- Questions require technical review, editorial review, answer-key validation and approval before publication.
- Do not expose answer keys or explanations to candidates during an active exam.
- Secure timer, server-side expiry, server-side grading, assigned-question validation, attempt audit and certificate issuance after a pass.
- Certificate validity: two years, with verification, expiry, revocation and renewal support.

### 8.2 Attempts included per paid examination seat
- **Associate:** one attempt per payment. A failed attempt requires a new paid seat.
- **Professional:** one attempt per payment. A failed attempt requires a new paid seat.
- **Expert:** two attempts per payment. If both attempts are unsuccessful, a new paid seat is required.
- A payment/seat is bound to one registered Academy user. It cannot be shared across two users.
- Partner/MSP/corporate bulk seats may be purchased by an organisation and allocated to named users. Once allocated, each seat is bound to its designated learner.
- Ordinary learners must not see or manage voucher codes or a voucher wallet. They should see examination eligibility, purchase/seat status and attempts remaining. Voucher/entitlement administration remains an internal/organisation-admin function.

### 8.3 Approved certification pricing
The approved USD list prices are identical across all six product programmes:
- Associate: **US$99**, one attempt.
- Professional: **US$179**, one attempt.
- Expert: **US$279**, two attempts included in one purchase.

USD is the authoritative list currency. An optional NGN checkout amount must be calculated from a fresh, timestamped USD/NGN FX quote at checkout. Show the rate, quote timestamp, NGN total and expiry to the learner; do not hardcode a permanent naira price. FX provider, rounding/spread and quote-lock duration are part of the Paystack integration workstream. Payment remains disabled until Paystack is configured and tested.

A paid seat is bound to one registered learner. Associate and Professional failures require a new paid seat. Expert includes two attempts; no cash refund for an unused second attempt after a first-attempt pass. Organisational bulk seats may be purchased centrally but must be allocated to named learners.

The 18 certification programmes carry these approved prices in the database. They remain unpublished/unavailable for live examination until each programme has at least 200 technically and editorially reviewed, approved questions and the secure 100-question/80-minute exam workflow passes QA. Generated or draft questions must never be served to candidates.

## 9. Course assessments versus certification examinations

These are separate systems and must be labelled clearly:

- **Course assessments:** free, repeatable learning checks; may be required for course completion and badges.
- **Professional certification examinations:** paid, secure, 100-question, 80-minute examinations with strict attempt limits and independently issued credentials.

The existing 18 published course exams and 20-question banks are course-assessment assets unless deliberately redesigned. They must not be represented as the new professional certification exams.

## 10. Vorqara Academy Live

Create a permanent live-learning programme with quarterly flagship webinars plus additional product-release sessions.

Support:
- Free and paid events.
- Registration and capacity management.
- Calendar scheduling and reminders.
- Live meeting link integration.
- Attendance tracking.
- Recording metadata and authorised playback.
- Event resources, slides and follow-up learning links.
- Q&A and learner feedback.
- On-demand recordings where permitted.

Use webinars to introduce new product features, show live demonstrations, explain enterprise use cases and direct learners to updated courses/labs. A feature release should not automatically invalidate an existing certificate. Certification renewal follows the two-year credential policy and a separately published recertification standard.

Paid workshops or certification-preparation classes are separate from certification examination fees. Attendance alone does not award certification.

## 11. Instructor Centre and Learning Studio

Build a role-restricted Instructor Centre for future Vorqara engineers, product specialists, approved professional instructors and guest instructors.

Capabilities:
- Instructor profiles, expertise and approval status.
- Course/class assignment.
- Live class scheduling and learner registration.
- Recorded class upload, metadata, captions/transcripts and lesson linking.
- Slides, documents, lab assignments and resources.
- Attendance and learner feedback.
- Assessment/assignment review where applicable.
- Approval workflow before publication.
- Recording library with access controls and retention rules.

Start with manual video uploads and metadata. Add meeting-platform integrations (e.g. Zoom/Teams) later after credentials, API permissions and recording workflows are configured. The Academy must not claim it can record a live meeting itself without a configured meeting provider.

**Vorqara Learning Studio** is the internal content-production workspace. It should help authorised staff turn supplied recordings into transcripts, chapters, captions, lesson summaries, knowledge checks, practical exercises and structured course content. AI-assisted outputs must be reviewed by a qualified instructor before publication.

Video delivery should use controlled streaming/storage, not unrestricted public file links. Enforce file type/size limits, signed playback access, retention and storage-cost controls.

## 12. Academy information architecture

Primary sections:
1. Learning Centre.
2. Foundation Academy.
3. Sales Academy.
4. Sales Technical Academy.
5. Technical Academy.
6. Partner Academy.
7. MSP Academy.
8. Corporate Academy.
9. Professional Certification Centre.
10. Vorqara Cybersecurity Labs.
11. Vorqara Practical Skills Badges.
12. Vorqara Academy Live.
13. Instructor Centre.
14. Learning Resources and Recordings Library.
15. Academy Administration.

Learner dashboard should show courses, progress, course badges, practical badges, certification pathways, paid examination seats/attempts remaining, certificates and renewal status. Do not show voucher codes or a voucher wallet to ordinary learners.

## 13. Vorqara One integration

Vorqara One is the authoritative customer/partner/MSP/subscription/deployment/licensing portal. Academy integration should eventually consume secure subscription and organisation entitlements from Vorqara One:
- organisation identity and membership;
- active product subscriptions;
- subscribed product list;
- employee eligibility;
- training entitlements;
- certification status and reporting.

Do not trust client-provided subscription claims. Use authenticated server-to-server events or validated APIs, idempotent entitlement updates, audit trails and a documented grace-period policy. Academy remains a learning system, not a replacement for product dashboards or Vorqara One.

## 14. Security, privacy and operational requirements

- Tenant isolation for organisations, partner/MSP rosters and reporting.
- Least-privilege role permissions for learners, instructors, organisation admins and Academy staff.
- RLS on all exposed tables.
- Certification answer keys inaccessible to learners and unauthorised roles.
- Payment webhook signature verification and idempotency.
- Account-bound seats/entitlements.
- Audit all sensitive admin, voucher, payment, exam and certificate actions.
- Secure recording access and lab isolation.
- No unrestricted command execution in labs or product agents.
- Data minimisation, retention and deletion rules.
- Accessibility and responsive design.
- Clear content status: draft, review, approved, published, archived.

## 15. Delivery plan and release gates

1. Confirm product feature truth-source and course blueprint for all six products.
2. Expand curriculum and role-specific modules.
3. Build optional foundation learning, advisory readiness recommendations and badge workflows; do not enforce foundation prerequisites.
4. Build practical-lab catalogue and secure lab lifecycle.
5. Build separate certification programmes, question bank, seat/attempt model and secure exam flow.
6. Build partner/MSP subscription entitlements (Vorqara One integration contract required).
7. Build Academy Live event and attendance workflows.
8. Build Instructor Centre, uploads and Learning Studio foundations.
9. Configure NGN/USD certification pricing after commercial approval; keep checkout disabled pending Paystack.
10. Run database security review, RLS tests, API tests, exam integrity tests, responsive QA and production build.
11. Commit the complete release to GitHub and deploy once the Vercel daily deployment limit permits.

### Explicitly not complete until verified
- Actual 1,800+ reviewed certification questions (18 exams × 100) and larger randomised banks.
- Final NGN/USD certification price list.
- Paystack integration and payment webhooks.
- Vorqara One subscription entitlement API.
- Isolated hands-on lab infrastructure.
- Live meeting provider integration and automatic recording import.
- Video storage/streaming provider and captions pipeline.
- Instructor and Learning Studio workflows.
- Production UI/browser QA and final Vercel deployment.

This specification is the source of truth for the expanded Academy implementation. Do not label planned capabilities as live or complete until implemented and tested.


## Implementation status snapshot — 28 December 2026

The source-of-truth scope above remains the target. The following status distinguishes implemented foundations from outstanding production gates.

### Implemented on the current feature branch
- Six product curricula across Sales, Sales Technical and Technical tracks (18 published courses).
- Three optional foundation pathways with authored learning units and advisory readiness assessments. They do not gate course access or certification.
- Six published guided practical simulations, learner written reflections and staff review workflow.
- Academy Live event administration, public event catalogue and registration foundations.
- Instructor Centre / Learning Studio foundations for controlled resource uploads, review and lesson assignment.
- Partner/MSP/Corporate organisation course assignment and learning-progress reporting foundations.
- Separate course knowledge checks and professional certification exam engine.
- Professional certification admin review/import/publication governance and 18 programme catalogue entries.
- All 18 canonical certification seed banks, 200 questions each (3,600 draft questions), with 60/60/80 domain composition. Repository-wide structural validation passed 18/18. The latest two Spark banks remain technical-review pending; all owner approval and independent SME validation remains pending.

### Not yet complete or verified
- Full semantic question and answer-key audit, owner approval and qualified independent SME validation for every certification question.
- Import of the complete draft banks into the Academy review database; live Supabase still has 151 Flock Associate draft questions and zero approved questions.
- Vorqara One server-to-server subscription/organisation entitlement integration for Partner/MSP product training.
- Executable isolated lab provisioning; current labs are guided synthetic exercises, not command-enabled sandboxes.
- Configured live meeting provider, event recording ingestion and on-demand replay workflow.
- Authenticated end-to-end verification for learner, instructor, organisation admin and Academy staff roles.
- Branded email sender and Paystack/FX checkout, intentionally deferred until the external configuration is available.
- Final CI/build confirmation, feature-branch reconciliation with the two commits on main, responsive/browser QA and production deployment.

No item in the outstanding list should be described as live or complete until the implementation and verification evidence exists.


### Academy Live recording workflow implementation note — 28 December 2026

Manual event recording upload and attendee-only playback foundations are now implemented on the feature branch. Administrators can upload private MP4/WebM recordings (250 MB maximum), attach them to an event, and learners marked attended can obtain a short-lived playback link after the event is completed. Storage policies and private authorization checks enforce this boundary. This does not configure a live meeting provider or automatically import meeting recordings, and authenticated end-to-end verification remains outstanding.


## Public-schema client privilege hardening — 28 December 2026

- A broader privilege audit found that client roles had inherited broad table privileges across the public schema, including TRUNCATE, TRIGGER, REFERENCES and PostgreSQL 17 MAINTAIN. RLS does not protect TRUNCATE.
- All direct INSERT/UPDATE/DELETE/TRUNCATE/REFERENCES/TRIGGER/MAINTAIN privileges have been revoked from `anon` across public tables.
- For `authenticated`, direct DML is now granted only on `profiles` (INSERT/UPDATE), `organizations` (INSERT/UPDATE) and `organization_members` (INSERT/UPDATE/DELETE), each of which has matching RLS policies. All other public-table DML is revoked.
- TRUNCATE, TRIGGER, REFERENCES and MAINTAIN are revoked from both client roles across all public tables.
- All direct sequence privileges are revoked from anon/authenticated. Default table and sequence privileges for future objects created by the `postgres` migration owner have been hardened to avoid reintroducing broad client grants.
- Verification query confirms the only remaining client DML grants are the three policy-backed tables above; no anon DML grants, no client TRUNCATE/MAINTAIN grants and no client sequence access remain.
- The seven RLS-enabled/no-policy advisor INFO findings remain intentionally locked tables. They now have no direct client DML grants; access is through guarded RPCs only.
- Security advisor result: no anonymous SECURITY DEFINER function warnings. Remaining authenticated SECURITY DEFINER warnings correspond to application RPCs with internal user/staff/tenant checks. Leaked-password protection remains the separate Auth configuration warning.


### CI status — 28 December 2026

The current feature-branch head passed GitHub Actions Academy CI run #147, including the all-18-bank catalogue validator, individual certification-bank validators and the Next.js production build. Vercel deployment remains blocked by the account's build-rate limit, so the latest commit has not been preview-deployed or production-deployed and browser QA is still pending.


## Final CI verification — 28 December 2026

- GitHub Actions Academy CI run **#151** for feature-branch commit `3ba94f2f6e8189a7618b7b380ab31714d78bf308` completed successfully.
- The run passed dependency installation, full 18-programme catalogue validation, every individual bank validator and the Next.js production build.
- No source changes have been made after this commit at the time of this record.
- Vercel still reports a deployment-rate-limit failure for the feature branch. The latest source is CI-green but has not been preview-deployed or production-deployed.
