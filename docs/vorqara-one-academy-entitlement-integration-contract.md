# Vorqara One ↔ Academy subscription entitlement integration

Status: integration contract proposal; implementation is blocked until the authoritative Vorqara One API and service identity are available.

Last reviewed: 28 December 2026

## Purpose

Partner/MSP product training is free when the organisation has an active subscription to the relevant Vorqara product. Individual learner training remains free and is not dependent on a product subscription. Paid professional certification examinations remain a separate purchase and entitlement.

Academy must not become the source of truth for product subscriptions. Vorqara One owns organisations, product subscriptions, licensing, deployment entitlements and commercial status. Academy consumes a narrowly scoped entitlement view.

## Current integration boundary

The Academy database currently has no authoritative product subscription/licensing service or subscription entitlement table. The `vorqara-platform` repository currently contains platform architecture documentation, but the expected executable backend package and OpenAPI specification are not present at the reviewed paths. No live One API contract or service credential is therefore available to connect.

Until that service exists:
- Academy organisation assignments can assign published free courses to organisation members.
- The current assignment path does not prove that the organisation has an active subscription to the course's product.
- The product-subscription condition must not be described as implemented or enforced.

## Proposed server-to-server contract

The exact URL and field names must be approved by the Vorqara One platform owner before implementation. Suggested capabilities:

### Entitlement lookup

`GET /v1/organizations/{organization_id}/product-entitlements?product_code={product_code}`

Expected response fields:
- `organization_id`
- `product_code`
- `subscription_id`
- `entitlement_id`
- `status` — active, trialing, grace, suspended, expired or cancelled
- `valid_from`, `valid_until`
- `licensed_quantity` or relevant subscription scope
- `training_entitlement` — whether product training is included
- `updated_at`, `version`

Academy must use the authoritative organisation identifier from the trusted server-side mapping. It must not trust a client-supplied organization ID or product code as proof of entitlement.

### Signed lifecycle events

Proposed event types:
- `product_entitlement.activated`
- `product_entitlement.renewed`
- `product_entitlement.grace_started`
- `product_entitlement.suspended`
- `product_entitlement.expired`
- `product_entitlement.cancelled`
- `product_entitlement.updated`

Each event should include a unique event ID, organisation ID, product code, entitlement/subscription ID, effective timestamp, status, version and event creation timestamp.

Webhook security requirements:
- HMAC-SHA-256 signature over the exact raw request body.
- Timestamp header and narrow replay window.
- Constant-time signature comparison.
- Unique event ID and idempotent processing.
- Reject stale or out-of-order versions.
- Secret rotation support.
- Audit every accepted and rejected event.
- No payment-card data or unnecessary billing PII in Academy payloads.

## Academy enforcement points

1. Resolve the Academy organisation to its trusted Vorqara One organisation ID.
2. Resolve each product-specific course to its canonical Vorqara product code.
3. Before partner/MSP assignment, verify an active training entitlement for that product.
4. Before a learner accesses partner/MSP-funded product training, verify that the learner remains a member of the entitled organisation and that the entitlement remains valid under the agreed grace policy.
5. Keep individual free-course enrolment independent of One subscription state.
6. Keep certification examination entitlements and payments independent from training entitlements.
7. Record the entitlement source, version, decision timestamp and outcome in the Academy audit trail.

## Decisions required from the One platform owner

- Canonical organisation ID and organisation-linking lifecycle.
- Product code registry shared between One and Academy.
- Whether trial and grace subscriptions include free Academy training.
- Whether access to an already-started course continues after suspension or expiry.
- Seat/quantity rules: whether all organisation employees are eligible or a limited number of training seats apply.
- Cache TTL and maximum webhook staleness.
- Outage behavior for new assignments versus existing learner access.
- Support and reconciliation process for missed or out-of-order events.

## Security and privacy constraints

- Never store payment credentials in Academy.
- Store only minimal entitlement metadata and event provenance.
- Do not accept client-side entitlement claims.
- Do not grant access solely because an organisation selected a product in its profile.
- Enforce tenant membership and product entitlement on the server.
- Apply idempotency and replay protection to all lifecycle events.
- Audit access grants, denials, suspension and expiry.

## Release gate

Partner/MSP subscription-based free training remains a release gate until the authoritative One API contract is approved, the service-to-service identity is provisioned, the entitlement mirror/webhook is implemented, and authenticated end-to-end tests prove activation, renewal, suspension, expiry, replay rejection and tenant isolation.


## Fail-closed implementation update — 28 December 2026

- Academy now has an RLS-protected academy_learning_entitlements mirror table with minimal user/organisation/product/course scope, source, status, effective dates and source reference.
- Direct client writes are not granted. Authenticated users can read only entitlements associated with themselves or their organisation membership; privileged server-side service operations are required to provision entitlement records.
- The organisation course-assignment RPC now rejects partner/MSP organisation assignments until the authoritative Vorqara One product-training entitlement integration is connected. This prevents accidental free access from being granted based only on a partner/MSP organisation profile.
- Individual free training is unchanged. Corporate organisation course assignment remains available under the existing role/membership checks.
- No One API, service identity, webhook signing secret or active entitlement record is connected yet. This is a fail-closed safety control, not a completed integration. Partner/MSP subscription-based training remains unavailable until One's canonical contract and service credentials are provisioned and end-to-end tests pass.
- Source migration: supabase/migrations/20261228012306_academy_partner_msp_entitlement_fail_closed_v1.sql.


### Fail-closed test evidence

A transaction-only live database test verified that partner/MSP organisation course discovery returns an empty catalogue and assignment attempts are rejected before writes when no authoritative One entitlement integration exists. Corporate free-course assignment discovery remains available. All test organisations and assignment rows were rolled back; no test data remains.
