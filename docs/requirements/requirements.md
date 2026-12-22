# Requirements register

Status: Phase 0 draft for approval. Source: `docs/MASTER_PLAN.md` (v1.0, 22 Dec 2026), section 4 and section 6.
IDs below the line are taken from the plan and are binding. IDs marked **[PROPOSED]** cover plan items that have no ID (section 4.7 reports, section 4.8 product essentials, platform operator, app-store account deletion). They need your approval before Phase 1.

Legend: **Phase** = first phase where the item is delivered (plan section 12). **Test** = the gate named in plan section 9.

## 1. Proposed additions (IDs that the plan does not define)

| ID | Requirement | Source in plan | Phase |
|---|---|---|---|
| REP-01 | Dashboard: active leads (not archived, stage category OPEN, as of now) | 4.7 | 8 |
| REP-02 | Dashboard: new leads created in period; imported leads shown separately | 4.7 | 8 |
| REP-03 | Dashboard: due today (open tasks due today, org timezone) | 4.7 | 8 |
| REP-04 | Dashboard: overdue (open tasks with due time before now) | 4.7 | 8 |
| REP-05 | Dashboard: site visits in period, split by outcome | 4.7 | 8 |
| REP-06 | Dashboard: conversions and lost (latest move into WON/LOST inside period and still there) | 4.7 | 8 |
| REP-07 | Dashboard: conversion rate (cohort of leads created in period, share now WON) | 4.7 | 8 |
| REP-08 | Dashboard: first response time (median time from creation to first logged contact) | 4.7 | 8 |
| REP-09 | Dashboard: follow-up discipline (tasks completed on time / tasks due) | 4.7 | 8 |
| REP-10 | Reports: charts by source, by stage, monthly lead trend, conversion trend, agent performance; every number opens the matching lead list and counts are equal; table alternative for each chart | 4.7, 8.3 | 8 |
| SET-01 | Business profile and logo | 4.8 | 9 |
| SET-02 | Organisation timezone and currency settings | 4.8 | 9 |
| SET-03 | Configuration lists: sources, property types, lost reasons, tags | 4.8, 6 | 3 |
| SET-04 | Retention settings (default 36 months for lost and inactive leads, D7) | 4.8 | 9 |
| SET-05 | Privacy request handling: find, export, correct, erase a person's data | 4.8 | 9 |
| SET-06 | In-app help | 4.8 | 9 |
| SET-07 | App version and minimum-supported-version check | 4.8 | 9 |
| SET-08 | Support contact | 4.8 | 9 |
| PLAT-01 | Platform Operator can create and suspend businesses, but cannot read lead data through normal screens; support access is consented, time-limited and logged | 3 (rules) | 3 |
| STORE-01 | In-app account deletion/deactivation request plus a public web link (Google Play and Apple requirement) | 13.3 | 9 |

## 2. Authentication and users (AUTH), section 4.1

| ID | Requirement (short) | Phase | Primary tests |
|---|---|---|---|
| AUTH-01 | Sign in, sign out, sign out of all devices; revoked sessions fail on next request | 2 | authz, integration, token reuse, e2e journey 7 |
| AUTH-02 | First admin created by one-time command; no default password; fresh install has no usable account | 2 | integration (fresh install) |
| AUTH-03 | Invitation and activation by single-use expiring link | 2 | integration (reuse, expiry), e2e journey 1 |
| AUTH-04 | Password reset by email if SMTP set, else admin one-time link; same response for known and unknown accounts | 2 | integration (enumeration) |
| AUTH-05 | NIST SP 800-63B password rules: length-based, breached/common blocked, no forced rotation | 2 | unit (blocklist), integration |
| AUTH-06 | Throttling and temporary lockout by account and IP; cannot lock a user out permanently | 2 | load/security, integration |
| AUTH-07 | TOTP MFA with recovery codes; required for Admin | 2 | integration, e2e journey 1 |
| AUTH-08 | List and revoke own devices/sessions | 2 | integration |
| AUTH-09 | Deactivate user and bulk-reassign leads and tasks; no open lead stays with inactive user | 2 | integration, e2e journey 5, 7 |

## 3. Leads (LEAD), section 4.2

| ID | Requirement (short) | Phase | Primary tests |
|---|---|---|---|
| LEAD-01 | Create/view/edit all brief fields; server validates every field | 3 | unit validation, integration, e2e journey 2 |
| LEAD-02 | Alternate phone, requirement details (BHK, area, purpose, possession), tags; optional | 3 | unit, integration |
| LEAD-03 | Archive and restore; restricted permanent delete; delete audited without keeping personal data | 3 | integration, authz, privacy erasure |
| LEAD-04 | Search by name/phone/email/number; sort; page; filter by stage, source, location, agent, priority, date; < 500 ms p95 at 200,000 leads | 3 | perf k6, integration, query plans |
| LEAD-05 | Duplicate warning on normalised phone/email; user decides; never silent merge; no details leaked outside scope | 3 | integration, tenant isolation, e2e journey 2 |
| LEAD-06 | CSV import: upload, map, validate, preview duplicates, confirm, result and error file; 50,000 rows as background job; bad rows do not corrupt good rows | 7 | integration (50k rows, encodings, restart), e2e journey 6 |
| LEAD-07 | Export respecting filters and scope; formula injection neutralised; audited; link expires | 7 | integration, security, tenant isolation |
| LEAD-08 | Bulk assign, stage change, tag; each record permission-checked and logged | 7 | integration, authz |
| LEAD-09 | Manual assignment plus optional round-robin; skips inactive users | 3 | unit, integration |
| LEAD-10 | Saved filters incl. "No next follow-up" and "Untouched for N days"; per user | 7 | integration |
| LEAD-11 | Tap to call or open WhatsApp, then prompt to log outcome; nothing logged unless confirmed; no call-log permission | 3 | mobile widget, mobile e2e |
| LEAD-12 | Record contact consent and do-not-contact; call/message buttons warn or are disabled | 3 | unit, integration, mobile widget |
| LEAD-13 | Merge confirmed duplicates (Admin/Manager), field by field; history from both kept; audited | 7 | integration, authz |

## 4. Pipeline (PIPE), section 4.3

| ID | Requirement (short) | Phase | Primary tests |
|---|---|---|---|
| PIPE-01 | Default stages seeded per business: New, Contacted, Interested, Follow-up Required, Site Visit Scheduled, Site Visit Completed, Negotiation, Converted, Lost | 4 | migration/integration |
| PIPE-02 | Admin renames, reorders, enables, disables, adds; stage holding leads needs target before disabling | 4 | integration, unit |
| PIPE-03 | Fixed category per stage: OPEN, WON, LOST | 4 | unit, integration |
| PIPE-04 | Every stage change recorded with actor, time, from, to; history cannot be edited | 4 | integration (immutability) |
| PIPE-05 | Configurable required reason for Lost; reason list; API enforces | 4 | integration, unit |
| PIPE-06 | Reopen WON/LOST needs Manager or Admin and a reason; audited | 4 | authz, integration |
| PIPE-07 | Kanban board on web with keyboard-accessible "Move to" | 4 | web component, a11y, e2e |

## 5. Follow-ups and visits (TASK, VISIT), section 4.4

| ID | Requirement (short) | Phase | Primary tests |
|---|---|---|---|
| TASK-01 | Create with due time, assignee, type, notes; past due time needs confirmation | 5 | unit, integration |
| TASK-02 | Today, Overdue, Upcoming views correct at midnight boundaries in org timezone | 5 | unit (timezone), integration |
| TASK-03 | Reschedule, complete with outcome, cancel with reason; history kept | 5 | integration, e2e journey 3 |
| TASK-04 | On completion, offer to schedule the next; lead without next action is flagged | 5 | mobile widget, e2e journey 3 |
| TASK-05 | In-app reminders plus on-device local notifications; text hides phone numbers | 5 | integration, mobile widget, notification after reboot |
| VISIT-01 | Schedule visit: lead, optional property, time, location, agent; warns on agent time overlap | 5 | unit, integration |
| VISIT-02 | Outcome: completed, no-show, cancelled, rescheduled; feedback; appears in timeline and reports | 5 | integration, e2e journey 3 |

## 6. Timeline and audit (ACT), section 4.5

| ID | Requirement (short) | Phase | Primary tests |
|---|---|---|---|
| ACT-01 | Timeline shows creation, assignment, calls/meetings, notes, stage changes, follow-ups, visits with actor, time, details | 4 | integration, e2e journey 3 |
| ACT-02 | Entries append-only; note correction keeps earlier version | 4 | integration (immutability) |
| ACT-03 | Separate audit log for sign-ins, user/role changes, exports, imports, assignments, deletions, settings changes | 4 (base in 2) | integration, authz |

## 7. Properties and files (PROP, FILE), section 4.6

| ID | Requirement (short) | Phase | Primary tests |
|---|---|---|---|
| PROP-01 | Property/project record: name, type, location, price range, status, RERA number, notes | 6 | integration |
| PROP-02 | Link leads to interested properties and visits | 6 | integration |
| FILE-01 | Attach documents/images to leads and properties; type checked by content, size limited, malware scanned (ClamAV service) | 6 | integration (wrong type, oversize, EICAR test file) |
| FILE-02 | Private storage, permission-checked, expiring links, image location metadata removed | 6 | integration (expired link, cross-tenant), e2e |

## 8. Reports and product essentials, sections 4.7 and 4.8

All REP figures respect viewer scope, exclude archived leads unless stated, use organisation timezone, and reconcile with drill-down lists and direct database queries (journey 8). See REP-01..REP-10 and SET-01..SET-08, PLAT-01, STORE-01 in section 1.

## 9. Cross-cutting gates (binding, all phases)

| Area | Gate | Source |
|---|---|---|
| Authorisation matrix | 100% of routes have a matrix entry per role x ownership x tenant; CI fails if a route has no entry | plan 6, 9 |
| Tenant isolation | Zero leaks in dedicated suite plus RLS tests | plan 9 |
| API contract | No unapproved breaks, no 500s (openapi diff, Schemathesis) | plan 9 |
| Performance | p95 reads < 500 ms, writes < 800 ms, errors < 0.1% at 100 concurrent users, 200,000 leads | plan 9 |
| Security | No open critical/high (SAST, OSV, gitleaks, Trivy, ZAP) | plan 9 |
| Licence | Only MIT, Apache 2.0, BSD, ISC, PostgreSQL; no AGPL or unclear licences; CI enforced | plan 2.2 |
| Prerequisites | Stack pinned versions from Phase 1 table (section 2 of this Phase 0 pack) | plan 2.1 |

## 10. Out of scope for v1 (must not be built), section 4.9

AI chatbot or scoring, WhatsApp automation or bulk messaging, payment gateway, subscription billing, marketing automation, gamification, social feed, public marketplace, dark mode, offline editing.
