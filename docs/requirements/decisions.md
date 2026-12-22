# Decisions register (D1 to D7) and Phase 0 proposals

Status: updated 23 December 2026 after the owner approved the Phase 2 plan decisions.
D1 to D4 are settled. D5 to D7 are open and use the plan's recommended default until the owner decides.
ADRs 0004 and 0005 are Accepted; their changes are recorded in `docs/MASTER_PLAN.md` (revision 1.1).

## 1. Blocking decisions

| # | Decision | Decision / default in use | State |
|---|---|---|---|
| D1 | Sell as hosted (SaaS), installed per customer, or both? | **Both from one codebase; start with a dedicated install per early customer.** Compose stack per customer; the org-scoped design keeps the SaaS path open (plan 10, 13.2) | **Decided 22 Dec 2026** |
| D3 | Company or personal developer accounts for Google Play and Apple? | **Company.** Verification takes time; owner action to start D-U-N-S and store verification | **Decided 22 Dec 2026** |
| D2 | Product name, domain, app identifiers | **Placeholder identifiers until the owner confirms a product name.** Phase 1 uses `com.example.crm_mobile` (mobile application ID), `crm-api` (backend artifact), `crm-web` (web package), `crm_api` (Dart client) and neutral "CRM" labels. Placeholders must not be used for a store release; confirm D2 before Phase 12 | **Decided 22 Dec 2026** |
| D4 | SMTP server for email? | **No SMTP server for now.** Build the email adapter (`EmailSender`) with a no-op adapter. AUTH-03 and AUTH-04 return the single-use link once to the Admin, who shares it out of band. The SMTP adapter stays behind the same interface and is turned on when a server is available | **Decided 23 Dec 2026** |
| D5 | Can a Manager see unassigned leads? | Yes: Manager scope = own team + unassigned | Default in use (Phase 3) |
| D6 | Can Agents create leads, and export them? | Create yes, export no; agent-created leads are auto-assigned to the creating agent | Default in use (Phase 3) |
| D7 | Retention period for lost and inactive leads | Configurable, default 36 months; confirm with a lawyer | Default in use (Phase 9) |

## 2. Non-blocking assumptions made in Phase 0 (change any that are wrong)

| # | Assumption | Where it shows up | Reason |
|---|---|---|---|
| P0-A1 | Sign-in uses **organisation slug + email + password**. Email is unique per organisation, not globally | `contracts/openapi.yaml` (`/auth/login`), data model `user_account` | Plan 5 says "email unique per the chosen login scope". Per-organisation email keeps one person able to have accounts in two businesses and fits both SaaS and installed deployments |
| P0-A2 | The sign-in response never reveals whether the slug or the email is wrong (same error, same timing class) | AUTH-04, security checklist | Avoids account and tenant enumeration |
| P0-A3 | A Manager's scope is: leads assigned to members of the Manager's own team **plus** unassigned leads (D5). Leads assigned to users with no team are not in any Manager's scope; Admin still sees all | Permission matrix, tenant tests | Team is the only grouping in the model |
| P0-A4 | Manager export is granted by default (`lead.export`) within scope, and can be removed per role | Permission matrix | Plan 3: "Export in scope if granted" |
| P0-A5 | Round-robin assignment is opt-in per organisation (setting), keyed by source or global; it skips inactive users and users outside the target team | LEAD-09 | Plan says "optional round-robin" |
| P0-A6 | Platform Operator accounts live in separate tables, not in `user_account`, so tenant RLS policies have no nullable-tenant hole. Every support access needs a recorded consent, an expiry, and an audit event | PLAT-01, data model | Plan 3 rule on Platform Operator |
| P0-A7 | "First logged contact" (REP-08) = the earliest activity of type CONTACT (call, WhatsApp, meeting, email) on the lead | REP-08 | Plan wording |
| P0-A8 | "Tasks completed on time" (REP-09) = completed at or before `due_at`; "tasks due" = tasks whose `due_at` falls in the period, excluding cancelled | REP-09 | Plan wording |
| P0-A9 | `next_follow_up_at` on a lead is a maintained cache of the earliest open task due time. The task table is the authority | LEAD-01, TASK-04 | List and dashboard need fast reads |
| P0-A10 | Attachments upload through the API (multipart, size limit), are scanned before download is allowed, and are served only through short-lived pre-signed URLs | FILE-01, FILE-02 | Simpler than direct-to-storage uploads; one permission point |
| P0-A11 | Lost reason is required only when the organisation turns on the setting (default ON for the seeded "Lost" stage), enforced in the API | PIPE-05 | Plan says "configurable required reason" |
| P0-A12 | Contact consent states: UNKNOWN, CONSENTED, REFUSED, WITHDRAWN. Do-not-contact is a separate boolean. Both are logged on change | LEAD-12 | Plan wording |
| P0-A13 | CSV export download is a short-lived pre-signed link (15 minutes); the job record keeps the filters, row count and audit trail | LEAD-07 | Plan says download link expires |

## 3. Discrepancies found in the plan at Phase 0

All were approved on 22 December 2026 (ADRs 0004 and 0005).

| # | Where | Plan said | Verified fact (22 Dec 2026) | Result |
|---|---|---|---|---|
| X1 | 8.2 | Main DPDP duties apply from **14 May 2027** | Gazette G.S.R. 843(E) and DPDP Rules 2025 Rule 1(4): **13 May 2027** (18 months after 13 Nov 2025). No change notified as of 19 Dec 2026. MeitY Secretary restated the May 2027 deadline on 18 Dec 2026 | **Corrected in `docs/MASTER_PLAN.md` 8.2 (ADR-0004 Accepted)** |
| X2 | 13.3 | "Builds currently need Xcode 26 or later; from April 2027 the iOS 27 SDK is required" | Still true, and Xcode 27.3 (iOS 27.3 SDK) is already available. From April 2027 uploads need the iOS 27 SDK, target iOS 15+ | **Accepted: use Xcode 26+/iOS 27 SDK in release builds (Phase 10/12); not testable on the Windows dev machine or Linux CI** |
| X3 | 13.3 | "Target Android 16 (API 36) or higher; recheck" | Confirmed: from 31 Aug 2026 new apps and updates must target API 36. New rule: 16 KB page-size support for app updates from 1 Feb 2027 | **Accepted: Android platform folder targets API 36; check 16 KB page size in the first device build** |
| X4 | 6 | Saved filters are only `GET /saved-views`, but LEAD-10 needs users to create and keep saved views | — | **Accepted (ADR-0005): POST/PATCH/DELETE `/saved-views` in the OpenAPI contract** |
| X5 | 4.8, 4.7, 3 | No requirement IDs for reports, product essentials, platform operator, store account deletion | — | **Accepted (ADR-0005): REP-01..10, SET-01..08, PLAT-01, STORE-01 in `requirements.md`** |
| X6 | 5 | Lists `org_setting`, `mfa_credential` but no table for MFA recovery codes, background jobs, support access grants, or app version policy | — | **Accepted (ADR-0005): `mfa_recovery_code`, `background_job`, `support_access_grant`, `app_version_policy`, `round_robin_state`, `platform_operator` in `docs/design/erd.md`** |

## 4. Phase 2 security defaults (approved 23 December 2026)

These values are used in slices S2 to S6. Each one is a configuration property with these defaults, so it can change without code edits.

| Setting | Default |
|---|---|
| Password length (AUTH-05) | 12 to 128 characters (the API contract allows up to 1024); no composition rules; no forced periodic change; common-password blocklist on; optional breach-list check off until enabled |
| Invitation link lifetime (AUTH-03) | 7 days, single use |
| Password reset link lifetime (AUTH-04, admin-issued and self-service) | 1 hour, single use |
| MFA challenge lifetime (AUTH-07) | 5 minutes, single use |
| Access token lifetime | 10 minutes (as in plan 2.3) |
| Refresh session lifetime | 30 days, rotated on each use; reuse revokes the session family |
| Lockout (AUTH-06) | 5 failed attempts start a 30-second lock; the lock doubles on each further failure up to a 15-minute cap; counters clear after 60 quiet minutes; account and IP counters are separate; lockout is never permanent |
| MFA recovery codes (AUTH-07) | 10 single-use codes |

## 5. Phase 2 scope (decided 23 December 2026)

- **PLAT-01 (platform operator surface) moves to Phase 3.** It goes with the first lead data. The `platform_operator` and `support_access_grant` tables, the `/platform/v1` routes, the OpenAPI contract addition and the platform console are Phase 3 work.
- Phase 2 is limited to AUTH-01 to AUTH-09, the audit log base and the 26 existing API routes (8 auth, 6 session, 11 users and teams, 1 audit).
- Phase 2 does not change `contracts/openapi.yaml` or the generated clients.
- The `crm_platform` database login stays reserved with no table grants; Phase 2 does not use it.

## 6. Environment notes (updated after Phase 1)

| Tool | Plan needs | On this computer | Phase 1 handling |
|---|---|---|---|
| Java | 25 LTS | 26.0.1 installed | Backend compiled with `--release 25` on JDK 26; CI uses Temurin 25. Install JDK 25 locally for exact parity |
| Node / npm | 26 LTS / npm | 25.2.1 (EOL line) / 11.6.2 | Web checks run on Node 25 locally (EBADENGINE warning from one jsdom dependency); CI uses Node 26.15.1 |
| Flutter / Dart | 3.50.x / 3.14 | not installed on the system | Verified with a temporary Flutter 3.50.4 / Dart 3.14.4 download; install Flutter 3.50.4 for local device work |
| Maven | wrapper in repo | not installed on the system | Wrapper `backend/mvnw` (Maven 3.9.16) generated; verified with a temporary Maven 3.9.16 |
| Docker | Compose on Linux | Docker 28.5.1 with Compose v2.40.3 (Docker Desktop) | Docker Desktop started on 23 Dec 2026: images built, stack started and checked end to end, Flyway migration test passed (see `docs/phase-1/PHASE_1_REPORT.md` section 7) |
| Git | repo + CI | Folder was not a Git repository | `git init -b main` and first commit done in Phase 1; remote, push and branch protection are owner actions |
| GitHub repo | CI + branch protection | Not connected yet | CI workflow in `.github/workflows/ci.yml`; branch protection steps in `docs/runbooks/ci-and-branch-protection.md` |
