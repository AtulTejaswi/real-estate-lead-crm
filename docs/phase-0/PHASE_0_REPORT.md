# Phase 0 report: Discovery and design

Date: 22 December 2026. Scope: Phase 0 only (plan section 12). No application code was written.
Status: **Complete, waiting for your approval** to close Phase 0 and start Phase 1.

## 1. Repository inspection (what existed before this work)

Findings:
- The folder had two files only: `AI_Agent_Master_Prompt.md` and `Real_Estate_CRM_Master_Plan.md`. It is **not** a Git repository. No application code, configuration, tests, CI, or hidden project files existed (only the tool folder `.freebuff`).
- Nothing was overwritten or deleted. Both original files stay unchanged at the root; the plan was copied exactly to `docs/MASTER_PLAN.md` as the prompt requires.

Local tools found on this computer (not code, only a readiness note for Phase 1):

| Tool | Plan needs | Found | Gap |
|---|---|---|---|
| Java | 25 LTS | 26.0.1 | Install JDK 25 LTS |
| Node / npm | 26 LTS / npm | 25.2.1 (EOL) / 11.6.2 | Install Node 26 LTS |
| Flutter / Dart | 3.50.x / 3.14 | not installed | Install Flutter 3.50.3 |
| Docker | Compose | 28.5.1 | Confirm Compose v2 |
| psql | 18 client | not installed | Install client for runbooks |
| Python | tooling | 3.12.4 with PyYAML 6.0.3 | None (used for Phase 0 checks) |
| Git repo | repo + CI | not a Git repository | `git init` in Phase 1 |

## 2. Deliverables (all created in this Phase 0)

| Path | Purpose |
|---|---|
| `docs/MASTER_PLAN.md` | Exact copy of the master plan, source of truth |
| `docs/requirements/requirements.md` | Requirements with IDs: all plan IDs, plus proposed REP-01..10, SET-01..08, PLAT-01, STORE-01 for items with no ID; traceability to phase and test gates |
| `docs/requirements/decisions.md` | D1-D7 register, Phase 0 assumptions P0-A1..A13, discrepancies X1-X6, environment gaps |
| `docs/design/erd.md` | ERD (mermaid), full table specification, constraints, composite FKs, recommended tables, indexes, retention and deletion rules |
| `docs/design/wireframes.md` | Low-fidelity wireframes for every screen in plan 7.3 (web and mobile) with loading, empty, error, offline, denied and changed states |
| `design/tokens.json` | Design tokens: neutral/primary/accent/semantic colours, 4/8 spacing, type scale 12-24, radius 6-8, 48 px touch target, breakpoints, motion |
| `design/generate_tokens.py` | Generator with no third-party dependencies; writes `design/generated/tokens.css` and `design/generated/tokens.dart` |
| `design/README.md` | Token rules and INR/date display conventions |
| `contracts/openapi.yaml` | OpenAPI 3.1 draft (v0.1.0-phase0): 80 paths, 110 operations, 132 schemas; conventions (Problem Details, paging, If-Match, Idempotency-Key, auth, cookies/CSRF, webhooks not in v1) |
| `docs/security/permission-matrix.md` | Roles, scope rules, permission codes, endpoint authorisation matrix (API and platform surface), matrix test plan |
| `docs/security/threat-model.md` | STRIDE threat model: 10 assets, trust boundaries, 40 threats with controls and planned verification |
| `docs/security/security-checklist.md` | Plan 8.1 checklist, working maps for ASVS 5.0 L2, API Security Top 10 (2023), OWASP Top 10:2025, MASVS; CI gates for Phase 1 |
| `docs/privacy/data-inventory.md` | Data inventory (purpose, consent/basis, access, retention), role map, DPDP dates, privacy build requirements, open legal questions |
| `docs/adr/0001..0005` | ADRs: 0001-0003 accepted from the plan baseline; 0004-0005 proposed and need your approval |
| `infra/scripts/validate_openapi.py` | Structure validator for the OpenAPI draft (YAML, 3.1, refs, operationIds, required fields, 401 on protected operations) |
| `README.md`, `CHANGELOG.md` | Project overview and change history |

## 3. Version and legal recheck (22 December 2026)

| Item | Plan says | Rechecked result | Action |
|---|---|---|---|
| DPDP main duties date | 14 May 2027 | **13 May 2027** (DPDP Rules 2025 Rule 1(4), G.S.R. 846(E); Act commencement G.S.R. 843(E)). Rule 4 (Consent Managers) in force 13 Nov 2026. No Gazette amendment to the 18-month period found as of 19 Dec 2026; MeitY Secretary restated May 2027 on 18 Dec 2026 | Correct the plan (proposed, ADR-0004) |
| Spring Boot | 4.2.x | 4.2.1 released 18 Dec 2026 | Matches |
| React | 19 | 19.3.1 (14 Oct 2026) | Matches |
| Vite | 8 | 8.4.5 (21 Dec 2026); supported line 8.4 | Matches |
| Node | 26 LTS | 26.15.1 LTS (17 Dec 2026), EOL Apr 2029 | Matches |
| TypeScript | 7 only if tooling supports, else 6.x | 7.1.2 exists (17 Dec 2026) | Decide and pin in Phase 1 after tooling check |
| Flutter / Dart | 3.50.x / 3.14 | Flutter 3.50.3 (10 Dec 2026) / Dart 3.14.3 (8 Dec 2026) | Matches |
| PostgreSQL 18, Java 25 LTS | Plan choice | No conflicting information found | Unchanged |
| Google Play | Personal account: closed test 12 testers, 14 continuous days; target API 36 | Confirmed (rule applies to personal accounts created after 13 Nov 2023). New: app updates must support 16 KB memory pages from 1 Feb 2027 | Add 16 KB page support in Phase 1 mobile setup |
| Apple | Xcode 26 or later; iOS 27 SDK from April 2027 | Confirmed: iOS/iPadOS apps must be built with iOS 27 SDK from April 2027 (target iOS 15+); Xcode 27.3 is available now | Plan the iOS 27 SDK in Phase 1 CI |
| MinIO | Wound down and AGPL | Confirmed: repository marked no longer maintained; ceased development 25 Apr 2026; AGPL-3.0 or commercial; community is source-only | SeaweedFS decision stands (ADR-0002) |
| SeaweedFS | Apache 2.0 | Confirmed: open-source edition Apache 2.0; enterprise edition separate commercial licence (not used) | No change |
| ClamAV | Check licence for distribution model | GPLv2; runs as a separate service | Legal review before distributing containers to customers; noted as risk |

Sources: dcomply.in/dpdp-rules/rule-1 and dpdpfoundation.org/learn/rules; dpdpr.in/deadlines; Hindustan Times (18 Dec 2026); egazette.gov.in G.S.R. 846(E); github.com/spring-projects/spring-boot releases; nodejs.org releases; vite.dev/releases; github.com/vitejs/vite releases; kernelpost.com software EOL table (React); tleapps.com changelogs (Flutter, Dart, TypeScript); support.google.com/googleplay/android-developer/answer/11926878 and /14151465; developer.android.com target-sdk; developer.apple.com/app-store/submitting and /support/xcode; github.com/minio/minio; github.com/seaweedfs/seaweedfs; seaweedfs.com/docs/faq; github.com/Cisco-Talos/clamav.
Legal items are **not legal advice** and need a lawyer (plan 8.2, 13.1).

## 4. Assumptions used in this pack (full list in `docs/requirements/decisions.md`)

- P0-A1: sign-in with organisation slug + email + password; email unique per organisation.
- P0-A3: Manager scope = own team + unassigned (D5 default); agent-created leads are assigned to the agent (D6 default).
- P0-A4: Manager export granted by default within scope, removable per role.
- P0-A6: Platform Operator in separate tables/surface; support access needs recorded consent, expiry and audit.
- P0-A9: `next_follow_up_at` is a cache of the earliest open task due time.
- D4, D7 and other plan defaults are used unless you change them. D5, D6, D7 use plan defaults.

## 5. Discrepancies in the plan (need your decision; nothing changed in the plan yet)

- X1: DPDP date 14 May 2027 -> 13 May 2027 (ADR-0004).
- X2/X3: store rules confirmed; add 16 KB page support and iOS 27 SDK to Phase 1.
- X4: saved views need POST/PATCH/DELETE endpoints (included in the OpenAPI draft; ADR-0005).
- X5: missing requirement IDs added as proposed IDs (REP-01..10, SET-01..08, PLAT-01, STORE-01).
- X6: missing tables added as proposed: `mfa_recovery_code`, `background_job`, `support_access_grant`, `app_version_policy`, `round_robin_state`, `platform_operator` (ADR-0005).
- ADR-0005 lists these and the other contract additions; approve or change them.

## 6. Questions that block the start of Phase 1 (only these)

1. **D1**: Sell as hosted (SaaS), installed per customer, or both? (Recommended: both from one codebase, start with a dedicated install per early customer.)
2. **D3**: Company or personal Google Play / Apple developer accounts? (Recommended: company; verification takes time.)
3. **D2** (needed during Phase 1, not day 1): product name, domain, app identifiers.
4. Approval of the Phase 0 pack, and of ADR-0004 and ADR-0005 (or list what you want changed).

Non-blocking decisions with defaults in use: D4 (SMTP optional; adapter with fallback), D5 (Manager sees unassigned), D6 (Agents create leads, no export), D7 (36 months retention, configurable).

## 7. Phase 0 checklist from plan section 12

| Item | State |
|---|---|
| Inspect existing repository and report it | Done (section 1) |
| Confirm D1-D7; recheck versions and legal dates | Rechecked and recorded (section 3); D1, D3, D2 need you |
| Requirements with IDs; ERD; OpenAPI draft; permission matrix; threat model; data inventory | Done |
| Wireframes for all screens; design tokens | Done |
| Interview 3-5 real agents or managers [ADDED] | **Not done: owner action.** Script for the 30-second workflow test is not written yet; I can draft interview questions on request |
| Start company registration, developer accounts, lawyer engagement | **Not done: owner action** (depends on D3 and the legal entity) |
| Exit: you approve design, API and data model | **Waiting for your approval** |

## 8. Not done in Phase 0 (by rule)

- No application, infrastructure, Compose, nginx, migration, CI or test code (Phase 1+).
- No Git repository initialised, no commit made (the folder was not a repo; say if you want one created).
- No paid services activated, no accounts created, no deploy.

## 9. Checks run (exact commands and results)

```
$ python design/generate_tokens.py
Wrote A:\Lead_Gen\design\generated\tokens.css
Wrote A:\Lead_Gen\design\generated\tokens.dart

$ python infra/scripts/validate_openapi.py
Spec: contracts\openapi.yaml (OpenAPI 3.1.0)
Paths: 80  Operations: 110  Schemas: 132  Refs checked: 154
Public operations (7): POST /auth/login, POST /auth/mfa/verify, POST /auth/refresh, POST /auth/password/forgot, POST /auth/password/reset, POST /auth/invitations/accept, GET /app-config
OK: structure checks passed
exit=0

$ cmp Real_Estate_CRM_Master_Plan.md docs/MASTER_PLAN.md
(no output: files are identical)
```

During validation, three real defects were found and fixed before the final pass: one YAML quoting error, 97 protected operations missing the 401 response, and 3 OpenAPI 3.0-style `nullable` keywords. The validator checks structure only (YAML, OpenAPI 3.1, `$ref` resolution, unique operationIds, tags, summaries, responses, 401 on protected routes). Semantic contract tests (Schemathesis, openapi diff) start in Phase 1. Code examples (Spring, React, Flutter) were not run because no application code exists.

## 10. Risks and notes for Phase 1

- The local machine needs Java 25 LTS, Node 26 LTS and Flutter 3.50 before Phase 1 checks can run locally (CI pins the same versions).
- ClamAV (GPLv2) as a separate service needs a lawyer's view before customer distribution.
- Platform operator surface (Phase 2) and account-deletion request (Phase 9) add small scope from ADR-0005.
- A single VPS remains a single point of failure; stated in the privacy/data notes and carried to Phase 10.
- Spring Modulith / ArchUnit, ASVS 5.0 chapter numbering and OWASP Top 10:2025 wording must be confirmed against the official final documents in Phase 1.

## 11. Recommendation

Approve the Phase 0 pack and ADRs 0004 and 0005, and answer D1, D3 (and D2 if you can). Then I start Phase 1 (Foundations) with a requirement list in scope, file plan, vertical slices and the Phase 1 tests named in the plan.
