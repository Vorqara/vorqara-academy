# Professional certification examination engine

## Scope

This is the paid, separate professional certification examination system. It does not reuse the free course knowledge-check engine.

## Examination controls

- A programme must be published and have at least 200 questions in approved/published review states before an attempt can start.
- Each sitting randomly selects 100 questions from the approved bank.
- The programme's configured duration is 80 minutes and pass mark is 80%.
- Candidate payloads contain question prompts, four options, domain and difficulty only. Answer keys and explanations are never returned by the start RPC.
- Grading is performed in PostgreSQL against the server-side answer key.
- Attempt ownership, assigned question IDs, answer option values and server-side deadline are validated on submission.
- Only one active attempt per learner/programme is allowed.
- Associate and Professional entitlements include one attempt. Expert includes two. Attempts are consumed when an examination starts; an expired attempt counts against the purchased allowance.
- A passing result issues a distinct professional certification credential with a two-year validity period.
- Passing an Expert examination on the first attempt exhausts the entitlement; the unused second attempt is not refundable.
- Failed Expert attempt one leaves the second included attempt available. After the included attempts are consumed, a new paid entitlement is required.

## Data protection

- Certification certificates are stored separately from legacy course certificates.
- The certificate table has RLS enabled, no direct anon or authenticated table privileges, and an explicit deny policy.
- Start and submit RPCs require auth.uid() and run with a fixed empty search path.
- The public verification RPC returns only credential number, programme, product, level, issue date, expiry and status. It does not expose learner email, answer keys, examination answers or entitlement/payment data.
- Learner entitlements are exposed only through a signed-in RPC scoped to the caller.
- The public catalogue RPC returns published programmes only.

## Current release state

- The 18 certification programmes remain unpublished.
- Flock Associate currently has 51 draft questions and zero approved questions; the other 17 programmes have no questions.
- No programme currently meets the 200-approved-question release gate.
- Paystack checkout and NGN FX quoting remain deferred. No production purchase flow is enabled.
- The backend engine, secure start/submit API routes, examination page, catalogue/entitlement APIs and credential verification integration have been added.
- Full authenticated browser testing is still outstanding because there is no published programme, qualifying bank or active learner entitlement in the current environment.
- Internal AI review is not independent SME validation. Owner approval and qualified human SME review remain required before questions are approved or programmes are published.