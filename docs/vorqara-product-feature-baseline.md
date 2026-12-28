# Vorqara Product Feature Baseline for Academy
**Approved direction:** 27 December 2026  
**Purpose:** Source of truth for Academy curriculum, labs, demonstrations and professional-certification blueprints.

This document defines the approved target feature scope. It does **not** mean every capability is already implemented in the commercial products. Content must label capabilities as available, beta, planned or conceptual based on the product release record at publication time. No course, exam or lab may claim a planned feature is currently available.

## Shared platform capabilities
- Vorqara One customer, partner, MSP and enterprise administration; organisation and delegated administration.
- Central licensing, subscriptions, entitlement management, deployment registration and lifecycle.
- Tenant isolation, role-based access, audit trails, policy and configuration management.
- SaaS/multi-tenant, dedicated cloud, customer-managed private cloud, on-premises/self-hosted and hybrid deployment options assessed product-by-product; never promise an unsupported model.
- API and ecosystem integrations, reporting, support workflows and Academy enablement.
- Security-by-design: least privilege, encryption, secure identity, data minimisation, human approval for sensitive actions and auditable operations.

## 1. Vorqara Flock — Endpoint Security
**Core scope**
- Windows, Linux and macOS endpoint coverage (Windows beta first; other platforms subject to release readiness).
- Secure agent enrolment, identity and credential lifecycle; endpoint inventory and health.
- Endpoint visibility and telemetry minimised to operational/security needs.
- Central endpoint policy and configuration management.
- Suspicious process/behaviour visibility, security event review and incident workflow.
- Endpoint isolation/restore where supported and authorised; lifecycle status and audit.
- RBAC, tenant separation, reporting and controlled integrations.

**Advanced roadmap**
- Deeper EDR analytics, threat hunting, application/device control, vulnerability exposure visibility and approved remediation workflows.

**Non-negotiable boundary:** no arbitrary remote command execution. Sensitive actions require policy controls, authorisation, audit and human approval as designed.

## 2. Vorqara Entry — Identity & Access Management
**Core scope**
- Workforce identity lifecycle and joiner/mover/leaver workflows.
- Authentication and secure account recovery; MFA and passwordless options as released.
- SSO and federation using supported standards (SAML, OAuth 2.0, OpenID Connect).
- Directory and lifecycle provisioning integrations, including SCIM where supported.
- RBAC and policy-based access; delegated administration.
- Access reviews, identity audit and reporting.
- Integration with Keybox for privileged identity workflows.

**Advanced roadmap**
- Adaptive/risk-based authentication, identity threat detection, deeper identity governance and automated lifecycle orchestration.

## 3. Vorqara Keybox — Privileged Access Management
**Core scope**
- Privileged account discovery/inventory and ownership.
- Secure credential and secret storage; controlled retrieval and rotation where supported.
- Access requests, approvals, least-privilege policies and time-bounded access.
- Privileged session lifecycle and audit; session recording where supported.
- Secrets management for administrators and approved workloads.
- Multi-environment policy, reporting and integrations.

**Advanced roadmap**
- Expanded SSH/RDP brokering, database/cloud privileged access, DevOps secrets integrations, richer analytics and session intelligence.

## 4. Vorqara Forge — Application & Code Security
**Core scope**
- Secure SDLC and repository integration.
- Static application security testing (SAST), software composition analysis (SCA) and secrets detection.
- Infrastructure-as-code and container/image scanning.
- API security assessment and dynamic testing where supported.
- Findings triage, severity/context, remediation guidance and developer workflows.
- CI/CD integration, SBOM/reporting and audit.

**Advanced roadmap**
- Expanded DAST/API runtime coverage, software supply-chain assurance, custom policy engines, risk prioritisation and AI-assisted analysis.

## 5. Vorqara Beacon — Detection & Security Operations
**Core scope**
- Security telemetry/log ingestion and asset context.
- Detection rules, alerting and event correlation.
- Threat-intelligence context and enrichment.
- Investigation workflow, case management and evidence timeline.
- Response playbooks with approval controls and integration boundaries.
- Dashboards, operational reporting and audit.

**Advanced roadmap**
- Broader SIEM capabilities, SOAR automation, UEBA, threat hunting, detection engineering coverage and expanded integrations.

## 6. Vorqara Spark — AI & Security Intelligence
**Core scope**
- Security-focused AI copilot and knowledge assistance.
- Threat-intelligence summarisation and investigation support.
- Detection/content drafting assistance and report generation.
- Cross-product security insights where authorised data access exists.
- AI-assisted workflows with human review and approval.
- Model/provider governance, audit, data boundaries and secure integration.

**Advanced roadmap**
- AI-assisted threat hunting, posture recommendations, multi-source correlation, controlled workflow automation, model-risk assessment and stronger prompt-injection/data-exfiltration protections.

## Academy mapping rules
- Every product curriculum must cover product purpose, architecture, supported deployment models, security boundaries, operations, integrations and troubleshooting appropriate to the learner track.
- Sales courses focus on discovery, qualification, value, commercial packaging, proposals and accurate claims.
- Sales Technical courses focus on architecture, requirements, supported deployment, integrations, demonstrations, validation and technical objections.
- Technical courses focus on implementation, configuration, administration, operations, incident workflows and troubleshooting.
- Technical certification levels progress from Associate implementation fundamentals, to Professional design/operations, to Expert architecture, complex scenarios and trade-offs.
- Practical labs must use isolated, least-privilege, resettable environments or clearly labelled simulations. Never connect learners to customer production systems.
- Foundation units should be tailored to course prerequisites. Readiness checks and remedial learning are preferred to arbitrary barriers.
- Certification questions must test only approved, documented product capabilities and broadly applicable industry concepts. Planned capabilities may appear only as clearly framed architecture/roadmap questions, never as claims of current product functionality.

## Commercial certification pricing (approved)
The USD list price is authoritative and identical across all six product certification programmes:
- Associate: **US$99** — one attempt.
- Professional: **US$179** — one attempt.
- Expert: **US$279** — two attempts included in the same purchase.

NGN checkout is an optional local-currency equivalent calculated from the USD list price using a configured, timestamped FX quote at checkout. Do not hardcode a permanent NGN price or reuse an expired quote. Show the rate, quote time, NGN total and quote expiry before payment. The exact FX provider, spread/rounding policy and quote-lock duration are part of the Paystack/payment configuration workstream; payments remain disabled until that integration is completed and tested.

A paid seat is bound to one learner. Associate and Professional failures require a new purchase for a retake. Expert includes two attempts; unused second attempts are not refundable after a first-attempt pass. Bulk organisational seats may be purchased centrally but must be allocated to named learners before an attempt.

## Certification exam standard
- 100 questions, 80 minutes, 80% pass mark, two-year certificate validity.
- Blueprint target: 30% technical knowledge/implementation, 30% architecture/design, 40% scenario analysis/troubleshooting.
- Randomised 100-question sitting from a reviewed bank of at least 200 approved questions per programme.
- Each question requires technical and editorial review, answer-key validation and approval. Draft/generated questions are not eligible for a live examination.
- Course knowledge checks remain free and separate from paid professional certification.
