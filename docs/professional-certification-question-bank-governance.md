# Professional certification question-bank governance

## Review workflow

Each question has three independent approval gates:

1. **Technical review** — checks whether the question is technically correct, unambiguous, aligned to the product feature baseline and appropriate for the certification level.
2. **Owner approval** — records the product owner's acceptance of the question and its answer key.
3. **Independent SME validation** — records the qualified external/independent reviewer and a report, ticket or evidence reference.

A question becomes exam-eligible only when all three gates are approved. An internal AI-assisted review is not independent SME validation. The review console does not fabricate SME names or mark this gate complete.

Editing a question resets all three review gates and returns it to draft. All imports enter as drafts with pending reviews. Review and edit actions are audited.

## Bulk import rules

- Admin-only authenticated RPC.
- 1–200 questions per import.
- Target programme must be unpublished.
- Each question must have a 20–2,000 character prompt, four distinct options, one A–D answer key, a 20–3,000 character explanation, one of the three blueprint domains, and difficulty matching the target certification level.
- Duplicate prompts are rejected within the batch and against the existing programme bank.
- Failed validation rejects the whole batch; partial inserts are not retained.
- Imported questions are always drafts.

## Programme publication gate

A programme can be published only when:
- It uses the approved standard: 100 questions per sitting, 80 minutes, 80% pass mark and 730-day credential validity.
- It has at least 200 questions that passed technical review, owner approval and recorded independent SME validation.
- The approved bank meets the blueprint: at least 30% technical/implementation, 30% architecture/design and 40% scenario analysis/troubleshooting.
- Every approved question has four options, a valid answer key and a sufficiently detailed explanation.

## Source control

The current 200-question Flock Associate draft bank snapshot and its review-state metadata are committed at `supabase/seed/certification/vfca-associate-draft-bank-v1.json`. The seed artifact is a versioned source-of-truth snapshot; it does not publish the programme or make questions available to candidates.

## Current state

- 18 professional certification programmes exist; all are unpublished.
- Supabase currently contains 151 Flock Associate draft questions; 0 are approved for exam use, and all 151 remain owner-pending and SME-pending.
- The committed GitHub seed snapshot contains 200 questions (60 technical, 60 architecture, 80 scenario). The additional 49 questions are not yet imported into Supabase.
- The Flock Associate 200-question seed passed structural validation: 0 duplicate prompts, 0 duplicate IDs, 0 invalid option sets, 0 invalid answer keys, 0 invalid explanations, and all review states remain draft/owner-pending/SME-pending. The Flock Professional (VFCP) draft bank contains 200 questions with the approved 60 technical / 60 architecture / 80 scenario composition. Structural validation found no duplicate IDs or prompts, invalid option sets, invalid answer keys, short explanations, wrong-level items or review-state violations. Answer-key positions are distributed A51/B50/C50/D49. The Flock Expert (VFCE) draft bank also contains 200 questions with the approved 60/60/80 composition and balanced answer positions A50/B50/C50/D50. Both remain internal drafts requiring full semantic review, owner approval and independent qualified SME validation; neither has been imported for live examinations.
- Flock Professional (VFCP) has a complete 200-question draft seed snapshot (60 technical, 60 architecture, 80 scenario). It has not been imported into Supabase and is not eligible for exam publication until full technical/content review, owner approval and independent SME validation are completed.
- The Flock Expert (VFCE) draft snapshot is committed at `supabase/seed/certification/vfce-expert-draft-bank-v1.json` (200 questions; 60 technical, 60 architecture, 80 scenario). The remaining 15 programmes still require committed question-bank seed snapshots.
- No certification programme is eligible for publication. Only the Flock Associate bank is partially imported in Supabase (151 of 200 draft questions); the Flock Professional and Expert banks are committed to the feature branch but not imported.
- The admin console is available at `/admin/certifications` after administrator sign-in.


## Local bank validation utility

Run `npm run validate:certification -- <path-to-bank.json> <associate|professional|expert>` to check a bank before import. The utility checks the 200-question target, exact 60/60/80 domain composition, duplicate prompts, four distinct options, answer keys, explanations, level alignment and review-state counts. It is a structural quality gate, not a substitute for technical review, owner approval or independent SME validation.


## Vorqara Entry Associate (VEICA) draft bank — 27 December 2026

The Entry Associate seed snapshot now contains 200 draft questions: 60 technical, 60 architecture and 80 scenario-based. Structural checks found unique IDs and prompts, four distinct options per question, valid answer-key labels, explanations meeting the minimum length and the expected Associate difficulty/review-state fields. Answer-key positions are balanced at A50/B50/C50/D50. The bank is a draft artefact only: it has not been imported into Supabase, no owner approvals or independent qualified SME validations have been recorded, and it is not eligible for examination publication. A full semantic review of every answer-key mapping and question quality remains a required gate.


## Consolidated bank inventory — 28 December 2026

- The canonical programme catalogue contains 18 programmes: six products multiplied by Associate, Professional and Expert.
- Eighteen canonical draft-bank snapshots are now present on the feature branch, each with 200 questions and the 60 technical / 60 architecture / 80 scenario composition (3,600 draft questions total).
- All 18 files cover all three levels for Beacon, Entry, Flock, Forge, Keybox and Spark.
- All 18 canonical programme snapshots are now present.
- The Spark Associate bank was completed in this workstream: 200 total, 60 technical, 60 architecture and 80 scenario questions. The final assembled file has unique IDs and prompts, four distinct options per question, valid A–D keys, explanations of at least 20 characters, and a balanced A50/B50/C50/D50 answer-key distribution.
- The Beacon Expert snapshot's programme code and filename were corrected to the canonical catalogue code VBSE (vbse-expert-draft-bank-v1.json). The former VBCE code/file was not a valid catalogue programme identifier.
- Entry Associate, Entry Professional and Flock Expert bank metadata were corrected to reflect that their 200-question snapshots are structurally complete; this does not mean their questions have passed semantic review.
- All 16 banks remain draft artefacts. No new owner approvals or independent SME validations have been recorded. Structural validation does not prove that every answer key is technically correct or that the question is unambiguous.
- The live Supabase question table remains a separate import state. A complete GitHub seed file is not automatically imported into Supabase, and no certification programme is eligible for publication until all three review gates are satisfied for at least 200 questions.

### Repository-wide validation

A new npm run validate:certification:all command checks all 18 canonical programme filenames, programme codes, products, levels, question counts, domain composition, duplicate IDs/prompts, options, answer keys, explanations and draft governance state. It is intentionally expected to fail while either Spark Professional or Spark Expert bank is missing. The validator is a structural gate only; it does not perform semantic answer-key verification or independent SME review.


## Spark Professional draft bank — 28 December 2026

- The Spark Professional (VSASCP) snapshot at `supabase/seed/certification/vsascp-professional-draft-bank-v1.json` now contains 200 draft questions: 60 technical, 60 architecture and 80 scenario.
- Structural validation of the assembled snapshot passed: 200 unique IDs, 200 unique prompts, four distinct options per question, valid A–D answer keys, explanations meeting the minimum length, Professional difficulty and draft/owner-pending/SME-pending governance state. Answer-key positions are A51/B51/C50/D48.
- The bank has not been imported into Supabase, owner-approved, independently validated by a qualified SME or published for examination. Structural checks do not establish semantic correctness of every answer key; full-bank content review remains required.
- The only missing canonical snapshot is Vorqara Spark Expert (VSASCE). The repository-wide validator is expected to fail until that final bank is completed.



## Final 18-bank structural validation — 28 December 2026

- The Spark Professional (VSASCP) and Spark Expert (VSASCE) snapshots are now complete at 200 questions each, with 60 technical, 60 architecture and 80 scenario questions.
- Repository-wide validation was run against all 18 canonical seed files on the feature branch. Result: **18 of 18 structurally complete; 3,600 draft questions; zero structural errors**.
- Checks included programme code/product/level, 200-question count, unique IDs and prompts, four distinct non-empty options, A–D answer keys, explanation minimum length, exact domain composition, level alignment, answer-key distribution and draft/owner-pending/SME-pending governance state.
- Every question in the two newly completed Spark banks remains a draft. The Spark Professional answer-key distribution is A51/B51/C50/D48; Spark Expert is A51/B51/C51/D47. Both are within the validator's accepted balance range.
- No new questions were imported into Supabase. No owner approval, independent qualified SME validation or programme publication has been recorded. Structural validation does not replace a full semantic review of every question and answer-key mapping.
- The repository-wide validator's passing result is an internal structural check performed against the committed feature-branch file contents. The npm script still needs to be run in CI or a local build environment as a separate reproducibility check.


### Technical-review metadata clarification — 28 December 2026

- Sixteen previously authored bank snapshots carry `technical_review_status=passed` as an internal first-pass status. This is not product-owner approval, independent SME validation or a substitute for the full semantic answer-key audit.
- The newly completed Spark Professional (VSASCP) and Spark Expert (VSASCE) snapshots deliberately retain `technical_review_status=pending`. Their structural validation passed, but their full technical/content review has not yet been completed.
- Across all 3,600 questions, owner approval and independent qualified SME validation remain pending. No bank is publishable.


### Programme identity integrity check — 28 December 2026

- The live Supabase certification catalogue was queried for all 18 programme UUIDs, product names, codes and levels.
- All 18 seed snapshots now match the authoritative programme UUID, credential code, product and level exactly. Three stale/missing programme UUIDs were corrected in the Beacon Professional, Beacon Expert and Flock Expert snapshots.
- The repository-wide validator now checks the programme UUID against the canonical 18-programme mapping, and the admin JSON import flow checks the file UUID against the selected live catalogue record before importing.


## Independent SME qualification and evidence standard — 28 December 2026

This section supersedes earlier point-in-time bank inventory statements above where they conflict with the consolidated 18-bank inventory and current live database snapshot.

### Reviewer eligibility

An independent SME reviewer must demonstrate relevant competence for the product domain and certification level being reviewed. Evidence may include a combination of:

- Recent hands-on engineering, architecture, implementation, consulting, incident-response or operational responsibility in the relevant security domain.
- Relevant professional certifications, formal education or recognised specialist training.
- Verifiable professional history, publications, conference material, technical work or other evidence that supports the reviewer's claimed expertise.
- Familiarity with the technical standards, protocols, architectures and operational practices covered by the bank.

A specific commercial certification is not mandatory if equivalent practical expertise is demonstrated. A reviewer must not be assigned outside their demonstrated subject-matter competence. Expert-level architecture banks should be reviewed by people with appropriate enterprise architecture and design experience, not solely entry-level operational experience.

### Independence and conflict-of-interest controls

Before review begins, each reviewer must:
- Declare current and recent employment, consulting, financial, commercial or personal relationships that could affect impartiality.
- Disclose whether they authored, edited or previously approved any of the questions under review.
- Confirm confidentiality and secure handling of unreleased examination content.
- Agree not to share, reproduce, retain or use candidate-facing exam content outside the authorised review.
- Recuse themselves from any item or programme where a material conflict cannot be managed.

A reviewer must not independently validate their own authored question. If a reviewer helped author a bank, another qualified reviewer must validate those items.

### Required review scope

SME validation is an item-level review, not a superficial sample check. For every question proposed for publication, the reviewer should assess:

1. Technical correctness of the keyed answer.
2. Whether the keyed answer is the single best defensible answer under the stated facts.
3. Whether any distractor could also reasonably be correct.
4. Whether the explanation accurately supports the answer and explains relevant trade-offs.
5. Product-scope fidelity and whether the question assumes an unreleased capability.
6. Appropriate Associate, Professional or Expert difficulty.
7. Realism and sufficiency of scenario facts.
8. Security, safety, legal and operational implications.
9. Duplication or excessive overlap with other items.
10. Alignment with the approved programme blueprint and competency objective.

The reviewer must record one of: approved, rejected, or revision required. Rejected or revised questions must be corrected and re-reviewed before approval. An approved question must have a recorded reviewer identity and evidence reference.

### Reviewer record and evidence

For each reviewer, retain:
- Full name and professional contact details.
- Relevant qualifications and experience summary.
- Evidence supporting the assigned product/domain/level scope.
- Conflict-of-interest declaration and confidentiality acknowledgement.
- Products, levels and item ranges reviewed.
- Review date and review method.
- Per-question decision or a traceable item-level report.
- Review notes, required corrections and re-review outcomes.
- Final signed report or controlled evidence reference.

The Academy's existing SME reviewer name, SME review reference and review-status fields are intended to link the item record to this evidence. The reviewer identity and evidence reference must not be invented or populated by an automated assistant.

### Practical reviewer coverage model

Vorqara does not need 18 separate reviewers. A smaller panel may cover multiple programmes where each person's documented expertise supports the assignment. Coverage must span all six product domains and all three certification levels. Reviewers may divide banks by product, domain or question range, but the item-level record must identify who reviewed each question.

### Current status — 28 December 2026

- The feature branch contains 18 complete draft banks of 200 questions each (3,600 total), structurally validated by CI.
- Sixteen banks carry internal first-pass technical-review metadata of 'passed'; Spark Professional and Spark Expert remain technical-review pending.
- The internal metadata is not a completed independent semantic answer-key audit.
- All 3,600 questions remain owner-pending and independent-SME-pending.
- Live Supabase contains 151 imported draft questions across the certification question table; zero programmes are published and zero questions are approved for live examination.
- No independent reviewer has been appointed or recorded. No SME approval is claimed.


## Live draft-bank import status — 28 December 2026

All 18 programme banks are now imported into the live Academy review workspace: 200 questions per programme, 3,600 total. The 151 pre-existing VFCA Associate records were retained and the 49 missing questions were added.

The database currently records 3,200 questions as internally first-pass technically reviewed and 400 Spark Professional/Expert questions as technical-review pending. All 3,600 remain draft, owner approval pending and independent SME validation pending. All 18 programmes remain unpublished.

The guarded import RPC preserves internal technical-review metadata from the controlled seed files but unconditionally resets/keeps owner and SME approvals pending. The prompt minimum is 40 characters, aligned across the database constraint, import/editor RPCs and repository validators.


## Superseding status update — 28 December 2026

The two Spark higher-level banks have now completed the same internal AI-assisted first-pass technical review as the other 16 programmes. A guarded bulk technical-review RPC recorded the result for 200 questions in each programme, with an audit event for each bank. The 400 Spark questions were reviewed against the approved Spark product baseline, including answer-key logic, distractor plausibility, explanations and product-scope framing. Two statements were clarified as future architecture proposals rather than existing product capabilities.

Current live state:
- 18 programmes × 200 questions = 3,600 questions.
- 3,600/3,600 have internal first-pass technical-review status passed.
- 3,600/3,600 remain draft.
- 3,600/3,600 remain owner approval pending.
- 3,600/3,600 remain independent SME validation pending.
- 0/18 programmes are published.

This is an internal AI-assisted first-pass review, not independent SME approval and not accreditation. A separate full semantic answer-key audit across the entire 3,600-question set remains a release gate, as do founder approval and independent qualified SME validation.
