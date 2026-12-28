# Vorqara Academy — instructor and live-delivery handbook

Status: operating standard for future approved instructors and Academy administrators.

## 1. Purpose and learning principles

Vorqara Academy serves individual learners, enterprise teams, channel partners and MSPs. It is not limited to technical training. The Academy includes Sales, Sales Technical, Technical, Partner, MSP and Corporate learning experiences.

Every course should:
- State its intended audience, level, expected prior knowledge and measurable outcomes.
- Start with the relevant foundation concepts. Foundation pathways are optional and advisory; never block enrolment or assessment based on them.
- Use product capabilities that are in the approved product baseline. Do not teach or promise unreleased features as existing functionality.
- Combine explanation with a realistic decision, scenario or practical exercise where appropriate.
- Separate learning completion, practical-skill badges and professional certification.
- Use inclusive language, accessible documents and captions/transcripts for recorded media.

## 2. Instructor eligibility and onboarding

An instructor application should include:
- Verified identity and professional contact details.
- Biography and relevant experience.
- Product/domain expertise and intended teaching track.
- Relevant qualifications, certifications or practical evidence.
- Conflict-of-interest and confidentiality acknowledgement.

Academy administrators approve or suspend instructor access. Approval is not automatic merely because an application was submitted. Instructors must use only their own approved account and must not share upload links or credentials.

## 3. Lesson delivery standard

A recorded or live lesson should follow this sequence:
1. Session title, audience and learning outcomes.
2. Context: why the topic matters in enterprise environments.
3. Core concepts and product mapping.
4. Demonstration or worked example using synthetic/non-customer data.
5. Common mistakes, operational risks and secure practices.
6. Short recap and knowledge check.
7. Further reading and next learning step.

Recommended recorded lesson length is 8–20 minutes per concept. Longer architecture walkthroughs may be split into chapters. Avoid reading slide text verbatim.

## 4. Recording and resource standards

Supported instructor resources in the current private Storage workflow:
- MP4 and WebM video.
- PDF.
- PowerPoint (.pptx).
- Word (.docx).
- WebVTT captions (.vtt).
- Plain-text transcripts and supporting notes.

Current upload maximum: 250 MB per file. Keep video and supporting materials in the private Academy instructor-content bucket. An upload is a draft until an Academy administrator reviews and approves it. Approved resources must be assigned to the correct course lesson before learners can access them.

Every video should include:
- Clear spoken audio and readable on-screen text.
- A descriptive title and short summary.
- A transcript and captions where possible.
- No customer secrets, real credentials, private personal data or customer production screenshots unless there is explicit written permission and appropriate redaction.
- A version/date and product version context where relevant.

The current workflow supports manual uploads and review. It does not automatically record a live meeting or ingest recordings from a meeting provider.

## 5. Practical exercise review rubric

A practical reflection should be reviewed against the exercise's stated outcomes. Reviewers should consider:
- Problem understanding and scope.
- Correct interpretation of the supplied synthetic evidence.
- Technical accuracy and reasoning.
- Security, privacy and operational risk awareness.
- Quality of recommended actions and prioritisation.
- Evidence, assumptions and limitations.
- Clear communication and traceable rationale.

Possible review outcomes:
- **Reviewed:** feedback is provided; this does not award a practical badge.
- **Passed:** the learner has demonstrated the exercise outcomes; the matching product practical-skills badge is awarded.
- **Needs revision:** feedback identifies the work required before a further review.

A practical badge is an achievement marker, not a professional certification. Do not award a pass solely because a learner submitted text. Feedback should be specific and constructive.

## 6. Academy Live event operations

Academy administrators should:
1. Define event type, audience, learning outcomes, date/time and capacity.
2. Confirm instructor, moderator and meeting host.
3. Decide whether the event is free or paid. Paid event registration remains disabled until Paystack checkout is configured and tested.
4. Publish the event only after logistics and access are verified.
5. Monitor registrations and communicate joining details through approved channels.
6. Mark attendance accurately after the event.
7. Upload the approved MP4/WebM recording through the admin recording workflow.
8. Complete the event before releasing the recording.
9. Verify playback as an attended learner account.

Meeting URLs and recording paths must remain private. Only learners with verified attendance for a completed event receive the time-limited recording link. A public event listing must never expose the meeting URL or object path.

## 7. Live webinar accessibility and quality

- Provide a short event description, agenda and speaker biography.
- Provide captions or a transcript for recordings.
- Use readable slides and explain diagrams verbally.
- Provide a way to ask questions without exposing private information.
- Do not include customer confidential information in recordings.
- Obtain speaker permission before recording and publish a clear recording notice.
- Review the final recording for accidental disclosure before upload.

## 8. Course and instructor quality assurance

Before approving a new or updated lesson:
- Confirm product and feature accuracy against the current product baseline.
- Confirm the learning outcome is measurable.
- Check that the content is appropriate for the track and level.
- Validate any commands, code, architecture diagrams or configuration examples in a safe non-production environment.
- Confirm practical exercises use synthetic data and do not target real systems.
- Check accessibility, captions, spelling and links.
- Record reviewer, date, version and required corrections.

## 9. Separation of training and professional certification

- Individual learning is free and account-bound.
- Partner/MSP product training is intended to be included with active subscribed products, but access remains fail-closed until Vorqara One entitlements are connected.
- Course completion produces a learning badge only.
- A passing instructor-reviewed practical exercise produces a practical-skills badge only.
- Professional certification requires a separate paid exam entitlement and a controlled examination.
- Associate and Professional each include one attempt per purchase. Expert includes two attempts per purchase.
- The professional certification question bank must meet the approved blueprint and governance requirements before publication.
- No instructor may promise accredited certification until accreditation has formally been granted for the relevant scheme and scope.

## 10. Incident handling

Immediately notify Academy administration if:
- An upload contains credentials, customer data or other sensitive information.
- A recording exposes a private meeting link or learner information.
- An instructor account appears compromised.
- A learner reports an incorrect or misleading course statement.
- A practical exercise appears to request action on a real production system.
- A certification question or answer key may have been exposed.

Administrators should restrict access, preserve relevant audit evidence, correct or remove the affected content, and document the resolution. Do not silently overwrite examination material or certification records.


## Practical lab catalogue mapping

Each of the 18 published courses has one linked practical exercise:
- Six Sales Academy discovery simulations.
- Six Sales Technical Academy solution-design simulations.
- Six Technical Academy guided exercises.

The exercise catalogue displays the linked course and learning track. A passing instructor review awards the badge mapped to that exact exercise. Practical badges and course-completion badges remain distinct from professional certification.

All current exercises are synthetic guided simulations. They are not executable sandboxes and do not connect to customer systems. Executable labs require a separately provisioned isolated environment with learner separation, reset, quotas, audit and teardown.
