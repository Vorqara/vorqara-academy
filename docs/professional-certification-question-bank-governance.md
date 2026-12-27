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
- The Flock Associate 200-question seed passed structural validation: 0 duplicate prompts, 0 duplicate IDs, 0 invalid option sets, 0 invalid answer keys, 0 invalid explanations, and all review states remain draft/owner-pending/SME-pending. The Flock Professional 132-question seed has no duplicate IDs or prompts and passes structural checks for its current records. The original 47 technical items were supplemented by 13 technical questions to complete the 60-question technical domain. Architecture and scenario coverage is still incomplete; the current bank contains 36 architecture and 36 scenario questions. Newly authored items received internal first-pass review and answer-key mapping checks, but the complete bank still requires a full semantic/content audit before import. Internal AI-assisted first-pass review is not external SME validation.
- Flock Professional (VFCP) has a 132-question draft seed snapshot: 60 technical, 36 architecture and 36 scenario items. It still needs 24 architecture and 44 scenario questions to reach the approved 200-question blueprint. It is incomplete and not imported into Supabase.
- The other 16 programmes have no committed question-bank seed snapshots yet.
- No certification programme is eligible for publication.
- The admin console is available at `/admin/certifications` after administrator sign-in.


## Local bank validation utility

Run `npm run validate:certification -- <path-to-bank.json> <associate|professional|expert>` to check a bank before import. The utility checks the 200-question target, exact 60/60/80 domain composition, duplicate prompts, four distinct options, answer keys, explanations, level alignment and review-state counts. It is a structural quality gate, not a substitute for technical review, owner approval or independent SME validation.
