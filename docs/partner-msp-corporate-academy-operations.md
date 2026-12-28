# Partner, MSP and Corporate Academy Operations

## Organisation workspace
The `/organization` workspace supports three organisation kinds: channel partner, managed service provider and corporate/enterprise. Organisation owners can invite employees and appoint permitted administrators. Organisation administrators can manage learners and training assignments; auditors have read-only reporting access. Membership changes and organisation actions are recorded in the Academy audit log.

## Free team course assignment
- Organisation owners, organisation administrators and training administrators can assign published courses that are explicitly marked free.
- Administrators select one or more active organisation members and the course.
- The server validates organisation membership, course publication/free status, role and selected learner list. Assignments can be marked mandatory or optional and can carry an optional due date; these values are retained in the assignment history. Authorised organisation administrators and auditors can export learning-progress and certification-record CSV reports.
- Enrolments are created or linked to the selected organisation, and the assignment history records who assigned the course and when.
- Learner progress is visible in the organisation workspace alongside the existing course completion and certificate reports.
- Direct client reads/writes of the assignment table are denied. All operations use authenticated RPCs with internal role checks and audit events.

## Separate voucher operations
Training and exam vouchers remain separate. The existing voucher wallet supports batches, allocation, status, expiry and employee assignment. Paystack purchase/checkout remains disabled until the company's payment configuration is completed.

## Important entitlement boundary
This implementation assigns only courses already marked free in the Academy catalogue. It does not yet verify a paid Vorqara product subscription before granting product-specific partner/MSP training. Product-subscription entitlements must be connected to the central Vorqara licensing/customer portal before claiming subscription-gated automatic training access. Paid course checkout is also not enabled.

## Remaining organisation capabilities
- Automated product-subscription entitlement sync and product-scoped training access.
- Paid bulk voucher checkout and invoice/payment reconciliation after Paystack integration.
- Email delivery of invitations after branded Academy email configuration.
- XLSX reporting export and scheduled corporate learning reports (CSV export is available).
- Organisation-level learning plans with due dates and mandatory course assignments.
- Authenticated end-to-end tests with separate owner, admin, training-admin, auditor and learner accounts.


## Vorqara One product subscription integration status

Partner/MSP product-subscription-based free training is not yet enforced. The current Academy organisation assignment workflow supports published free course assignment but does not validate active product subscription status. The proposed server-to-server entitlement contract, required fields, webhook security, enforcement points and open policy decisions are documented in `docs/vorqara-one-academy-entitlement-integration-contract.md`. Integration remains blocked until the authoritative Vorqara One API and service identity are available.


## Fail-closed subscription boundary — 28 December 2026

A database guard now rejects organisation-managed course assignment for partner and MSP organisations until a verified active Vorqara One product-training entitlement can be checked. This is deliberate fail-closed behaviour: Academy must not grant subscription-funded partner/MSP training based only on an organisation profile or a client-supplied product selection.

The Academy entitlement mirror table is present with RLS and restricted direct access, but no authoritative Vorqara One event/API integration or service credential is connected and no entitlement records have been provisioned. Individual free training remains unaffected. Corporate organisation learning assignments remain available for published free courses subject to the existing organisation role and membership checks.

The source migration for this live guard is committed at supabase/migrations/20261228012306_academy_partner_msp_entitlement_fail_closed_v1.sql. This guard closes the unsafe grant path; it does not complete the subscription integration.


### Fail-closed verification

A transaction-only live database test created temporary partner and corporate organisations and rolled back all test data. It verified that:
- Partner/MSP assignable-course discovery returns an empty catalogue before One entitlement integration.
- The corporate free-course catalogue remains available.
- A partner organisation assignment attempt is rejected with the explicit Vorqara One entitlement requirement before any assignment/enrolment write.
- The test left zero temporary organisation or assignment rows.

The corresponding migration also updates both catalogue discovery and assignment RPCs, so the UI does not offer partner/MSP product courses that the server would later reject.
