# Vorqara Academy — Professional Certification Question Bank Blueprint

**Status:** Authoring and internal technical-review standard; not a publication approval  
**Date:** 27 December 2026  
**Scope:** 18 professional certifications across Flock, Entry, Keybox, Forge, Beacon and Spark.

## Non-negotiable exam specification

- 100 scored questions per sitting; 80 minutes; 80% pass mark.
- Two-year credential validity (730 days).
- At least 200 approved, non-duplicative questions in each programme before publication; select 100 at random per attempt.
- Target blueprint per bank: 30% technical/implementation, 30% architecture/design, 40% scenario analysis/troubleshooting. Each bank must maintain this distribution across its approved pool, not merely the live exam.
- Associate: foundational practitioner judgement; Professional: independent implementation and integration; Expert: enterprise architecture, failure analysis, trade-offs and complex scenarios.
- Four plausible options, one defensible best answer, answer key A–D, substantive rationale, product-specific domain, difficulty matching programme level.
- No questions may claim unreleased product functions are currently available. Questions about roadmap capabilities must explicitly frame them as design choices or future-state architecture.
- Never serve answer keys or rationales to candidates during an active exam. Only approved questions may be selected.
- Each question must be original, unambiguous, technically defensible, free of hidden assumptions, and have distractors that represent realistic misconceptions.
- Internal AI-assisted review is not independent product-owner or external SME sign-off. Final publication requires the product owner's approval; high-stakes certification quality should also receive a qualified human SME review.

## Programme blueprints

Every programme bank must contain 200 approved items with approximately 60 technical, 60 architecture and 80 scenario items. Within each domain, distribute across the listed topics and ensure the question's complexity matches the credential level.

### Vorqara Flock — Endpoint security
- **Associate (VFCA):** endpoint lifecycle and enrolment concepts; device inventory and health; endpoint policy fundamentals; Windows endpoint operations; Linux/macOS platform awareness; telemetry minimisation; alert triage; authorised isolation/restore concepts; RBAC, audit and tenant boundaries. No arbitrary command execution.
- **Professional (VFCP):** secure fleet onboarding; policy design and staged rollout; agent health diagnosis; endpoint event triage; isolation/restore approvals; credential rotation and recovery; multi-OS operational differences; reporting and integrations; change windows and rollback.
- **Expert (VFCE):** distributed enterprise fleet architecture; tenant isolation and delegated operations; resilience and recovery design; endpoint telemetry governance; large-scale policy conflict analysis; incident containment trade-offs; integration architecture; operational risk and control validation.

### Vorqara Entry — Identity and access management
- **Associate (VEICA):** identity lifecycle, authentication vs authorisation, MFA concepts, SSO fundamentals, RBAC, least privilege, account recovery, audit events and common identity risks.
- **Professional (VEICP):** joiner/mover/leaver workflows; SAML/OIDC/OAuth2 distinctions; federation troubleshooting; SCIM/directory integration concepts; conditional access and policy design; delegated administration; access reviews; recovery and audit.
- **Expert (VEICE):** hybrid identity architecture; federation trust boundaries; lifecycle governance at scale; resilient authentication; identity threat scenarios; segregation of duties; migration strategy; policy conflict and enterprise integration design.

### Vorqara Keybox — Privileged access management
- **Associate (VKPCA):** privileged account risks; vaulting concepts; credential handling; approval workflows; least privilege; time-bound access; rotation concepts; audit trails and emergency access principles.
- **Professional (VKPCP):** onboarding privileged identities; vault policy design; approval and checkout flows; rotation failure handling; service-account considerations; session governance; audit investigation; integration with identity controls.
- **Expert (VKPCE):** enterprise PAM architecture; multi-environment trust boundaries; break-glass design; high availability and recovery; privileged session governance; secrets lifecycle; operational segregation; threat-led architecture trade-offs.

### Vorqara Forge — Application and software security
- **Associate (VFACA):** secure SDLC concepts; SAST/SCA/secrets/IaC basics; vulnerability classes; dependency risk; findings triage; remediation verification; CI/CD security principles; SBOM fundamentals.
- **Professional (VFACP):** pipeline integration; scan configuration and tuning; false-positive analysis; dependency and secret remediation; IaC/container findings; prioritisation using exploitability and business context; developer workflow design; exception governance.
- **Expert (VFACE):** enterprise AppSec programme architecture; policy-as-code; software supply-chain risk; multi-repository governance; secure build provenance; risk acceptance; integration strategy; scalable remediation metrics and assurance.

### Vorqara Beacon — Detection and security operations
- **Associate (VBSA):** event/log concepts; asset context; alert severity; triage workflow; detection fundamentals; evidence handling; incident lifecycle; escalation and audit.
- **Professional (VBSP):** ingestion quality; detection logic and tuning; correlation; threat-intelligence enrichment; investigation and case management; false-positive reduction; response playbooks with approval; operational metrics.
- **Expert (VBSE):** enterprise detection architecture; telemetry strategy; detection engineering lifecycle; threat-hunting methodology; SOC workflow design; resilience and scale; response governance; cross-domain correlation and assurance.

### Vorqara Spark — AI-powered security intelligence
- **Associate (VSASCA):** AI/LLM fundamentals; security use cases; hallucination and confidence; prompt injection awareness; data classification; human review; safe summarisation; audit and privacy boundaries.
- **Professional (VSASCP):** evaluating AI-assisted findings; grounding and source validation; prompt-injection controls; sensitive-data boundaries; workflow integration; model/provider governance; analyst verification; failure handling.
- **Expert (VSASCE):** secure AI architecture; model/provider risk; retrieval and data isolation; adversarial prompt threat models; human-in-the-loop control design; cross-product insight governance; evaluation and monitoring; resilience and accountability.

## Review gates before the owner sees a bank

1. **Structural validation:** minimum 200 items; unique prompts; exactly four options; valid A–D answer; rationale at least 20 characters; allowed domain/difficulty; no missing programme mapping.
2. **Technical review:** answer correctness, product-scope fidelity, terminology, security safety, realistic implementation assumptions, and absence of unsupported feature claims.
3. **Assessment quality review:** one best answer; distractors plausible but clearly inferior; no trick wording; no duplicate concepts; no answer-key pattern; appropriate cognitive load and level.
4. **Blueprint review:** 30/30/40 distribution; topic coverage; sufficient scenario diversity; no single feature dominating the bank.
5. **Publication review:** product-owner sign-off, human SME review record, versioned bank, retirement/replacement path, and exam-selection test.
6. **Security review:** candidates cannot query question banks or answer keys; attempt snapshots contain only selected question identifiers and safe prompt/options; server-side grading only; approved-only selection; audit trail.

## Current database baseline at 27 December 2026

A live count query found 18 programme records, all unpublished. Flock Associate contains 51 draft questions and zero approved questions. The other 17 programmes contain zero questions. Consequently, no professional certification examination is ready for publication. This document defines the complete bank blueprint; it does not claim that 3,600 questions have been authored or reviewed.

## Approval boundary

The assistant can perform an internal first-pass technical and editorial review against the approved product feature baseline and this blueprint. It cannot truthfully certify independent SME validation or final product-owner approval. The owner must approve each complete reviewed bank before any question or programme is published.
