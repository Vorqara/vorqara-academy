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


## Superseding consolidated status — 28 December 2026

This section supersedes earlier point-in-time counts and readiness notes above where they conflict.

### Professional certification banks

- All 18 canonical certification bank seed files now exist on the feature branch.
- Each contains exactly 200 questions: 60 technical, 60 architecture and 80 scenario questions. Total: **3,600 draft questions**.
- Repository-wide structural validation was performed against all 18 files: 18/18 passed the structural checks, with no missing banks, invalid programme metadata, duplicate IDs/prompts, invalid option sets, invalid answer keys, short explanations, wrong difficulty, incorrect domain composition or changed draft governance state.
- Answer-key distribution is within the validator's accepted balance range for every bank.
- This is structural validation only. It does not prove every question and answer key is semantically correct, unambiguous or suitable for a high-stakes examination. Full question-by-question semantic review remains required.
- All 3,600 questions remain drafts. Owner approval and independent qualified SME validation remain pending. No questions have been imported beyond the previously recorded partial Flock Associate import (151 draft questions); no programme is published and no professional certification exam is open.
- The certification publication gate remains closed. The seed banks must not be exposed to learners or served in live exams.

### Current implementation and release boundaries

- The expanded Academy source is committed to the feature branch `academy/expanded-ecosystem-rollout`; it is not merged to `main` and is not the current production release.
- The branch currently compares as 473 commits ahead and 2 commits behind `main`. The two commits on `main` include an older, incomplete 108-question Flock Professional seed snapshot. The feature branch contains the more complete 200-question Flock Professional snapshot. This divergence must be reconciled deliberately before merge; do not overwrite the newer feature-branch bank with the stale main version.
- The latest Vercel status is a failure caused by the account's deployment-rate limit. No production deployment was made from the current feature branch. The previously successful preview deployment predates the final 18-bank completion and later documentation commits.
- The Academy CI workflow is configured to validate each certification seed bank and run the Next.js production build. A fresh CI run for the latest final-bank commit has not yet been confirmed in this status check. Do not claim the latest source passed CI until the corresponding workflow run is green.
- The feature branch must undergo the final merge-base reconciliation, current CI/build, deployment preview smoke tests and responsive/browser QA before production release.

### Remaining release gates

1. Full semantic answer-key and question-quality audit for all 3,600 draft questions.
2. Product-owner approval and independent qualified SME validation. These are separate gates; internal AI-assisted review is not external SME validation.
3. Decide whether to import reviewed/approved questions into Supabase. No bank is eligible for publication until the full 200-question bank for that programme passes all approval gates.
4. End-to-end learner/instructor/admin testing for authentication, course access, practical submissions and reviews, event registration/attendance, instructor resource upload/review/playback, organization assignments and certification exam integrity.
5. Integrate Partner/MSP product-subscription entitlements with authoritative Vorqara One APIs. Current Academy organisation course assignment supports published free courses but does not yet verify active Vorqara product subscriptions.
6. Build or connect isolated executable lab infrastructure. Current six labs are guided synthetic exercises with written reflections and admin review; they are not isolated executable sandboxes.
7. Configure a live meeting provider and verify the manual event-recording upload and attendee-only playback workflow end-to-end with a real recording. Automatic meeting-platform recording ingestion remains outstanding.
8. Configure branded email delivery and Paystack/FX checkout after the user's planned next-week setup. Payment remains disabled.
9. Complete responsive UI/browser QA, merge reconciliation and final production deployment after the Vercel daily deployment limit resets.

**Release decision: NO-GO for describing the Academy as fully production-ready or opening professional certification sales/exams. The feature branch contains a substantially expanded implementation and all 18 structurally complete draft banks, but the release gates above remain outstanding.**


### Certification review-state precision — 28 December 2026

- The 16 previously authored banks carry an internal first-pass technical-review metadata state of `passed`; this does not certify that a full independent semantic audit of every answer key has been completed.
- The newly completed Spark Professional and Spark Expert banks remain `technical_review_status=pending` pending their full technical/content review.
- All 3,600 questions remain owner-pending and independent-SME-pending. The certification engine must continue to serve no draft questions and no programme is publishable.


## Update — 28 December 2026 (Academy Live recording workflow)

- Added secure manual event recording upload for administrators (MP4/WebM, 250 MB maximum) using resumable private Storage uploads.
- Added event attachment validation and attendee-only signed playback. A learner must be marked attended and the event must be completed before a 15-minute signed playback URL can be issued.
- Added storage RLS policies for admin upload and attendee playback. The attendee policy uses a private authorization helper to avoid bypassing or being blocked by the underlying event/registration table RLS policies.
- Admin event listing exposes only whether a recording exists; storage paths remain private. Public event listings do not disclose meeting URLs or recording object paths.
- Database function privileges and storage policy definitions were verified. No anonymous execute permission is granted to the recording functions or private helper.
- The manual recording workflow has not yet been exercised with a real upload and authenticated attendee playback. Live meeting provider integration and automatic recording ingestion remain outstanding.


## Security hardening update — 28 December 2026

- The public professional certification catalogue now uses a SECURITY INVOKER wrapper. Its implementation is in the non-exposed `private` schema, preserving the published-only catalogue behavior while removing the anonymous SECURITY DEFINER API warning.
- The event recording attendee Storage policy now calls a private SECURITY DEFINER authorization helper rather than querying RLS-protected event and registration tables directly. The helper checks the authenticated user, exact event ID and object path, completed event status and attended registration.
- Verified: public catalogue wrapper is SECURITY INVOKER; private implementation is SECURITY DEFINER; anonymous and authenticated execution are granted only as required for the public wrapper/private implementation. Anonymous execution is revoked from recording helper and recording RPCs.
- Security advisor no longer reports the public anonymous SECURITY DEFINER catalogue warning. Remaining authenticated SECURITY DEFINER warnings are expected for guarded application RPCs that perform their own staff, role, tenant or user checks. Leaked-password protection remains a Supabase Auth configuration warning and is not yet enabled.

- The attendee authorization helper was exercised in a transaction-only database test: attended + completed was allowed; registered-only and non-completed cases were denied. The test transaction was rolled back and created no persistent event or registration rows.


## Live event direct-grant security fix — 28 December 2026

- A table privilege audit found excessive direct grants on `academy_live_events`, including TRUNCATE for anon/authenticated roles. RLS write policies were absent, but table-level TRUNCATE is not protected by RLS.
- All direct table privileges on `academy_live_events` have been revoked from anon and authenticated.
- The public event listing now uses a safe SECURITY INVOKER RPC wrapper backed by a private published-only implementation. It returns only public event fields and excludes meeting URLs and recording paths.
- Admin management, learner registration and recording access remain available through guarded RPCs.
- Verified: direct anon/authenticated SELECT, INSERT, UPDATE, DELETE and TRUNCATE grants are false; public RPC returns the expected empty array when there are no published upcoming events.


## Public-schema client privilege hardening — 28 December 2026

- A broader privilege audit found that client roles had inherited broad table privileges across the public schema, including TRUNCATE, TRIGGER, REFERENCES and PostgreSQL 17 MAINTAIN. RLS does not protect TRUNCATE.
- All direct INSERT/UPDATE/DELETE/TRUNCATE/REFERENCES/TRIGGER/MAINTAIN privileges have been revoked from `anon` across public tables.
- For `authenticated`, direct DML is now granted only on `profiles` (INSERT/UPDATE), `organizations` (INSERT/UPDATE) and `organization_members` (INSERT/UPDATE/DELETE), each of which has matching RLS policies. All other public-table DML is revoked.
- TRUNCATE, TRIGGER, REFERENCES and MAINTAIN are revoked from both client roles across all public tables.
- All direct sequence privileges are revoked from anon/authenticated. Default table and sequence privileges for future objects created by the `postgres` migration owner have been hardened to avoid reintroducing broad client grants.
- Verification query confirms the only remaining client DML grants are the three policy-backed tables above; no anon DML grants, no client TRUNCATE/MAINTAIN grants and no client sequence access remain.
- The seven RLS-enabled/no-policy advisor INFO findings remain intentionally locked tables. They now have no direct client DML grants; access is through guarded RPCs only.
- Security advisor result: no anonymous SECURITY DEFINER function warnings. Remaining authenticated SECURITY DEFINER warnings correspond to application RPCs with internal user/staff/tenant checks. Leaked-password protection remains the separate Auth configuration warning.


### Default privilege safeguards for future migrations — 28 December 2026

- Future tables created by the Academy migration owner (`postgres`) in the public schema now receive no default client SELECT or DML grants. Future sequences receive no anon/authenticated access.
- Future public functions created by `postgres` no longer receive default EXECUTE from anon/authenticated or PUBLIC. Each new RPC must explicitly grant only the roles it requires.
- Future functions/tables/sequences created by `postgres` in the private schema also default to owner-only access.
- A transaction-only probe confirmed a newly created private function is executable by its owner but not by anon or authenticated; the probe was rolled back.
- These default-privilege changes apply to objects created by the Academy migration owner. Supabase-managed objects owned by platform roles remain under Supabase's own privilege lifecycle.


## Latest source CI verification — 28 December 2026

- GitHub Actions Academy CI run **#147** for feature-branch head `b7c230ddfe0f1c5a286f83dfae57c8242364500e` completed successfully.
- Passed steps: dependency installation, repository-wide 18-programme certification catalogue validation, individual validation of every certification draft bank, and Next.js production build.
- The combined commit status still reports Vercel failure due the account's deployment/build-rate limit. This is a platform quota failure, not a source-build failure.
- Therefore the latest feature-branch source is CI/build-green, but there is no current preview deployment for this exact commit and no production deployment. Browser smoke tests and responsive QA remain pending until a preview can be created after the Vercel limit resets.


## Final CI verification — 28 December 2026

- GitHub Actions Academy CI run **#151** for feature-branch commit `3ba94f2f6e8189a7618b7b380ab31714d78bf308` completed successfully.
- The run passed dependency installation, full 18-programme catalogue validation, every individual bank validator and the Next.js production build.
- No source changes have been made after this commit at the time of this record.
- Vercel still reports a deployment-rate-limit failure for the feature branch. The latest source is CI-green but has not been preview-deployed or production-deployed.


## Optional foundation progress tracking update — 28 December 2026

- Added account-bound progress tracking for the four units in each published foundation pathway.
- Learners can mark a unit complete; the backend validates published pathway and unit index, records completion idempotently and writes an audit event on first completion.
- The learner page shows per-pathway completion counts and unit status. Signed-out learners can still read the content but must sign in to save progress.
- The progress table has RLS enabled and no direct client table privileges. Only authenticated guarded RPCs can read/write the current user's progress.
- Transaction-only database test verified completion, readback and idempotency; transaction rollback confirmed no persistent test progress rows.
- Foundation progress remains optional and advisory. It does not gate any course, assessment, exam or certification. No foundation certificate is issued. Browser E2E remains pending.


### Programme identity integrity check — 28 December 2026

- The live Supabase certification catalogue was queried for all 18 programme UUIDs, product names, codes and levels.
- All 18 seed snapshots now match the authoritative programme UUID, credential code, product and level exactly. Three stale/missing programme UUIDs were corrected in the Beacon Professional, Beacon Expert and Flock Expert snapshots.
- The repository-wide validator now checks the programme UUID against the canonical 18-programme mapping, and the admin JSON import flow checks the file UUID against the selected live catalogue record before importing.


## Superseding CI status — 28 December 2026

- The latest feature-branch head at this point, `71d1b96b16dd6d32091166d375158610ad2031b4`, passed GitHub Actions Academy CI run **#167**.
- The run passed dependency installation, full 18-programme catalogue validation (including canonical Supabase programme UUIDs), all individual bank validators and the Next.js production build.
- This supersedes the earlier run #151 note above.
- Vercel deployment remains blocked by the account's deployment/build-rate limit. The latest source is CI-green but still requires a new preview deployment and browser QA.


## Practical skills badges — 28 December 2026

- Added six published practical-skills badge definitions, one for each Vorqara product lab.
- A passing instructor review of a learner's practical lab submission now awards the corresponding product badge automatically. The award is idempotent and audited.
- The trigger function uses an empty search path and has no direct execute grants to anon/authenticated; it runs only through the database trigger. The admin review RPC reports whether a badge was awarded.
- The learner dashboard already displays badges and now receives these product practical-skills badges through its existing RLS-protected learner badge query.
- Badge wording explicitly distinguishes a practical-skills badge from a professional certification. It does not grant or imply an exam credential.
- A transaction-only database test confirmed a passing Flock lab review creates one practical-skills badge; the transaction was rolled back and no test badge or submission remains. Browser E2E remains pending.


### Course-completion badges — 28 December 2026

- Added 18 published course-completion badge definitions, one for every published course across the six products and three learning tracks.
- Existing course-completion trigger now uses an empty search path, awards the matching badge when an enrollment reaches completed/100%, and writes an audit event for each new award.
- The trigger function has no direct execute grants to anon/authenticated; it runs through the enrollment trigger. Learners see these badges in the existing dashboard badge section.
- Course-completion badges are learning achievements, not professional certifications. Professional exam certificates remain a separate credential type.
- A transaction-only database test confirmed a completed Flock course enrollment awards its matching badge; the transaction was rolled back and no test enrollment or badge remains.


## Consolidated status refresh — 28 December 2026 (latest source and live checks)

### Source and CI

- Latest feature-branch head inspected: `49bf258fcaa415d0b8be8f3993930b7de1b7923c`.
- GitHub Actions Academy CI run **#176** completed successfully for this head. The build job passed dependency installation, the complete 18-programme catalogue validator, every individual certification-bank validator and `npm run build`.
- This confirms the current feature-branch source compiles and the certification-bank files pass the repository's structural validator. It does not replace semantic review, SME validation, owner approval or browser/end-to-end testing.
- The combined GitHub status still reports a Vercel failure associated with the account's build/deployment rate limit.
- The latest READY preview deployment currently surfaced by Vercel is `dpl_9bExiq7oDJsFPg8HKaBzDdWRuzLe`, built from commit `1442201827396029c72434320bfd25b343981584` (foundation progress). It is **not** the latest branch head above. Therefore the latest source has no matching current preview deployment and has not received browser smoke tests.
- Production remains on the earlier deployment. No production release is claimed.

### Live Academy database snapshot

The live Academy Supabase project was queried on 28 December 2026:

| Area | Live result |
|---|---:|
| Published courses | 18 |
| Course modules | 90 |
| Lessons | 180 |
| Published practical labs | 6 |
| Published optional foundation pathways | 3 |
| Foundation units | 12 |
| Badge definitions | 24 (6 practical-skills + 18 course-completion) |
| Learner badge awards | 0 |
| Certification programmes | 18 |
| Certification questions imported into Supabase | 151 |
| Published certification programmes | 0 |
| Organisation records | 0 |
| Published Academy Live events | 0 |
| Instructor resource uploads | 0 |

The 151 live certification questions are a partial draft import, not a complete set of approved exam questions. The repository contains 18 structurally validated draft banks of 200 questions each (3,600 total). All questions remain unpublished; owner approval and independent SME validation remain pending. Full question-by-question semantic answer-key review remains outstanding.

The zero counts for organisations, live events, instructor uploads and learner badge awards mean those workflows have not yet been exercised with real production records. The database functions, guards and UI paths exist, but authenticated end-to-end verification remains outstanding.

### Source-branch reconciliation

- The feature branch is 550 commits ahead of and 2 commits behind `main`; the branches have diverged substantially.
- The current `main` snapshot of `VFCP` contains 108 questions, while the feature branch contains the complete 200-question bank with the approved 60/60/80 domain composition.
- Do not overwrite the feature-branch bank with the shorter main-branch snapshot. Reconcile the two commits deliberately and preserve the 200-question feature-branch version.
- The draft PR remains the review/release vehicle. No merge or production deployment is implied by this status update.

### Remaining release gates

1. Complete the full semantic audit of all 3,600 question prompts, options, answer keys, explanations and product-scope alignment.
2. Obtain the founder's explicit question-bank approval and independent qualified SME validation. These approvals must remain distinct and recorded.
3. Keep all certification programmes unpublished until each programme has 200 approved questions and satisfies the domain blueprint and governance rules.
4. Complete authenticated end-to-end tests for learner enrolment, lesson progress, practical submission/review/badge award, instructor application and resource upload/review/playback, event registration/attendance/recording playback, organisation assignment and certification exam integrity.
5. Complete the Vorqara One subscription-entitlement integration. Academy currently has no authoritative One API/service identity; partner/MSP product-subscription training access is not yet enforced.
6. Build and verify isolated executable practical lab infrastructure. Current labs are guided synthetic exercises, not executable sandboxes.
7. Configure and test a live meeting provider and actual recording upload/playback.
8. Configure branded Academy email and Paystack/FX checkout when the user provisions the required accounts and credentials. Payment remains disabled.
9. Complete responsive/browser QA on a preview built from the latest feature-branch head.
10. Reconcile the branch divergence without losing the complete VFCP bank, then complete the consolidated production release after the Vercel quota permits deployment.

**Release decision remains NO-GO for claiming the expanded Academy is fully production-ready, for advertising accredited certifications, or for opening paid professional examinations.** The source build is green; operational, governance, integration and release gates remain open.


## Database security and performance re-check — 28 December 2026

A fresh Supabase advisor run and targeted SQL checks were completed after the recent Academy changes.

### Security posture

- No anonymous SECURITY DEFINER function warning was reported.
- Supabase reports 68 SECURITY DEFINER functions executable by authenticated users. These are application RPCs that require elevated database privileges; a targeted catalogue scan found all 68 have a visible user/staff/organisation authorization guard pattern and a configured function search_path. This pattern scan is useful evidence but does not replace a full manual review of each function's data-access logic.
- Eight tables have RLS enabled and no direct RLS policies because their client access is intentionally RPC-only. A direct grant check returned no anon/authenticated table privileges for those eight locked tables.
- Supabase still reports leaked-password protection disabled. This remains an Auth configuration/platform-plan item and should be reviewed when the appropriate Supabase plan and Auth settings are available.

### Performance posture

- A multiple-permissive-policy warning on lesson SELECT access was removed. The preview policy now applies to anon only; authenticated learners use the existing published-course preview/enrolment policy. The resulting advisor run no longer reports multiple permissive policies.
- Remaining performance INFO findings: 56 foreign keys without covering indexes and 8 currently unused indexes. These should be reviewed against expected query volume and workload evidence; unused indexes should not be removed merely because the new Academy database has little production traffic.

### Partner/MSP fail-closed control

- A live transaction-only test verified that partner/MSP organisation course discovery returns an empty catalogue and assignment attempts are rejected before any assignment/enrolment write until authoritative Vorqara One entitlements are connected.
- The same test verified that corporate free-course discovery remains available. All temporary test records were rolled back and a follow-up query confirmed zero test organisations and assignments remain.
- The live fail-closed migration source is committed at supabase/migrations/20261228012306_academy_partner_msp_entitlement_fail_closed_v1.sql. The lesson policy optimisation is committed at supabase/migrations/20261228013322_academy_lesson_preview_policy_dedup_v1.sql.


## Cross-bank question quality gate and lint baseline — 28 December 2026

- Added `scripts/audit-certification-question-quality.mjs` and the `validate:certification:quality` npm command.
- The gate scans all 18 draft banks together, checks for globally duplicated question IDs and normalised prompts, validates question structure and explanations, and flags repeated option sets, unusually short prompts and obvious gimmick distractors for human review.
- GitHub Actions run #190 passed both the complete 18-programme catalogue validator and this cross-bank quality gate.
- The initial attempt to add the repository-wide ESLint command to the release CI exposed an existing lint backlog: 52 errors and 39 warnings across older UI files (including root-navigation anchors, explicit `any` types, unescaped text and a React effect pattern). This is separate from the production build, which is already type/build checked by `next build`.
- To avoid blocking the actual release build with a newly introduced unrelated lint gate, the ESLint step was removed from the release workflow. The existing `npm run lint` command remains available for a dedicated cleanup pass. The lint backlog is not represented as fixed.
- The cross-bank quality gate is structural and heuristic only. It does not prove technical correctness, a uniquely defensible answer, appropriate difficulty or SME acceptance. It does not change any question's review/owner/SME status.


## Final-phase implementation additions — 28 December 2026

- Added a cross-bank quality gate covering all 18 draft banks. It verifies global question-ID uniqueness, normalised prompt uniqueness, basic option/explanation integrity and flags suspicious distractors or repeated option sets for human review.
- GitHub Actions run #194 passed the 18-programme catalogue validator, cross-bank quality gate, all 18 individual bank validators and the Next.js production build for the source including the practical-lab and partner-organisation UI copy corrections.
- Added the consolidated production release runbook, covering environment variables, migration discipline, security checks, browser smoke tests, deployment sequence and rollback.
- Added the instructor and Academy Live delivery handbook, covering instructor onboarding, lesson quality, media requirements, practical review rubric, live event operation, accessibility, and training/certification separation.
- The practical-lab learner copy now accurately states that a passing instructor review awards the relevant practical-skills badge; it no longer says badges are not enabled.
- The partner/MSP organisation workspace now explains that product course assignment remains unavailable until Vorqara One verifies an active subscription entitlement.
- These additions improve release controls and operational clarity; they do not close the external integration, SME, owner-approval, browser-QA or production-deployment gates.


## Track-aligned practical lab coverage — 28 December 2026

The practical exercise catalogue has been expanded from six product exercises to **18 published labs**:
- One Sales Academy discovery simulation for each of the six products.
- One Sales Technical Academy solution-design simulation for each of the six products.
- One Technical Academy practical exercise for each of the six products.

All 18 published courses now have one linked published practical exercise. The lab catalogue API and learner UI now expose the linked course and track so learners can see whether an exercise belongs to Sales, Sales Technical or Technical learning.

The practical badge catalogue now contains 18 published practical-skill badges (one per lab) and 18 published course-completion badges. A passing instructor review awards the badge mapped to that exact lab. These are learning achievements, not professional certifications.

Live database verification on 28 December 2026 confirmed: 18/18 labs published, 18/18 linked to a course, all six products represented, 18 practical-skill badge definitions, 18 course-completion badge definitions, and zero published courses without a linked practical lab.

All 18 are synthetic, guided simulations. They do not provision isolated executable infrastructure, run arbitrary commands or connect to customer systems. A separately provisioned isolated sandbox platform remains an infrastructure workstream before executable labs can be offered.


### Practical lab database verification evidence

- New live migrations: `academy_track_aligned_sales_labs_v1`, `academy_sales_labs_badges_v1`, and `academy_link_technical_labs_to_courses_v1`.
- Live checks confirm 18 published labs, each linked to one of the 18 published courses across all six products.
- A transaction-only anonymous-role query confirmed that the public lab catalogue can read the published lab rows and safely join the related course title, track and product name.
- A transaction-only workflow test submitted a synthetic response for the Beacon Sales discovery lab, reviewed it as passed through the guarded admin RPC and confirmed the exact-lab practical badge was awarded. The transaction was rolled back; follow-up checks confirmed zero test submissions and zero test badges remain.
- GitHub Actions Academy CI run #203 passed the complete 18-programme catalogue validator, cross-bank quality gate, all 18 bank validators and Next.js production build for the updated lab API/UI source.


## Certification question quality correction pass — 28 December 2026

The cross-bank quality gate on CI run #203 reported 26 human-review warnings (25 questions with implausible/gimmick distractors and one unusually short prompt). I reviewed and revised all 26 flagged questions across the affected draft banks. During that review, I also found and corrected one answer-key mismatch in VFCA Associate question `00000155-f10c-4a01-9a01-000000000155` (correct answer is option B, not C).

The corrections are itemised in `docs/certification-question-bank-quality-corrections-2026-12-28.md`. Draft, owner-pending and SME-pending governance states were preserved. These edits are an internal focused correction pass, not a full semantic audit of all 3,600 questions and not independent SME approval.


### Post-correction certification quality gate — CI run #216

After the 26 flagged items were corrected, GitHub Actions run #216 passed:
- Complete 18-programme catalogue validation.
- Cross-bank quality audit: 18 banks, 3,600 questions, zero duplicate question IDs, zero duplicate normalised prompts, zero repeated option sets and **zero remaining heuristic quality warnings**.
- All 18 individual bank validators.
- Next.js production build.

This result means the configured structural and heuristic checks are clean. It does not replace a full expert semantic audit or independent SME review. The two Spark higher-level banks remain explicitly pending internal first-pass technical review; all 3,600 questions remain founder/owner-pending and SME-pending.


### Course-completion badge workflow verification

A transaction-only live database test completed a free enrolment for a synthetic staff test identity, marked all 10 lessons in the Flock Technical course complete through the learner RPC, and verified that the matching course-completion badge was awarded. The transaction was rolled back and a follow-up query confirmed zero test enrolments remain. Course-completion badges and practical-skill badges therefore have separate, exercised award paths in the database; neither is a professional certification.


### Final focused CI verification — run #224

Run #224 passed the newly added targeted ESLint check for the updated practical-lab and organisation workspace surfaces, the complete certification catalogue validator, cross-bank question quality gate, all 18 bank validators and the Next.js production build. The organisation workspace's initial data-loading effect was adjusted to avoid synchronous state updates from the effect body. The full repository-wide lint backlog remains separately documented and is not claimed as cleared.


## All certification draft banks imported into the live Academy review workspace — 28 December 2026

All 18 programme banks have now been imported into the dedicated Academy Supabase project through the guarded staff-admin import RPC. The previous 151 VFCA Associate draft records were preserved; only the 49 missing seed questions were imported for that programme. The remaining 17 programmes received 200 questions each.

Live database verification confirms:
- 18 certification programmes × 200 questions = **3,600 draft questions**.
- 3,600/3,600 remain `review_status=draft`.
- 16 programmes (3,200 questions) carry the recorded internal first-pass technical-review status `passed`.
- Spark Professional and Spark Expert (400 questions) remain `technical_review_status=pending`.
- 3,600/3,600 have owner approval pending.
- 3,600/3,600 have independent SME validation pending.
- 0/18 certification programmes are published.

The import RPC now preserves only the internal technical-review status and review notes supplied in the controlled seed bank. It always forces owner approval and SME validation to `pending`, keeps the review status at `draft`, and writes an audit event with the imported and internal-review counts. A transaction-only test verified this behavior before the full imports.

The live database constraint requires question prompts to contain at least 40 characters. The import RPC, question editor RPC, individual bank validator and cross-bank quality gate have been aligned to that same minimum. Spark Associate question 193 was expanded to satisfy it. This prevents an administrator from receiving a misleading validation pass followed by a database constraint failure.


### Certification bank import and prompt-validation CI — run #230

Run #230 passed after the 40-character prompt rule was aligned across the database, import RPC, question editor RPC and repository validators. The run passed targeted lint for the updated lab and organisation surfaces, the 18-programme catalogue validator, the zero-warning cross-bank quality gate, all 18 individual 200-question bank validators and the Next.js production build.

A transaction-only editor test also confirmed that editing a question resets technical, owner and SME review states to pending, as required by the governance model; the transaction was rolled back and no live review state was changed.


## All 18 certification programmes — internal first-pass review complete

The two Spark higher-level banks have completed internal AI-assisted first-pass technical review. The guarded bulk-review RPC recorded the status and audit event for all 200 questions in each bank. Their two product-scope statements were clarified as future architecture proposals rather than current Spark features.

The live database now confirms 3,600/3,600 questions internally first-pass technical-review passed, 3,600/3,600 still draft, 3,600/3,600 owner-pending, 3,600/3,600 SME-pending and zero published programmes. This does not mean the full semantic answer-key audit or independent SME validation is complete. Those remain required before owner approval and publication.
