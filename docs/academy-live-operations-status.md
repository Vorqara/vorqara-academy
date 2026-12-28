# Academy Live administration — implementation note

**Date:** 27 December 2026  
**Branch:** `academy/expanded-ecosystem-rollout`

## Delivered in this implementation

- Staff-only Academy Live event administration at `/admin/events`.
- Create and edit webinar, live class, workshop, certification-preparation and product-demo records.
- Draft, publish, complete and cancel event states.
- Free-event capacity management.
- Meeting provider and HTTPS meeting URL fields, returned only by staff RPCs and excluded from the public event listing.
- Registration register with learner name/email, registration state and attendance timestamps.
- Staff attendance actions: attended, no-show and cancelled.
- Database-side staff authorization using the existing `private.academy_staff` admin record; client-supplied role values are not trusted.
- Event and registration changes written to the existing audit log through private-schema trigger functions.
- Paid events may be saved as drafts, but cannot be published or registered until Paystack checkout is implemented.

## Security and validation

- Admin API routes require an authenticated session and successful `academy_is_staff` check.
- Database RPCs independently check the Academy staff-admin record.
- Admin RPC execution is revoked from `anon` and granted only to `authenticated`; functions still enforce the admin check internally.
- Event fields are validated server-side and again in Postgres.
- Meeting URLs must use HTTPS and are not returned from the learner-facing public events endpoint.
- Registration capacity and duplicate-registration checks remain database-side under the event row lock.
- Audit trigger helpers are in the non-exposed `private` schema.

## Not yet delivered

- Calendar invitations and automated reminders.
- Zoom/Teams/Google Meet API provisioning.
- Paid-event checkout and refunds.
- Attendance import from meeting providers.
- Recording upload, signed playback and replay library.
- Event Q&A, feedback surveys and certificates of attendance.

## Release status

Database migrations were applied and RPC grants were checked. The GitHub changes are on the Academy feature branch. This work has not been production-deployed or end-to-end tested against a live event. Do not announce Academy Live as fully operational until the consolidated release has passed build, application and role-based QA.


## Update — 28 December 2026 (private event recording workflow)

- Added administrator-only MP4/WebM recording upload to the private `academy-instructor-content` bucket, using resumable uploads and a 250 MB limit.
- Added an admin-only database operation to attach an uploaded recording to its event. The RPC verifies administrator identity, event-specific storage path and uploaded video MIME type.
- Added learner recording catalogue and short-lived signed playback URLs. Only learners whose registration is marked `attended` can obtain playback, and only after the event status is `completed`.
- Storage policies enforce administrator upload and attendee-only playback. The attendee policy delegates to a private SECURITY DEFINER helper that checks the current authenticated user, event, exact object path, completion state and attendance status; anonymous execution is revoked.
- The administrator event list exposes only a `has_recording` boolean, not the private storage path. Public upcoming-event listings do not expose recording paths or meeting URLs.
- Database functions and storage policy grants were inspected after migration. Anonymous execution of recording RPCs/helper is false; authenticated execution is granted only where required.
- No real recording has been uploaded and no authenticated learner/admin browser end-to-end playback test has been completed. The workflow is implemented but remains unverified end-to-end.
- Live meeting provider configuration and automatic meeting-platform recording ingestion remain future integration work. This workflow is for manually uploaded recordings.

- Additional database policy test: a transaction-only synthetic event/registration confirmed access is allowed for an attended learner after event completion, denied when attendance is only registered, and denied when the event is not completed. The transaction was rolled back; the live event and registration tables remain empty.


## Live event table privilege lockdown — 28 December 2026

- A direct-grant audit found that `anon` and `authenticated` still had broad table-level privileges on `academy_live_events`. Although RLS had no write policies, direct grants included TRUNCATE and other privileges that should not be exposed.
- All direct table privileges on `academy_live_events` have now been revoked from `anon` and `authenticated`.
- Public event discovery now uses `public.academy_public_live_events()`, a SECURITY INVOKER wrapper over a private SECURITY DEFINER implementation that returns only safe upcoming published-event fields. Meeting URLs, recording paths, creator IDs and internal status fields are not returned.
- Admin CRUD/listing, learner registration and recording authorization continue through guarded SECURITY DEFINER RPCs with internal identity/role checks.
- Verified: anon/authenticated direct SELECT, INSERT, UPDATE, DELETE and TRUNCATE privileges on `academy_live_events` are false; the public RPC returns an empty array safely while no events are published; the public wrapper is SECURITY INVOKER.
