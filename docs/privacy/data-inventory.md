# Data inventory and privacy notes

Status: Phase 0 draft. **Not legal advice.** A qualified Indian lawyer must review this, the privacy notice and the contracts (plan 8.2, 13.1).

## 1. Role map (to be confirmed by a lawyer)

| Party | Likely role under DPDP Act 2023 / Rules 2025 | Notes |
|---|---|---|
| Real-estate business (our customer) | Data Fiduciary | Decides why lead data is processed; must give notice, obtain consent or establish another lawful basis |
| Us (when hosting) | Data Processor | Process on the customer's instructions; need a data processing agreement and sub-processor list |
| Us (when software is installed by the customer on their own server) | Likely software provider only, not a processor | Confirm with the lawyer |
| Platform Operator (us) | Processor support role | No lead access without recorded consent, time limit and audit (PLAT-01) |
| Lead / buyer / tenant (data subject) | Data Principal | Rights: access, correction, erasure, grievance, nomination |

## 2. Key dates (rechecked 22 December 2026)

| Date | What starts | Status |
|---|---|---|
| 13 November 2025 | DPDP Rules 2025 published (G.S.R. 846(E)); Rules 1, 2, 17-21 and Act commencement notification G.S.R. 843(E) | In force |
| 13 November 2026 | Rule 4 (Consent Managers) | In force |
| **13 May 2027** | Act sections 3-17 and Rules 3, 5-16, 22, 23: notice, consent, security, breach reporting, retention, data principal rights | Upcoming (**not 14 May 2027 as stated in the plan; see X1 in `docs/requirements/decisions.md`**) |
| No change notified | Press reports in 2026 suggested shortening the period; no Gazette amendment found as of 19 December 2026. MeitY Secretary restated the May 2027 deadline on 18 December 2026 | Recheck each phase |

Related obligations to assess with the lawyer:
- Breach: notify the Data Protection Board and affected persons without delay; detailed report within **72 hours** (Rule 7); assess CERT-In **6-hour** incident reporting for cyber incidents.
- Security logs kept at least **12 months** (Rule 8 / Schedule).
- Grievance redressal ceiling of **90 days**.
- Consent notice in clear language, itemised, with purpose; withdrawal must be as easy as giving consent.
- Cross-border transfer conditions; verifiable parental consent for children (not a target group, but no age data is collected for leads).
- No SMS or calling features in v1; review TRAI rules before adding them.

## 3. Data inventory

Cells: **P** = personal data, **S** = secret/credential, **B** = business data, **F** = fictional/seed. Access = roles that see it (see permission matrix). Retention default, subject to D7 and the customer's setting.

### 3.1 Leads and lead activity

| Field | Type | Purpose | Lawful basis / consent | Access | Retention |
|---|---|---|---|---|---|
| name | P | Identify and contact the prospect | Customer's notice + consent/lawful basis, recorded by customer at source | A/M/G in scope | 36 months after loss/inactivity, then erased |
| phone_raw, phone_e164, alternate phone | P | Call / WhatsApp contact; duplicate detection | Same | A/M/G in scope | Same |
| email | P | Email contact; duplicate detection | Same | A/M/G in scope | Same |
| location, property_type, budget_min/max, currency, requirement_bhk, requirement_area, purpose, possession_timeline | P (preferences) | Match requirement to property | Same | A/M/G in scope | Same |
| source_id | B | Attribution / reports | Customer's business record | A/M/G in scope | Same |
| stage_id, priority, assigned_user_id | B | Workflow and ownership | Customer's business record | A/M/G in scope | Same |
| notes, timeline, contact outcomes | P | Service history | Same | A/M/G in scope | Same |
| consent_status, consent_recorded_at/by, do_not_contact | P | Honour consent and do-not-contact | Legal obligation / customer instruction | A/M/G in scope | Same as lead; do-not-contact flag kept in suppression list after erasure (minimal, to avoid re-contact) |
| lost_reason | B | Reports | Business record | A/M/G in scope | Same |
| archived_at, created/updated timestamps, version, lead_number | B | Operations, concurrency | Legitimate business need | A/M/G in scope | Same |

### 3.2 Property, files, reports

| Data | Type | Purpose | Access | Retention |
|---|---|---|---|---|
| Property records incl. RERA number | B (RERA may reference a legal entity) | Inventory matching | A/M/G read; A/M write | While active + retention setting |
| Attachments (documents, images) | P/F | Deal documents, supporting files | A/M/G on parent record | While parent exists; deleted on erase or parent delete; storage file removed |
| Exports (CSV) | P | Customer data portability, reporting | Requester | 7 days, link 15 minutes |
| Import files and row errors | P | Onboarding | Admin | Row errors 30 days; original file removed after commit |
| Aggregate report figures | B | Dashboard | A/M/G scope | Recomputed; no personal data in dashboards after erasure |

### 3.3 User, authentication, audit data

| Field | Type | Purpose | Access | Retention |
|---|---|---|---|---|
| User name, email, phone | P | Account, sign-in, notifications | A; M own team; self | While account active + 90 days; audit references kept |
| password_hash (Argon2id), TOTP secret, recovery code hashes | S | Authentication | Nobody (system only) | Deleted on account deletion; TOTP secret cleared on revoke |
| Refresh sessions: token hash, device, user agent, IP | S/P | Session security and AUTH-08 | Self; Admin for user? (not in v1 UI) | Expired + 30 days; revoked kept for reuse detection until expiry |
| One-time tokens (invitation, reset) | S | Account onboarding / recovery | Nobody | Deleted after use/expiry + 30 days |
| Audit events: actor, action, IP, user agent, traceId, details (no PII beyond identifiers as allowed) | P/B | Security, accountability | Admin; security logs kept ≥ 12 months | Default 24 months (must be ≥ 12 months) |
| Failed sign-in / lockout counters | S/P | Brute-force defence | Internal; visible to Admin as status | Rolling window, then cleared |
| Privacy requests | P/B | DPDP rights handling | Admin | 36 months after closure |
| Application logs and metrics | B (may contain IP, user id, traceId) | Operations | Ops | 30 days; PII and secrets redacted; security logs kept separately ≥ 12 months |

### 3.4 Platform and operational data

| Data | Purpose | Access | Retention |
|---|---|---|---|
| Organisation profile, logo, settings, timezone, currency | Service configuration | Admin; self | Life of account + 90 days |
| Platform operator account and support grants | Operate the service; consented support | Platform operator; Admin sees grants in audit log | Life of account; grants kept 24 months |
| Backups (database, files, config, encrypted) | Recovery | Ops (keys held apart) | 30 daily, 12 monthly, aligned to privacy policy |
| Billing/invoice records (manual, A5) | Invoicing, tax | Founders | As required by tax law (8 years in India; confirm with accountant) |

## 4. Data-flow notes

- Collection: entered by customer's agents or imported by Admin from the customer's own spreadsheet. We do not buy or scrape lead data.
- No third-party analytics or crash SDK may receive customer data (plan 8.2). Self-host Prometheus/Grafana if needed.
- Optional SMTP and push adapters receive only the recipient address/token and a safe message, with no phone numbers in notification text (TASK-05).
- Platform operator has no normal-screen access to leads (PLAT-01).
- Development, test and staging use fictional data only; seed refuses to run in production (plan 10.1).
- On customer exit: full export in CSV/JSON, then confirmed deletion of tenant data, files and backups per agreed schedule; document in exit runbook (Phase 13).

## 5. Privacy requirements to build (mapped to phases)

| Requirement | Phase | Notes |
|---|---|---|
| Consent status and do-not-contact on lead; warn/disable call and message buttons (LEAD-12) | 3 | Already in data model |
| Privacy notice content and acceptance record for users | 2 / 9 | Login screen link; Admin settings; store listing |
| Privacy request handling: find, export, correct, erase (SET-05) | 9 | `privacy_request` table; erasure across files, exports and history |
| Retention jobs and secure disposal (SET-04, D7) | 9 | 36 months default, configurable |
| Security logs ≥ 12 months | 2 | Separate audit store/job, append-only |
| Breach runbook (detect, contain, notify Board and users, 72-hour report, CERT-In 6-hour check) | 10 | `docs/runbooks/` in Phase 10 |
| Data processing agreement, sub-processor list, privacy policy | 13 | Lawyer reviewed |
| Export on exit and deletion confirmation | 13 | Runbook + script |
| App-store account deletion request (STORE-01) | 9 | In-app request + public web link |

## 6. Open privacy questions for you (non-blocking for Phase 1)

1. D7: confirm 36 months retention default after legal review. (Default used.)
2. Which legal entity will be the Data Processor / vendor (depends on D3 company registration)?
3. Do you want a short English privacy notice drafted in Phase 9 as a working draft for the lawyer, or will the lawyer draft it from the start?
4. Will you host customer data outside India? If yes, check cross-border conditions with the lawyer.
