# Foundation readiness assessments — implementation note

**Date:** 27 December 2026  
**Branch:** `academy/expanded-ecosystem-rollout`

## Included pathways

- Cybersecurity Foundations
- Networking & Infrastructure Foundations
- Enterprise Technology & Business Foundations

Each pathway now has a separate 10-question assessment bank. Questions are selected randomly for each attempt. The learner receives question text, four answer options and competency labels only; answer keys and rationales remain server-side.

## Attempt rules

- Authenticated Academy learner required.
- Ten randomly selected questions per attempt.
- Twenty-minute server-side expiry.
- One submitted result per attempt; a submitted or expired attempt cannot be replayed.
- All ten answers required.
- Server validates that answer keys belong to the attempt and that option indexes are valid.
- Server grades against stored answer keys and records the score and outcome.

## Outcome bands

- **80–100%:** `exemption_eligible` — learner demonstrates strong existing knowledge; foundation review is optional.
- **60–79%:** `recommended` — learner may benefit from reviewing the pathway.
- **Below 60%:** `foundation_required` — recommend the foundation pathway as additional preparation; it is not a requirement.

The result is stored against the authenticated learner. It is advisory only and is used to recommend optional learning. It does not restrict enrolment, lesson access, course assessments, examination eligibility or certification checkout. A readiness result is not a course-completion badge or professional certification.

## Security

- Assessment question and attempt tables have RLS enabled and direct table privileges revoked from `anon` and `authenticated`.
- Learner-facing API uses narrowly scoped authenticated RPCs.
- Answer keys are never returned by the start function.
- Submission checks ownership, expiry, exact assigned question set and option ranges before grading.

## Important limitation

Foundation pathways are optional learning resources. Their content is authored as four units per pathway, with lesson explanations, learning outcomes and a practical activity in each unit. The units are currently presented as expandable learning material; per-unit completion tracking, learner bookmarks and foundation-course certificates are not implemented. Readiness results remain advisory and do not control access. The assessment has not yet undergone a full authenticated end-to-end browser test.


## Learner assessment history

An authenticated learner can retrieve up to 50 completed readiness attempts through `GET /api/academy/foundations/assessment`. The history RPC returns only the learner's own path title, score, outcome and timestamps. It does not expose question IDs, submitted answers, answer keys or explanations. The Foundations page displays this account-bound history and refreshes it after a successful submission.

The history function is SECURITY DEFINER only to read the protected attempts table; it requires `auth.uid()`, fixes its search path, filters strictly to the caller, returns a limited safe projection, and has EXECUTE revoked from `PUBLIC` and `anon`.

## Course-specific foundation mapping

Published product courses are now mapped to two relevant foundation pathways:
- Sales: Cybersecurity Foundations, followed by Enterprise Technology & Business Foundations.
- Sales Technical: Cybersecurity Foundations, followed by Networking & Infrastructure Foundations.
- Technical: Cybersecurity Foundations, followed by Networking & Infrastructure Foundations.

The mapping is stored in `academy_course_foundation_requirements`. Learners can retrieve their own latest assessment outcome for each mapped pathway through the authenticated `academy_course_foundation_readiness` RPC and `GET /api/academy/courses/foundation-readiness?course_id=...`. The response distinguishes `not_assessed`, `recommended`, `foundation_required`, and `exemption_eligible`.

This is an optional readiness/advisory layer and must remain non-blocking. Each foundation pathway now contains four authored learning units. Each unit includes an overview, learning outcomes, three explanatory lesson sections and a practical activity. Content is stored in `academy_foundation_paths.modules` and versioned in `supabase/seed/academy-foundation-content-v1.json`; the learner page renders each unit as expandable content. Per-unit progress tracking, bookmarks and foundation-specific certificates are not implemented. Product-course enrolment, lesson access, course assessments, professional certification eligibility and checkout must remain available regardless of foundation completion or assessment score. Future progress tracking may improve recommendations, but must not introduce prerequisite enforcement.


## Optional foundation unit progress tracking — 28 December 2026

- Learners can now mark each of the four authored units in a published foundation pathway complete.
- Progress is account-bound and stored per learner/pathway/unit. Completion is idempotent and creates an audit event only on the first completion.
- The progress API returns only the signed-in learner's completed unit indexes and counts. Direct client table access is revoked; authenticated users can call only the guarded progress RPCs.
- The Foundation page shows completed-unit counts and per-unit completion status. Signed-out learners can still read the optional foundation content but must sign in to save progress.
- Progress is advisory only. It does not block enrolment, lessons, course assessments, certification or any other Academy feature. Foundation pathways remain optional.
- A transaction-only database test verified completion, readback and idempotency; the transaction was rolled back and the live progress table remains empty.
- No foundation completion certificate is issued. A real authenticated browser test remains pending.
