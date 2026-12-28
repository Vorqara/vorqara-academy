# Academy curriculum content audit — 27 December 2026

## Scope and method

This is a read-only inventory and content-length audit of the active Academy Supabase project (`vorqara-academy`). It confirms database records and lesson-body presence; it is not a pedagogical SME review, learner end-to-end test, or proof that every lesson renders correctly in a browser.

## Verified published curriculum inventory

The database currently contains 18 published product courses: one Sales, one Sales Technical, and one Technical course for each of the six products.

| Track | Courses | Modules | Lessons | Minimum lesson body | Average lesson body | Maximum lesson body |
|---|---:|---:|---:|---:|---:|---:|
| Sales | 6 | 30 | 60 | 1,932 chars | 2,445 chars | 2,801 chars |
| Sales Technical | 6 | 30 | 60 | 1,963 chars | 2,459 chars | 2,818 chars |
| Technical | 6 | 30 | 60 | 1,915 chars | 2,407 chars | 2,743 chars |
| **Total** | **18** | **90** | **180** | **1,915 chars** | **2,437 chars** | **2,818 chars** |

Every product/track combination has five modules and ten lessons. No published lesson in this audit had a body shorter than 300 characters.

## Interpretation

- The product learning catalogue is not merely a list of course titles: the database has 90 modules and 180 authored lesson bodies.
- Sales, Sales Technical and Technical are separate tracks, not interchangeable certification credentials.
- The audit supports the presence of substantive authored lesson text. It does not establish that examples are fully aligned with the final shipped implementation of each product.
- Product owners and qualified instructors should review lesson accuracy against the release feature baseline before representing the courses as final product certification preparation.
- Foundation pathways remain optional and advisory; no course access or exam readiness is blocked by foundation assessment outcomes.

## Other verified programme counts

- Optional foundation pathways: 3 published.
- Professional certification programmes: 18 configured, 0 published.
- Professional certification questions: 151 draft records in Supabase; 0 approved for candidate examination use.
- Flock Associate GitHub seed snapshot: 200/200 questions (60 technical, 60 architecture, 80 scenario); 49 additional items are committed but not yet imported into Supabase.
- All 200 seed questions remain owner-pending and independent-SME-pending; internal AI-assisted first-pass review and structural validation are complete. The seed snapshot is not yet the live database bank.

## QA still required

1. Authenticated learner browser walkthrough for registration, free enrolment, lesson progress and course completion.
2. Check lesson rendering, headings, lists, code blocks, links, accessibility and mobile layouts.
3. Instructor review of product claims, lab instructions and terminology against current product scope.
4. Verify the learner's completed-course/badge experience and organisation-assigned training experience.
5. Do not enable paid certification examinations until each bank has at least 200 fully approved questions and the publication gate passes.

## Data source

Read-only aggregate queries against `public.courses`, `public.course_modules`, `public.lessons`, `public.academy_foundation_paths`, `public.academy_certification_programs` and `public.academy_certification_questions` in project `bcztzprvaxtdgmgvowrs`, 27 December 2026.
