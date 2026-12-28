# Certification question-bank first-pass quality corrections — 28 December 2026

Status: internal AI-assisted review notes. This is not independent SME validation or founder approval.

## What triggered this review

The cross-bank quality gate identified 26 questions for manual attention:
- 25 questions contained at least one implausible or gimmick distractor.
- One question had an unusually short, context-poor prompt.
- During manual review of the flagged items, one additional answer-key mismatch was identified.

The affected items were reviewed and revised in the feature-branch draft bank files. The revised options were made more technically plausible while preserving one best answer under the question's stated facts. One prompt was expanded into a complete scenario. One answer key was corrected.

## Item-level correction register

| Programme | Question ID | Correction |
|---|---|---|
| VBSA | vbsa-assoc-002 | Replaced wallpaper/colour distractors with plausible collection, permissions and filtering checks. |
| VBSA | vbsa-assoc-003 | Replaced irrelevant device/user attributes with plausible malware-triage evidence checks. |
| VBSA | vbsa-assoc-009 | Replaced irrelevant distractors with plausible asset-role, network-policy and firewall-correlation checks. |
| VBSA | vbsa-assoc-143 | Replaced screen-resolution distractor with plausible file-origin, reputation and quarantine checks. |
| VEICA | veica-assoc-021 | Replaced irrelevant browser/marketing distractors with plausible assignment, connector and approval checks. |
| VEICA | veica-assoc-029 | Replaced wallpaper/marketing distractors with plausible application federation and account configuration alternatives. |
| VEICA | veica-assoc-134 | Replaced irrelevant display/office distractors with plausible hybrid-directory synchronisation and schema considerations. |
| VEICA | veica-assoc-167 | Replaced irrelevant personal-account distractors with plausible account identifier, reauthentication and email verification checks. |
| VEICP | veicp-prof-140 | Replaced irrelevant language/font/device distractors with plausible partner federation and tenant mapping checks. |
| VFACA | vfaca-assoc-043 | Replaced irrelevant display/name distractors with plausible IaC module, endpoint necessity and scanner policy checks. |
| VFACA | vfaca-assoc-180 | Replaced wallpaper/package-name distractors with plausible runtime integrity, pinning and dependency provenance checks. |
| VFCA | 3cde4bf2-2ccf-40f9-869f-64f56d482099 | Replaced wallpaper/browser-tab distractors with plausible policy assignment and audit checks. |
| VFCA | df5901ab-a9a7-48e8-8b69-3ca8b47bc67d | Replaced wallpaper/tenant-change distractors with plausible containment and recovery checks. |
| VFCA | 41afae7d-2dcb-400f-bb9a-b96b53785689 | Replaced browser-history and wallpaper distractors with plausible agent inventory and deployment records. |
| VFCA | 808a01c2-3e6b-4eb1-ad30-08fa6813fff9 | Replaced irrelevant job-title/display/font distractors with plausible platform-support checks. |
| VFCA | 00000155-f10c-4a01-9a01-000000000155 | Rewrote distractors and corrected the answer key from C to B; option B is the attributable audit event described by the explanation. |
| VFCA | 00000194-f10c-4a01-9a01-000000000194 | Replaced wallpaper/tenant deletion distractors with plausible policy pause, group assignment and publication checks. |
| VFCE | vfce-exp-165 | Replaced wallpaper/billing/password distractors with plausible regional clock, policy and credential-state checks. |
| VFCE | vfce-exp-189 | Replaced dashboard-font and generic distractors with plausible model rollout, cohort and policy-threshold considerations. |
| VKPCA | vkpca-assoc-024 | Replaced wallpaper/runbook-secret/logo distractors with plausible session expiry, target and network checks. |
| VKPCA | vkpca-assoc-148 | Replaced irrelevant account/device display distractors with plausible approval, device and target-side evidence checks. |
| VKPCP | vkpcp-prof-135 | Replaced irrelevant file-size/password/screen-resolution distractors with plausible evidence correlation and provenance checks. |
| VSASCA | vsasca-assoc-001 | Replaced font/model-name distractors with plausible source citation, uncertainty and claim-traceability checks. |
| VSASCA | vsasca-assoc-146 | Expanded the short prompt into a complete analyst scenario and improved the deduplication distractors. |
| VSASCP | vsascp-pro-020 | Replaced model-temperature/font/token-count distractors with plausible cache-key, ACL invalidation and freshness checks. |
| VSASCP | vsascp-pro-024 | Replaced latency/font/citation-count distractors with plausible evaluation alternatives; claim-level grounding remains the best answer. |

## Governance state after corrections

- All questions remain draft.
- Founder/owner approval remains pending for every question.
- Independent qualified SME validation remains pending for every question.
- The internal technical-review state remains as recorded in each bank: 16 banks have internal first-pass status passed; Spark Professional and Spark Expert remain pending.
- No certification programme was published and no candidate-facing exam content was released.
- The corrected VFCA Professional seed snapshot on main is not used to replace the complete 200-question feature-branch bank.

## Limitations

This focused pass corrected the issues identified by the structural/heuristic gate and one clear answer-key mismatch. It is not a full 3,600-item semantic audit. Each item still requires independent SME review of technical correctness, distractor defensibility, explanation accuracy, product-scope fidelity, difficulty and blueprint alignment, followed by explicit founder approval.
