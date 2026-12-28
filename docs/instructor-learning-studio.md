# Instructor Learning Studio

## Scope
The Instructor Learning Studio is the controlled content-contribution workspace for approved Vorqara Academy instructors. It accepts recorded lessons, supporting materials, slide decks, transcripts and WebVTT captions. The learner-facing course catalogue is not automatically changed by an upload.

## Security and storage
- Files are held in the private Supabase Storage bucket `academy-instructor-content`.
- Bucket upload limit is 250 MiB; accepted MIME types are MP4, WebM, PDF, PPTX, DOCX, VTT and plain text.
- Object keys are namespaced under the authenticated instructor's user ID and a generated UUID.
- Storage upload permission is checked against an approved and published instructor record; file reads are limited to the approved uploader or Academy staff.
- The application issues short-lived signed upload URLs after authenticating the user. Signed upload tokens are bearer credentials and must not be logged or shared.
- Resource metadata is stored separately with a draft/submitted/approved/rejected/archived lifecycle. Uploaded resources remain unpublished until an administrator reviews them.
- Admin review, resource creation and status changes are audited.

## Workflows
1. Applicant applies at `/instructor`.
2. Academy staff approve the instructor through the existing instructor review workflow.
3. Approved instructor opens `/instructor/studio`, uploads a resource, and registers its metadata.
4. New uploads are drafts. The instructor can see their own resource list and explicitly submit a draft or rejected item for review.
5. Academy staff review resources at `/admin/instructor-resources`, preview/download using a five-minute signed URL, and approve, reject or return to draft with feedback.

## Current limitations / next steps
- Approval makes a resource eligible for Academy content use; it does not yet attach it to a course lesson or publish it to learners.
- Approved resources can now be assigned to a course lesson by Academy staff. Enrolled learners receive short-lived signed access to approved lesson attachments; MP4/WebM recordings render in the lesson player and other materials open as resources. Caption/transcript rendering and live-session recording ingestion remain follow-on work.
- The browser uploader uses Supabase TUS resumable uploads in 6 MiB chunks with visible progress. A failed transfer currently requires starting a fresh upload; persisted resume/retry after page reload is a follow-on improvement.
- No real instructor recordings have been uploaded or reviewed in the current environment. Authenticated end-to-end browser QA is still required.
