# Vorqara Academy — Final Release Readiness

**Checkpoint:** 27 December 2026 (updated after draft lab seeding)  
**Target:** Controlled production deployment on 28 December 2026  
**Repository:** `Vorqara/vorqara-academy`  
**Branch:** `academy/expanded-ecosystem-rollout`  
**Production project:** `vorqara-academy`

This document is the release gate. A green source build is necessary but is not evidence that every workflow has passed production QA.

## Approved scope to preserve

- Seven Academy divisions: Sales, Sales Technical, Technical, Partner, MSP, Corporate and Academy Administration.
- Six approved Vorqara products only: Flock, Entry, Keybox, Forge, Beacon and Spark.
- Eighteen product/role learning paths (Sales, Sales Technical and Technical for each product).
- Free, account-bound individual training. Partner/MSP training is free for employees of organisations with the relevant active Vorqara product subscription.
- Training completion badges are not professional certifications.
- Professional certification is separate and paid: six products x Associate, Professional and Expert (18 programmes).
- Associate: US$99, one attempt. Professional: US$179, one attempt. Expert: US$279, two attempts in the same purchase. Certificates valid for two years.
- Professional exams: 100 questions, 80 minutes, 80% pass mark, 200+ approved questions in each bank, 100 randomised per sitting. Do not expose answer keys to candidates.
- NGN checkout must use a fresh, timestamped USD/NGN quote with visible rate, expiry and final amount. No fixed hardcoded NGN conversion.
- Paystack and branded email are intentionally deferred to the following week.

## Verified at this checkpoint

- Dedicated Academy Supabase project is active and its migrations through `academy_two_foundation_units_for_all_courses_v1` are recorded.
- Eighteen course records and the two contextual foundation modules per course are present in the database.
- Three shared foundation paths exist.
- Free individual enrolment has a dedicated authenticated workflow.
- Certification programme records and approved USD prices exist; all programmes remain unpublished.
- Certification question insertion has been tested after correcting the JSON-to-record column mapping. The Flock Associate bank currently contains 51 unique draft questions. They have not been approved.
- Six unpublished, synthetic-data lab exercises (Flock, Entry, Keybox, Forge, Beacon and Spark) are seeded in the Academy database. They are draft curriculum content only, not an operational lab execution environment.
- The feature branch is 19 commits ahead of `main`, with no commits behind it.
- Draft PR #1 exists. It is intentionally not merged.
- A previous production build passed, but it was for an earlier commit.
- The current production deployment still serves an earlier `main` commit, not the full expanded feature branch.

## Release blockers / explicit non-claims

The following are not complete or not yet verified and must not be represented as finished:

1. **Professional certification banks:** the requirement is 200+ reviewed/approved questions for each of 18 programmes (3,600 minimum). Current verified content is 51 draft questions in Flock Associate and zero in the other 17 programmes. No certification exam is ready to publish.
2. **Practical labs:** database foundations exist, but no populated practical lab catalogue or complete learner-facing lab execution/submission workflow has been verified.
3. **Instructor Centre and Learning Studio:** instructor/session schema exists, but there are no instructor or session records and no verified end-to-end instructor authoring/upload workflow.
4. **Quarterly Academy Live/webinars:** event and registration schema exists, but no event records or verified scheduling/registration/recording workflow has been confirmed.
5. **Foundation readiness/exemptions:** three foundation paths exist; full placement assessment, exemption and remedial pathway behaviour still requires verification.
6. **Production UI QA:** mobile/responsive, accessibility, navigation, learner, partner/MSP, corporate and administration flows need end-to-end production-candidate QA.
7. **Latest source build:** the exact feature-branch head must pass CI after all remaining changes. The previous successful build was not for the latest complete release candidate.
8. **Production deployment:** the full candidate must be deployed and smoke-tested before the Academy is announced.

## Deployment decision

**NO-GO until the release candidate is merged and deployed from the intended branch, the latest build is green, critical learner/admin flows pass smoke tests, and the product owner accepts the explicitly gated features.**

If the 28 December release proceeds before certification banks, labs, instructor delivery and webinars are complete, it must be described as an initial Academy launch with those capabilities visibly marked as forthcoming or gated. Do not imply the entire approved ecosystem is live.

## Following-week integrations

- Configure and verify branded email using the existing Vorqara Resend account and approved Academy sender addresses; do not change unrelated DNS records.
- Create/configure Paystack and implement server-verified payment callbacks, idempotency, payment reconciliation, refund/failed-payment handling and learner-bound certification entitlements.
- Implement a live FX quote provider, quote timestamp/expiry, rounding and documented spread before enabling NGN checkout.
- Keep payment and email secrets server-side and out of source control.


## Update — 27 December 2026 (learner catalogue expansion)

- Six product-aligned practical simulation exercises have been published in Supabase and exposed through `/labs` and `/api/academy/labs`. The catalogue clearly labels them as synthetic guided simulations; it does not imply live infrastructure, automated grading, learner submission workflows, or sandbox provisioning.
- Three foundation pathways have been published and exposed through `/foundations` and `/api/academy/foundations`. Automated placement, exemption and remedial assessment are not enabled; foundation pathways are therefore optional and do not block course enrolment.
- Practical lab read access is explicitly limited by RLS to published rows for anon/authenticated roles.
- Course catalogue navigation now links to practical labs and foundation pathways.

## Remaining release blockers (unchanged)

- Professional certification banks are not ready for publication. The 18 programmes still require at least 200 reviewed/approved questions each; currently only Flock Associate has 51 unapproved questions and the other 17 programmes have none. No professional certification exam is published. These must not be represented as complete or exposed for purchase.
- Instructor Centre/Learning Studio and instructor recording/upload workflows are not implemented end-to-end.
- Academy Live event scheduling, registration, meeting access and replay workflows are not implemented end-to-end.
- Foundation readiness tests, scoring, exemption decisions and remedial routing are not implemented.
- Partner/MSP/Corporate portal workflows require full end-to-end verification, including tenant separation, vouchers, reporting and admin permissions.
- Lab learner submissions, instructor assessment and isolated executable sandbox provisioning are not implemented.
- Email delivery and Paystack/FX checkout remain intentionally deferred to next week.
- Latest code changes must pass CI/build and preview smoke tests before merge and production deployment.

**Release decision: NO-GO for a claim of complete Academy functionality until these gates are closed or explicitly excluded from the launch scope with clear product messaging.**


## Update — 27 December 2026 (consolidated certification blueprint)

- Added `docs/professional-certification-question-bank-blueprint.md` defining the topic/competency blueprint for all 18 programmes, the 30/30/40 question-domain balance, level expectations, structural/technical/editorial/security review gates, and the product-owner approval boundary.
- A fresh live database count confirms all 18 programmes remain unpublished. Flock Associate has 51 draft questions and zero approved; the other 17 programmes have zero questions. The 3,600-question minimum is therefore not yet met, and no certification bank is ready for owner approval or publication.
- Internal assistant review can assess technical accuracy against the approved product feature baseline, but it is not independent SME validation. Product-owner approval and qualified human SME review remain explicit gates.
- The six guided lab simulations and three foundation paths were subsequently published in Supabase. These are guided/synthetic learning resources only; they do not provide executable isolated sandboxes, automated grading, readiness placement or exemption workflows.


## Update — 27 December 2026 (Instructor Centre and Academy Live foundations)

- Added authenticated instructor application submission through a narrowly scoped SECURITY DEFINER RPC. Applicants can submit a display name, biography, instructor category and expertise tags; applications remain pending and unpublished. Authenticated users cannot grant themselves instructor approval or publishing rights.
- Added a public upcoming-event catalogue endpoint and authenticated event registration through a row-locked RPC that checks publication status, event end time, capacity and duplicate registration.
- Paid event registration is explicitly blocked until Paystack checkout is implemented; no paid event can be registered without payment.
- Added learner-facing Instructor Centre application page and Academy Live event listing/registration page, with navigation entry points from the home and course catalogue.
- Database function privileges were verified: both RPCs are executable by authenticated users and not by anon.
- These additions do not yet constitute the full Learning Studio: instructor approval administration, recording upload/storage, captions/transcripts, course authoring, live meeting provisioning, attendance administration and replay delivery remain outstanding.
- No Academy Live event records have been seeded, so the event page will correctly show an empty-state until administrators schedule and publish real events.
- This source change is committed on `academy/expanded-ecosystem-rollout` at `c92e59b258745310a8ef8ea27ef35fcef2b7a090`. It has not been deployed to production or verified by a fresh build.


## Update — 27 December 2026 (learner practical-lab submissions)

- Added authenticated reflection submission for published practical simulations. Learners submit structured written analysis against a selected lab; the server validates authentication, published-lab status and submission length before recording it against the learner account.
- The database RPC is SECURITY DEFINER with a fixed empty search path, checks the authenticated user, and does not accept a client-supplied user ID. Execute permission is granted to authenticated users only.
- Updated the learner-facing lab page with a reflection form and explicit messaging that submissions await instructor review. No automated grading, executable sandbox or practical-skill badge is claimed.
- Instructor review, feedback, score assignment and learner resubmission remain to be built.


## Update — 28 December 2026 (foundation pathways confirmed optional)

- Product-course foundation mappings are advisory recommendations only. All 36 course-to-foundation mappings have `is_required=false` in the live Academy database.
- Foundation path records remain `readiness_required=false`.
- Readiness assessments help learners identify strengths and receive suggested review content. No score or foundation completion may block course enrolment, lesson access, course assessments, professional certification eligibility or checkout.
- Learner-facing Foundations page now describes the pathways as optional and removes wording that implied a learner must complete them before progressing.
- The foundation-readiness API explicitly returns recommendations only and states that foundation learning never gates access.


## Update — 28 December 2026 (course assessments separated from professional certification)

- The 18 published course assessments are now explicitly treated as free, repeatable course knowledge checks. They remain separate from the 18 paid professional certification programmes.
- Course knowledge checks remain available after course completion, select 15 questions from the existing 20-question course bank, use the course-level timer/pass mark, and allow repeat attempts. A single active attempt is permitted; expired abandoned attempts are cleared server-side before another attempt can start.
- Course knowledge checks no longer require examination vouchers. They do not create professional certificates. Historical course certificates, if any, are preserved; new course knowledge-check passes are recorded as learning assessment results only.
- Learner pages now use “Course knowledge check” terminology and explicitly state that this is not a professional certification. The professional certification catalogue and paid exam entitlement flow remain separate.
- Database RPCs enforce authentication, completed-course eligibility, server-side question selection, attempt ownership, timer expiry, server-side grading, and audit events.


## Update — 28 December 2026 (professional certification engine)

- Added a separate professional certification engine with 100-question randomised sittings, 80-minute server-side deadlines, 80% pass threshold, approved-bank release gating (minimum 200), secure server-side grading, attempt entitlement consumption and two-year professional credential issuance.
- Added a distinct professional certification certificate table with RLS enabled, no direct anon/authenticated table access and public safe-metadata verification.
- Added authenticated start/submit APIs, a timed examination interface, a published-programme catalogue API, learner entitlement API and credential verification integration.
- All 18 programmes remain unpublished. Flock Associate has 51 draft questions and zero approved; the other 17 programmes have no questions. The new engine cannot start until a programme is published, has 200+ approved questions and the learner has an active entitlement.
- Paystack/FX checkout is not integrated. No payment or live certification purchase is available. Full authenticated browser QA is not possible until a qualifying bank and active entitlement exist.


## Update — 28 December 2026 (build verification)

- GitHub Actions Academy CI completed successfully for the latest PR merge candidate after fixing a TypeScript nullability error in paid Academy Live event validation. The optimized Next.js production build and TypeScript checks passed, and the build generated the expected Academy routes, including the new professional certification examination page and APIs.
- The Vercel status check remains failed because the account's daily deployment request limit was reached. This is a deployment-rate-limit issue, not a source compilation failure. No new production deployment was attempted, and the PR remains draft/open.
- The feature branch is more than 120 commits ahead of main and zero commits behind. The branch is still not merged. Production remains on the earlier deployment until the release gates are closed and the deployment limit resets.

## Update — 28 December 2026 (certification question governance)

- Added the administrator certification question review console at `/admin/certifications`, linked from the Academy control centre.
- Added admin-only programme/question listing, per-question review records, question editing, validated 1–200 question JSON batch import, and controlled programme publication.
- Each question now tracks technical review, owner approval and independent SME validation separately. A question becomes exam-eligible only after all three are approved; internal AI review is not treated as external SME validation.
- Editing a question resets all approvals. Imported questions are drafts, require unique prompts, four distinct options, valid answer key, rationale, domain and difficulty matching the certification level.
- Programme publication requires at least 200 fully approved questions and the 30% technical / 30% architecture / 40% scenario blueprint, in addition to the 100-question, 80-minute, 80% pass and two-year validity standard.
- All 18 programmes remain unpublished. Flock Associate has 51 draft questions; no questions have review approvals. The other 17 banks are empty.
- Database migrations applied to the Academy Supabase project. New admin RPCs deny anonymous execution and check the Academy staff administrator role internally.
- Source build for these newest commits is awaiting CI; Vercel remains blocked by its deployment request limit. No production deployment was made.

## Update — 28 December 2026 (practical review workflow verification)

- The learner reflection submission flow is complemented by an administrator review interface at `/admin/reviews`.
- The interface supports review outcomes (reviewed, passed, needs revision), an optional 0–100 score and required written feedback. The API validates the request and checks the signed-in Academy staff administrator role.
- The live review RPCs are SECURITY DEFINER with an empty search path; anonymous EXECUTE is false and authenticated EXECUTE is true. The review function independently checks `private.academy_staff` for the admin role, validates status, score and feedback, and records reviewer identity/time.
- Live data check: six practical labs exist and all six are published; there are currently zero learner submissions and zero instructor records. Therefore, the workflow is implemented and its database permissions/function guard were inspected, but a real instructor/learner end-to-end review has not yet been exercised.
