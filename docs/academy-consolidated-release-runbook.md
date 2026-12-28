# Vorqara Academy — consolidated release runbook

Last reviewed: 28 December 2026  
Target application: `academy.vorqara.com`  
GitHub repository: `Vorqara/vorqara-academy`  
Release branch: `academy/expanded-ecosystem-rollout`

## Release posture

The expanded Academy implementation is on the release branch and its source CI is being verified. Do not promote to production until:
- The release branch is reconciled with `main` without losing the full 200-question VFCP draft bank.
- The latest preview is built from the exact release commit and passes browser, responsive and authenticated workflow checks.
- No unapproved question bank or professional certification programme is published.
- The owner has approved the production release.
- Any external credentials needed for the intended release scope are provisioned and tested.

The Academy can be released with payments disabled and partner/MSP subscription-based course assignment fail-closed, if the owner explicitly approves that limited operating scope. Do not imply those integrations are available.

## Required environment configuration

The application currently expects:
- `NEXT_PUBLIC_SUPABASE_URL` — dedicated Academy Supabase project URL.
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` — Supabase publishable key only.

Never place the Supabase service-role or secret key in a `NEXT_PUBLIC_*` variable or browser bundle.

Before production:
1. Confirm the Vercel project points to the intended Academy repository and release branch.
2. Confirm production, preview and development environment variables are set to the dedicated Academy project.
3. Confirm the custom domain `academy.vorqara.com` is attached and DNS is verified.
4. Confirm Supabase Auth redirect URLs include the exact Academy production and preview origins.
5. Confirm Storage bucket `academy-instructor-content` remains private, with the expected 250 MB limit and restricted MIME types.
6. Confirm Paystack and email variables remain absent/disabled until their provider setup and secrets are deliberately completed.

## Database migration discipline

- The dedicated Supabase project is `bcztzprvaxtdgmgvowrs`.
- Every committed migration must correspond to the intended live schema state.
- Before production promotion, compare repository migration files with the live migration history. Resolve any mismatch rather than replaying an already-applied migration blindly.
- Re-run Supabase security and performance advisors.
- Confirm RLS is enabled on exposed public tables and that RPC-only tables have no direct client grants.
- Do not weaken policies to make a test pass.
- Preserve the fail-closed partner/MSP entitlement rule until Vorqara One provides authoritative, authenticated entitlement data.

## Required pre-release checks

### Build and source
- Complete 18-programme catalogue validation.
- Cross-bank certification question quality gate.
- All 18 individual 200-question bank validators.
- Next.js production build.
- Latest source commit recorded in release notes.

### Security and data
- Supabase security advisor reviewed.
- Public table and function grants reviewed.
- Tenant and learner ownership boundaries verified.
- Exam answer keys remain server-only.
- Certificate verification exposes only safe public metadata.
- Instructor resources and event recordings remain in private Storage.
- Event recordings are available only to learners with verified attendance after the event is completed.
- Partner/MSP course assignment remains blocked until One entitlements are verified.

### Browser and workflow smoke tests
- Register, sign in, refresh session, sign out.
- Individual free-course enrolment.
- Preview lesson visibility for signed-out users.
- Enrolled learner lesson access and progress persistence.
- Optional foundation assessment and unit progress (must never gate course access).
- Practical lab reflection submission, instructor review and badge award.
- Instructor application, admin approval, resource upload, admin review, lesson assignment and learner playback/download.
- Academy Live public event listing, registration, attendance, recording upload and attendee playback.
- Organisation creation, invitations, roster management, removal and corporate course assignment.
- Partner/MSP training catalogue remains empty until valid One entitlement is provisioned.
- Certification exam start/submit, timing, question randomisation, attempt allowance, grading, expiry and certificate verification — only in a controlled test programme with non-production entitlements.
- Responsive checks at mobile, tablet and desktop widths.

## Deployment sequence

1. Confirm the exact release commit and green GitHub Actions CI.
2. Reconcile the two main-branch commits; preserve the full 200-question VFCP draft bank.
3. Confirm PR review and owner approval.
4. Wait for Vercel deployment quota to permit a new deployment; do not change billing without approval.
5. Create a preview deployment from the exact release commit.
6. Complete the smoke-test matrix and capture results.
7. Promote that verified deployment to production.
8. Confirm `academy.vorqara.com` resolves to the production deployment.
9. Re-run core smoke tests against production.
10. Monitor Vercel runtime errors, Supabase Auth, database and Storage logs.

## Rollback

- Keep the prior production deployment available for immediate rollback.
- Prefer Vercel rollback to the last known-good deployment for application regressions.
- Database changes must be backward-compatible during rollout. Do not run destructive down-migrations automatically.
- If a migration causes a data or security issue, disable affected application paths, preserve evidence and use a reviewed corrective migration.
- Never restore a database snapshot over live learner records without explicit owner approval and a verified recovery plan.

## Release boundaries and external dependencies

These are deliberately not marked complete until the relevant external actions occur:
- Branded email: configure the existing Resend account and verify DNS/domain sender setup.
- Payments: configure Paystack, signed webhook verification, idempotency, reconciliation and NGN exchange quote/expiry rules. Keep payments disabled until tested.
- Vorqara One: provide the authoritative entitlement API/event contract, service identity and signing/rotation mechanism.
- Live sessions: configure the meeting provider and test real meeting and recording lifecycle.
- Executable labs: provision an isolated sandbox platform with per-learner isolation, quotas, reset, audit and teardown.
- Accreditation: obtain independent qualified SME validation, owner approval and later engage an accreditation body. Do not claim ISO/IEC 17024 accreditation before it is granted.

## Final release declaration

A green source build is necessary but not sufficient for a production-ready Academy. The release owner must sign off the exact scope, evidence, unresolved dependencies and public claims before promotion.
