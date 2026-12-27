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

- **80–100%:** `exemption_eligible` — learner demonstrates readiness to bypass the related foundation pathway.
- **60–79%:** `recommended` — learner has a baseline but should review the pathway.
- **Below 60%:** `foundation_required` — complete the foundation learning before progressing.

The result is stored against the authenticated learner. A readiness result is not a course-completion badge or professional certification.

## Security

- Assessment question and attempt tables have RLS enabled and direct table privileges revoked from `anon` and `authenticated`.
- Learner-facing API uses narrowly scoped authenticated RPCs.
- Answer keys are never returned by the start function.
- Submission checks ownership, expiry, exact assigned question set and option ranges before grading.

## Important limitation

The assessment records exemption eligibility, but automatic prerequisite bypass has not yet been wired into course enrolment or course prerequisite rules. Foundation pathways remain optional until the prerequisite mapping and learner progression rules are completed and tested. The assessment has not yet undergone a full authenticated end-to-end browser test.


## Learner assessment history

An authenticated learner can retrieve up to 50 completed readiness attempts through `GET /api/academy/foundations/assessment`. The history RPC returns only the learner's own path title, score, outcome and timestamps. It does not expose question IDs, submitted answers, answer keys or explanations. The Foundations page displays this account-bound history and refreshes it after a successful submission.

The history function is SECURITY DEFINER only to read the protected attempts table; it requires `auth.uid()`, fixes its search path, filters strictly to the caller, returns a limited safe projection, and has EXECUTE revoked from `PUBLIC` and `anon`.