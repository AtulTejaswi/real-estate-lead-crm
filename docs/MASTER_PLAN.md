# Real Estate Lead Management CRM: Master Plan

Version 1.0, 22 December 2026. Source: your Product Brief, plus additions marked **[ADDED]** and changes marked **[CHANGED]**.

Revision 1.1, 22 December 2026 (owner-approved changes only): ADR-0004 corrected the DPDP date in 8.2 to 13 May 2027; ADR-0005 added endpoints, tables and requirement IDs (REP, SET, PLAT, STORE) to sections 3, 4.7, 4.8, 5 and 6; owner decisions D1, D2 and D3 are recorded in 1.2. The received original stays unchanged at `Real_Estate_CRM_Master_Plan.md`.

## Contents
1. Summary, assumptions, decisions needed
2. Architecture and technology
3. Roles and permissions
4. Functional requirements and acceptance criteria
5. Data model
6. API plan
7. UI/UX specification
8. Security, privacy, accessibility
9. Testing strategy
10. Deployment and operations
11. Repository structure
12. Phase-wise execution plan
13. Selling the product
14. Risks, traceability, sources

---

## 1. Summary, assumptions, decisions needed

**Product.** A CRM that takes a property enquiry from first contact through follow-up, site visit and negotiation to Converted or Lost. Agents use a mobile app (Android, iOS). Admins and managers use a web console. One backend holds all business rules.

**Product goal.** No enquiry is left without a next action.

### 1.1 Assumptions (change any that are wrong)
| # | Assumption |
|---|---|
| A1 | Market is India first: INR with lakh/crore display, +91 default, `Asia/Kolkata` default timezone |
| A2 | English UI at launch; all strings externalised so Hindi and others can be added |
| A3 | You will sell to many real-estate businesses, so tenant isolation is enforced from day one |
| A4 | A typical business has up to 100 users and 200,000 leads |
| A5 | No payment or subscription billing in v1; you invoice customers manually |
| A6 | Online-first mobile app: cached reading offline, no offline editing in v1 |
| A7 | A coding agent builds it; you review at each stop point |

### 1.2 Decisions needed from you
| # | Decision | Recommended default | Needed by |
|---|---|---|---|
| D1 | How will you sell: hosted by you (SaaS), installed per customer, or both? | Both from one codebase; start with a dedicated install per early customer. **Decided 22 Dec 2026** | Phase 0 |
| D2 | Product name, domain, app identifiers | None; identifiers are hard to change after store release. **Decided 22 Dec 2026: placeholder identifiers until the owner confirms a product name (before Phase 12)** | Phase 1 |
| D3 | Company or personal developer accounts | Company (see 13.3). **Decided 22 Dec 2026** | Phase 0 (verification takes time) |
| D4 | Is an SMTP server available for email? | Optional; system works without it | Phase 2 |
| D5 | Can a Manager see unassigned leads? | Yes | Phase 3 |
| D6 | Can Agents create leads, and export them? | Create yes, export no | Phase 3 |
| D7 | Data retention period for lost and inactive leads | Configurable, default 36 months; confirm with a lawyer | Phase 9 |

Only D1 and D3 should be settled before work starts. The rest can use the default.

Decisions recorded 22 December 2026: D1 = both from one codebase, starting with a dedicated install per early customer; D2 = placeholder identifiers until the product name is confirmed; D3 = company developer accounts. ADR-0004 and ADR-0005 were approved on the same date.

---

## 2. Architecture and technology

```mermaid
flowchart LR
  M[Flutter app<br/>Android and iOS] -->|HTTPS REST| N[Nginx<br/>TLS and rate limits]
  W[React web console] -->|HTTPS| N
  N --> A[Spring Boot API<br/>modular monolith]
  A --> P[(PostgreSQL)]
  A --> S[(S3-compatible storage)]
  A -. optional .-> E[SMTP / push adapters]
  A --> L[Logs and metrics]
  P --> B[Encrypted off-site backup]
  S --> B
```

**Style: modular monolith.** One deployable with strict module boundaries (`identity`, `tenant`, `lead`, `pipeline`, `task`, `visit`, `property`, `report`, `audit`, `file`, `notification`). Microservices would add operating cost with no benefit at this scale.

### 2.1 Stack
Versions were checked on 22 December 2026. Pin exact versions in Phase 1.

| Layer | Choice | Why |
|---|---|---|
| Language/runtime | Java 25 LTS | Long-term support |
| Backend | Spring Boot 4.2.x | Current line. 4.0 loses open-source support on 31 Dec 2026 |
| Data access | Spring Data JPA; SQL (jOOQ open-source edition or native) for reports | Reports need precise queries |
| Database | PostgreSQL 18 | Mature; 19 is new, move later |
| Migrations | Flyway Community | Versioned SQL; Hibernate set to `validate` only |
| API docs | OpenAPI 3.1 via springdoc | Web and mobile clients are generated from it |
| Web | React 19, TypeScript, Vite 8 (Node 26 LTS) | As briefed. Use TypeScript 7 only if lint and build tools support it, otherwise 6.x |
| Web libraries | TanStack Query and Table, React Hook Form, Zod, accessible headless components, one chart library | Small, permissively licensed set |
| Mobile | Flutter 3.50.x, Dart 3.14 | As briefed |
| Mobile libraries | Riverpod, go_router, dio, encrypted local database, flutter_secure_storage, local notifications | Confirm licence and maintenance in Phase 1 |
| Files | **[CHANGED]** SeaweedFS behind an S3 interface | See 2.2 |
| Proxy | Nginx, Let's Encrypt | As briefed |
| Deploy | Docker Compose on Linux VPS | As briefed |
| CI | GitHub Actions; a macOS runner for iOS | iOS cannot be built on Linux |
| Monitoring | Structured JSON logs, Actuator, Prometheus, uptime check; Grafana optional | Self-hosted |

### 2.2 Changes from your brief
| Change | Reason | Trade-off |
|---|---|---|
| MinIO replaced by SeaweedFS (Apache 2.0) | MinIO's community edition has been wound down and archived; it is also AGPL, which complicates resale | Less familiar tool. The S3 interface means it can be swapped. Private server storage is the fallback for very small installs |
| Tenant isolation enforced now, not "addable later" | You are selling it, and a cross-customer data leak is the worst possible failure | More tests and care in Phase 2 |
| Teams added to the model | "Manager sees team scope" needs a defined team | One more screen |
| Admin multi-factor login added | An admin account exposes every customer record | Small setup step for admins |

**Licence rule for a sellable product:** allow MIT, Apache 2.0, BSD, ISC, PostgreSQL. Review LGPL, MPL, EPL case by case. Do not ship AGPL or unclear licences. CI enforces this.

### 2.3 Key technical decisions
| Topic | Decision |
|---|---|
| Access token | Signed, 10 minutes; user status and token version checked on each request so deactivation is immediate |
| Refresh token | Random, stored hashed, rotated on each use; reuse revokes the whole session family |
| Web token storage | Refresh in `HttpOnly; Secure; SameSite=Strict` cookie with CSRF defence; access token in memory only |
| Mobile token storage | Keychain / Keystore |
| Password hashing | Argon2id |
| Tenant isolation | `organization_id` on every business row, enforced in the service layer **and** by PostgreSQL row-level security; the app database role cannot bypass it |
| Concurrent edits | `version` column, `If-Match` header, `409/412` with a clear "record changed" screen |
| Duplicate submission | `Idempotency-Key` on creates and imports |
| IDs | UUIDv7 internally, readable per-tenant number (`L-000123`) for people |
| Time | Stored UTC; "today" and report periods use the organisation timezone |
| Money | `numeric(14,2)` plus currency code |
| Phone | Normalised to E.164 with libphonenumber; original kept |
| Errors | RFC 9457 Problem Details with a stable `code` and `traceId`, no stack traces |
| Background jobs | Database-backed job table (imports, exports, reminders, retention) |

---

## 3. Roles and permissions

| Capability | Admin | Manager | Agent |
|---|---|---|---|
| View leads | All in business | Own team + unassigned (D5) | Assigned to self |
| Create / edit leads | Yes | In scope | Own |
| Assign / reassign | Any | Within team | No |
| Archive / restore | Yes | In scope | No |
| Permanently delete | Yes, with reason, audited | No | No |
| Import / export | Yes | Export in scope if granted | No |
| Users, teams, stages, sources | Manage | View team | No |
| Reports | All | Team | Own |
| Audit log | Yes | No | No |

Rules:
- A record outside your scope returns `404`, so its existence is not revealed.
- Permissions are named (`lead.read`, `lead.assign`, `lead.export`) and mapped to roles, so a Read-only role can be added later.
- **[ADDED]** A Platform Operator (you) can create and suspend businesses, but cannot read their lead data through normal screens. Any support access is consented, time-limited and logged.
- The last active Admin of a business cannot be deactivated.

---

## 4. Functional requirements and acceptance criteria

Each requirement has an ID. Tests and commits refer to it.

### 4.1 Authentication and users (AUTH)
| ID | Requirement | Accepted when |
|---|---|---|
| AUTH-01 | Sign in, sign out, sign out of all devices | Revoked sessions fail on the next request |
| AUTH-02 | **[ADDED]** First-run: the first admin is created by a one-time command; no default password exists | A fresh install has no usable account until the command runs |
| AUTH-03 | User invitation and activation by single-use expiring link | Link fails after use or expiry |
| AUTH-04 | Password reset by email if SMTP is set, otherwise admin-issued one-time link | Response is identical for known and unknown accounts |
| AUTH-05 | Password rules follow NIST SP 800-63B: length-based, breached and common passwords blocked, no forced periodic change | Weak list entries are rejected |
| AUTH-06 | Throttling and temporary lockout by account and IP | Load test shows guessing is blocked; lockout cannot be used to lock users out permanently |
| AUTH-07 | **[ADDED]** TOTP multi-factor with recovery codes; required for Admin | Admin cannot finish setup without it |
| AUTH-08 | **[ADDED]** List and revoke own devices/sessions | Lost phone can be cut off by user or admin |
| AUTH-09 | Deactivate user and bulk-reassign their leads and tasks | No open lead stays with an inactive user |

### 4.2 Leads (LEAD)
| ID | Requirement | Accepted when |
|---|---|---|
| LEAD-01 | Create, view, edit with all brief fields: number, name, phone, email, location, property type, budget min/max, source, stage, agent, priority, notes, timestamps, next follow-up | Server validates every field |
| LEAD-02 | **[ADDED]** Alternate phone, requirement details (BHK, area, purpose buy/rent/invest, possession timeline), tags | Fields are optional |
| LEAD-03 | Archive and restore; restricted permanent delete | Delete is audited without keeping deleted personal data |
| LEAD-04 | Search by name, phone, email, number; sort; page; filter by stage, source, location, agent, priority, date | Under 500 ms p95 at 200,000 leads |
| LEAD-05 | Duplicate warning on normalised phone or email; user decides; never silent merge | Agents see that a duplicate exists, not details of leads outside their scope |
| LEAD-06 | CSV import: upload, map, validate, preview duplicates, confirm, result and error file | 50,000 rows complete as a background job; bad rows do not corrupt good ones |
| LEAD-07 | Export respecting filters and scope | Formula injection neutralised; export is audited; download link expires |
| LEAD-08 | **[ADDED]** Bulk assign, stage change and tag | Each record is permission-checked and logged |
| LEAD-09 | **[ADDED]** Manual assignment plus optional round-robin for new leads | Skips inactive users |
| LEAD-10 | **[ADDED]** Saved filters, including "No next follow-up" and "Untouched for N days" | Views persist per user |
| LEAD-11 | **[ADDED]** Tap to call or open WhatsApp, then prompt to log the outcome | Nothing is logged unless the user confirms; no call-log permission requested |
| LEAD-12 | **[ADDED]** Record contact consent and do-not-contact | Call and message buttons warn or are disabled |
| LEAD-13 | **[ADDED]** Merge confirmed duplicates (Admin/Manager), field by field | History from both is kept; action audited |

### 4.3 Pipeline (PIPE)
| ID | Requirement | Accepted when |
|---|---|---|
| PIPE-01 | Default stages: New, Contacted, Interested, Follow-up Required, Site Visit Scheduled, Site Visit Completed, Negotiation, Converted, Lost | Seeded per business |
| PIPE-02 | Admin renames, reorders, enables, disables, adds | A stage holding leads needs a target stage before disabling |
| PIPE-03 | **[ADDED]** Each stage has a fixed category: OPEN, WON, LOST | Reports stay correct after renaming |
| PIPE-04 | Every change recorded with actor, time, from, to | History cannot be edited |
| PIPE-05 | Configurable required reason for Lost; reason list | API enforces it, not only the UI |
| PIPE-06 | **[ADDED]** Reopen Won/Lost needs Manager or Admin and a reason | Audited |
| PIPE-07 | **[ADDED]** Kanban board on web with keyboard-accessible "Move to" | Works without drag and drop |

### 4.4 Follow-ups and visits (TASK, VISIT)
| ID | Requirement | Accepted when |
|---|---|---|
| TASK-01 | Create with due time, assignee, type, notes | Past due time needs confirmation |
| TASK-02 | Today, Overdue, Upcoming views | Correct at midnight boundaries in organisation timezone |
| TASK-03 | Reschedule, complete with outcome, cancel with reason | History kept |
| TASK-04 | **[ADDED]** On completion, offer to schedule the next one | Lead without a next action is flagged |
| TASK-05 | In-app reminders, plus on-device local notifications | No external provider needed; notification text hides phone numbers |
| VISIT-01 | Schedule visit: lead, optional property, time, location, agent | Warns on agent time overlap |
| VISIT-02 | Outcome: completed, no-show, cancelled, rescheduled; feedback | Appears in timeline and reports |

### 4.5 Timeline and audit (ACT)
| ID | Requirement |
|---|---|
| ACT-01 | Timeline shows creation, assignment, logged calls and meetings, notes, stage changes, follow-ups, visits, with actor, time and details |
| ACT-02 | Entries are append-only; a note correction keeps the earlier version |
| ACT-03 | Separate audit log for sign-ins, user and role changes, exports, imports, assignments, deletions, settings changes |

### 4.6 Properties and files (PROP, FILE)
| ID | Requirement |
|---|---|
| PROP-01 | Basic property/project record: name, type, location, price range, status, **[ADDED]** RERA registration number, notes |
| PROP-02 | Link leads to interested properties and visits |
| FILE-01 | Attach documents and images to leads and properties; type checked by content, size limited, malware scanned (ClamAV run as a separate service; check its licence terms for your distribution model) |
| FILE-02 | Private storage, permission-checked, expiring links, image location metadata removed |

### 4.7 Dashboard and reports (REP)
All figures respect the viewer's scope, exclude archived leads unless stated, and use the organisation timezone.

| Metric | Definition |
|---|---|
| Active leads | Not archived, stage category OPEN, as of now |
| New leads | `created_at` inside the period; imported leads shown separately |
| Due today | Open tasks due today |
| Overdue | Open tasks with due time before now |
| Site visits | Visits scheduled inside the period, split by outcome |
| Conversions / Lost | Leads whose latest move into WON / LOST is inside the period and still there |
| Conversion rate | Of leads **created** in the period, share now WON (cohort) |
| First response time | Median time from creation to first logged contact **[ADDED]** |
| Follow-up discipline | Tasks completed on time divided by tasks due **[ADDED]** |

Charts: by source, by stage, monthly lead trend, conversion trend, agent performance. Every number opens the matching lead list, and the counts must be equal.

### 4.8 Settings and product essentials **[ADDED]**
Business profile and logo, timezone, currency; sources, property types, lost reasons, tags; retention settings; privacy request handling (find, export, correct, erase a person's data); in-app help; app version and minimum-supported-version check; support contact.

### 4.9 Not in v1
AI chatbot or scoring, WhatsApp automation or bulk messaging, payment gateway, subscription billing, marketing automation, gamification, social feed, public marketplace, dark mode, offline editing.

---

## 5. Data model

```mermaid
erDiagram
  ORGANIZATION ||--o{ USER_ACCOUNT : has
  ORGANIZATION ||--o{ TEAM : has
  TEAM ||--o{ USER_ACCOUNT : groups
  USER_ACCOUNT }o--o{ ROLE : holds
  ORGANIZATION ||--o{ LEAD : owns
  PIPELINE_STAGE ||--o{ LEAD : current
  LEAD_SOURCE ||--o{ LEAD : from
  USER_ACCOUNT ||--o{ LEAD : assigned
  LEAD ||--o{ LEAD_ASSIGNMENT : history
  LEAD ||--o{ STAGE_HISTORY : history
  LEAD ||--o{ FOLLOW_UP_TASK : has
  LEAD ||--o{ SITE_VISIT : has
  PROPERTY |o--o{ SITE_VISIT : visited
  LEAD ||--o{ LEAD_ACTIVITY : timeline
  LEAD }o--o{ PROPERTY : interested
  LEAD ||--o{ ATTACHMENT : has
  USER_ACCOUNT ||--o{ REFRESH_SESSION : has
  ORGANIZATION ||--o{ AUDIT_EVENT : logs
```

**Other tables:** `permission`, `role_permission`, `tag`, `lead_tag`, `lost_reason`, `property_type`, `saved_view`, `import_job`, `import_row_error`, `export_job`, `notification`, `idempotency_record`, `one_time_token`, `mfa_credential`, `org_setting`, `privacy_request`.

**Common columns:** `id`, `organization_id`, `created_at`, `updated_at`, `created_by`, `updated_by`, `version`; `archived_at` where archiving applies.

**Constraints**
- Composite foreign keys including `organization_id`, so a row can never point into another business.
- `UNIQUE(organization_id, lead_number)`; email unique per the chosen login scope; stage and source names unique per organisation (case-insensitive).
- `CHECK(budget_min <= budget_max)`; enumerated checks for priority, status, category.
- Phone is indexed but **not unique**, because families and brokers share numbers.
- No cascading delete from organisation or lead; deletion runs through one audited service.
- Audit and activity tables: the application role has no `UPDATE` or `DELETE` (retention uses a separate role).

**Starting indexes** (confirm with `EXPLAIN ANALYZE`)
- `lead(organization_id, assigned_user_id, stage_id) WHERE archived_at IS NULL`
- `lead(organization_id, created_at DESC)`
- `lead(organization_id, phone_e164)` and `lead(organization_id, lower(email))`
- Trigram index on name and location for search
- `follow_up_task(organization_id, assignee_id, due_at) WHERE status = 'OPEN'`
- `lead_activity(lead_id, occurred_at DESC)`
- `audit_event(organization_id, occurred_at DESC)`

---

## 6. API plan

Base `/api/v1`. All endpoints require sign-in unless marked public. All are tenant-scoped. Scope means the rules in section 3.

**Conventions:** JSON; DTOs only; `?page&size&sort&filter` with a maximum size of 100 and an allow-list of sort fields; cursor paging for timelines; Problem Details errors (`400, 401, 403, 404, 409, 412, 422, 429`).

| Area | Endpoints | Who |
|---|---|---|
| Auth (public) | `POST /auth/login`, `/auth/mfa/verify`, `/auth/refresh`, `/auth/password/forgot`, `/auth/password/reset`, `/auth/invitations/accept` | Public, rate limited |
| Session | `POST /auth/logout`, `/auth/logout-all`; `GET /me`; `PATCH /me`; `POST /me/password`, `/me/mfa`; `GET, DELETE /me/sessions/{id}` | Self |
| Users/teams | `GET, POST /users`; `GET, PATCH /users/{id}`; `POST /users/{id}/activate`, `/deactivate`, `/reset-link`; CRUD `/teams` | Admin (Manager reads team) |
| Leads | `GET, POST /leads`; `GET, PATCH /leads/{id}`; `POST /leads/{id}/archive`, `/restore`; `DELETE /leads/{id}`; `POST /leads/duplicate-check`, `/bulk`, `/{id}/merge` | By section 3 |
| Lead actions | `POST /leads/{id}/assign`, `/stage`, `/notes`, `/contacts`; `GET /leads/{id}/activities` | Scope |
| Tasks | `GET, POST /follow-ups`; `GET, PATCH /follow-ups/{id}`; `POST /{id}/reschedule`, `/complete`, `/cancel` | Scope |
| Visits | `GET, POST /site-visits`; `GET, PATCH /site-visits/{id}`; `POST /{id}/outcome` | Scope |
| Properties | CRUD `/properties`; `PUT /leads/{id}/properties` | Read all roles; write Admin/Manager |
| Files | `POST /attachments`; `GET /attachments/{id}/download-url`; `DELETE` | Parent record's scope |
| Config | CRUD `/stages`, `/sources`, `/lost-reasons`, `/tags`; `PUT /stages/order`; `GET, PATCH /settings` | Read all; write Admin |
| Import/export | `POST /imports`, `/{id}/mapping`, `/{id}/validate`, `/{id}/commit`; `GET /imports/{id}`; `POST /exports`; `GET /exports/{id}` | Per permission |
| Reports | `GET /dashboard`; `/reports/by-source`, `/by-stage`, `/trend`, `/conversion`, `/agents` | Scope |
| Other | `GET /notifications`, `/saved-views`, `/audit-events`, `/app-config`; CRUD `/privacy-requests` | Per role |
| Ops | `GET /actuator/health/*` | Internal network only |

Every endpoint is listed in an **authorisation matrix test**. CI fails if a new route has no matrix entry. The full request and response schemas are written as OpenAPI in Phase 0, before code.

---

## 7. UI/UX specification

### 7.1 Design system
- Neutral greys, one primary colour, one accent, semantic colours only for status. Brand colour and logo are configurable.
- 4/8 px spacing scale; type scale 12, 14, 16, 20, 24; one legible typeface with tabular numbers; one radius (6 to 8 px); one icon set with a permissive licence.
- Tokens defined once and generated for both web (CSS) and Flutter (theme).
- No gradients, glass effects, glows, decorative shapes, emoji icons or unnecessary animation.
- Tap targets at least 48 dp on mobile.

### 7.2 Every screen must have
Loading, empty (with next action), error (with retry), success, offline, permission-denied and record-changed states; unsaved-changes protection on forms.

### 7.3 Screens
| Screen | Platform | Main content and actions |
|---|---|---|
| Sign in, MFA, forgot and reset password, accept invite | Both | Clear errors without revealing whether an account exists |
| First-run setup checklist | Web | Profile, team, stages, sources, import |
| Home | Both | Overdue and today first, then counts; agents see their own work |
| Lead list | Both | Search, filter chips, sort, saved views; bulk actions on web |
| Lead board | Web | Stages as columns |
| Add/edit lead | Both | Name, phone, source first; other details collapsible; duplicate warning inline |
| Lead detail | Both | Header with Call, WhatsApp, Change stage, Schedule; timeline; details; visits; files |
| Follow-ups | Both | Overdue, Today, Upcoming; complete or reschedule in two taps |
| Visits | Both | Schedule, record outcome, history |
| Properties | Both | List, detail, linked leads |
| Import wizard | Web | Upload, map, validate, preview, result |
| Users and teams | Web | Invite, roles, deactivate with reassignment |
| Pipeline and lists config | Web | Stages, sources, reasons |
| Reports | Web | Charts with a table alternative and drill-down |
| Audit log, privacy requests, settings | Web | Admin only |
| Profile | Mobile | Devices, password, notifications, help, privacy notice, account request, sign out |

Mobile navigation: Home, Leads, Follow-ups, Properties, Profile.

**Speed target:** find a lead, change stage and schedule a follow-up in under 30 seconds, confirmed with real agents.

---

## 8. Security, privacy, accessibility

### 8.1 Security
Targets: **OWASP ASVS 5.0 Level 2**, **MASVS**, **API Security Top 10 (2023)**, **OWASP Top 10:2025**. Keep a checklist mapping each control to a test or evidence.

- [ ] Threat model (STRIDE) before code, updated each phase
- [ ] Server-side validation; parameterised queries only
- [ ] Object-level and tenant checks on every endpoint
- [ ] TLS only, HSTS, CSP, strict CORS, secure headers
- [ ] Rate and request-size limits at Nginx and application
- [ ] Secrets outside Git; secret scanning; documented key rotation
- [ ] Encrypted disks and backups
- [ ] Logs exclude passwords, tokens and contact details
- [ ] Containers run non-root, pinned images; database and storage not public
- [ ] Server hardening: SSH keys only, firewall, automatic security updates
- [ ] Dependency, container and licence scans; SBOM per release
- [ ] Signed mobile releases, obfuscation, no secrets inside apps
- [ ] Mobile: clear cached data on logout or revocation; screen privacy in app switcher
- [ ] Independent penetration test before the first paying customer

### 8.2 Privacy (not legal advice; use a qualified lawyer)
**Date that matters:** the main duties under India's DPDP Rules 2025 apply from **13 May 2027** (18 months after publication of the Rules; ADR-0004, approved 22 Dec 2026), under five months from now. The received plan said 14 May 2027; a proposal to shorten the period was reported in 2026, and no such amendment was notified as of 19 December 2026. Check again each phase.

Likely roles: your customer decides why data is processed (Data Fiduciary); you, when hosting, process it for them (Data Processor). A lawyer should confirm this.

- [ ] Data inventory: each field, purpose, access, retention
- [ ] Privacy notice; consent or other lawful basis recorded for each lead source
- [ ] Access, correction, erasure, grievance and nomination request handling
- [ ] Retention jobs and secure disposal, including backups
- [ ] Security logs kept at least one year, as the Rules require
- [ ] Breach runbook: notify affected people and the Board without delay, with the detailed report within 72 hours; assess CERT-In's 6-hour incident reporting
- [ ] Data processing agreement and sub-processor list
- [ ] Only fictional data in development and staging
- [ ] No third-party analytics or crash SDK that receives customer data; self-host if needed
- [ ] Review GDPR or other laws before selling outside India
- [ ] Review TRAI rules before adding SMS or calling features

### 8.3 Accessibility
WCAG 2.2 AA for web; equivalent practice for mobile: contrast, keyboard use, visible focus, semantic labels, TalkBack and VoiceOver, text scaling to 200%, status never by colour alone, chart data also as tables.

---

## 9. Testing strategy

**Rule:** no requirement is done until its tests pass in CI. A test that fails intermittently is fixed, not retried into passing.

| Level | Scope | Tools | Gate |
|---|---|---|---|
| Static | Format, lint, types | Spotless, Error Prone, ESLint, `tsc`, `flutter analyze` | No errors |
| Unit | Rules, validation, metrics | JUnit, Vitest, flutter_test | Domain line coverage 90%, overall 80% |
| Mutation | Permission, pipeline, metric code | PIT | Score 75% or higher |
| Integration | Real PostgreSQL and storage | Testcontainers | All pass |
| Architecture | Module boundaries | Spring Modulith or ArchUnit | No violations |
| API contract | Spec matches behaviour; breaking changes | OpenAPI diff, Schemathesis (MIT) | No unapproved breaks, no 500s |
| Authorisation | Every endpoint x role x ownership x tenant | Parameterised tests | 100% of routes |
| Tenant isolation | Cross-business access by ID, search, export, reports, files, jobs | Dedicated suite, plus RLS tests | Zero leaks |
| Web component | Forms and states | Testing Library, MSW | All pass |
| Web end to end | Critical journeys on Chromium, Firefox, WebKit | Playwright | All pass |
| Mobile widget and golden | Screens, states, text scales | flutter_test | All pass |
| Mobile end to end | Journeys on emulator and real devices | integration_test | All pass |
| Visual regression | Key screens | Playwright snapshots, goldens | Reviewed diffs |
| Accessibility | Automated and manual | axe, keyboard and screen-reader passes | No serious issues |
| Performance | Load, stress, soak with 200,000 leads | k6 | p95 reads < 500 ms, writes < 800 ms, errors < 0.1% at 100 concurrent users |
| Security | SAST, dependencies, secrets, containers, DAST | Semgrep, OSV-Scanner, gitleaks, Trivy, ZAP | No open critical or high |
| Migration | Empty install and upgrade from previous release | CI job | Data intact |
| Recovery | Restore database and files; server rebuild | Scripted drill | Meets targets in 10.2 |
| Acceptance | Real agents and managers | Scripted UAT | Signed off |
| Beta | Real use by a pilot business | Store test tracks | Exit criteria in Phase 11 |

**Critical journeys**
1. Admin first run, invite users, configure stages.
2. Agent adds a lead, sees duplicate warning, schedules follow-up.
3. Follow-up completed, visit scheduled, outcome recorded, Converted.
4. Lost with required reason; Manager reopens.
5. Reassignment removes the old agent's access at once, including cached data on next sync.
6. CSV import with good, bad and duplicate rows.
7. Deactivated user is cut off on web and mobile.
8. Dashboard numbers equal drill-down lists and a direct database query.

**Edge cases to cover:** midnight and month boundaries, two users editing one lead, retried requests on poor networks, Indian and international phone formats, Unicode names, very long notes, empty business, expired session mid-form, phone clock wrong, app upgrade with cached data.

**Devices:** low-end and mid-range Android (minimum supported and latest), small and large iPhone, one tablet; web at 360, 768, 1280 and 1920 px.

**Defect severity:** S1 data loss or leak, S2 core flow broken, S3 workaround exists, S4 cosmetic. Release needs zero S1 and S2.

---

## 10. Deployment and operations

### 10.1 Environments and release
Local (Compose, fictional seed data, visible "DEV" banner), Staging (production-like), Production. Seed code refuses to run in production. Build once, promote the same image. Production deploys need your approval. Back up before every migration. Database changes are backward compatible across one release so rollback is possible.

Suggested starting server: 4 vCPU, 8 GB RAM, SSD; confirm with load tests.

### 10.2 Backup and recovery targets
| Item | Target |
|---|---|
| Maximum data loss | 15 minutes (continuous WAL archiving) |
| Maximum restore time | 4 hours |
| Copies | Daily full, encrypted, off-site, separate account, immutable if possible |
| Retention | 30 daily, 12 monthly, aligned with privacy policy |
| Drill | Monthly, recorded |

Files, configuration and encryption keys are backed up too. Keys are stored apart from backups.

### 10.3 Operations
Health checks; alerts for downtime, error rate, disk, certificate expiry, failed backup and failed job; runbooks for deploy, rollback, restore, incident, key rotation, new customer, customer exit and server move.

A single VPS is a single point of failure. State this honestly in customer terms, or add a standby server as customers grow.

---

## 11. Repository structure
```
crm/
  backend/      src/main/java/<pkg>/{identity,tenant,lead,pipeline,task,visit,
                property,report,audit,file,notification,shared}
                src/main/resources/db/migration
                src/test/{unit,integration,authz,tenant}
  web/          src/{app,features,components,api,styles}   e2e/
  mobile/       lib/{core,features/<name>/{data,domain,ui}}  test/  integration_test/
  contracts/    openapi.yaml
  design/       tokens, icons
  infra/        compose/, nginx/, backup/, monitoring/, scripts/
  perf/         k6/
  docs/         requirements, adr/, security/, privacy/, runbooks/, release/
  .github/workflows/
  README.md  .env.example  CHANGELOG.md
```

---

## 12. Phase-wise execution plan

Work in vertical slices: each feature phase delivers database, API, web, mobile and tests together, so mobile problems surface early.

**Every phase follows this loop:** list files and purpose → build → run lint, tests and builds → report exact commands and results → update docs → **stop for your review**.

**Phase exit rule:** all listed tests pass, no open S1/S2, docs updated, demo shown with real persisted data.

### Phase 0: Discovery and design (no application code)
- [ ] Inspect any existing repository and report it
- [ ] Confirm D1 to D7; recheck versions and legal dates
- [ ] Requirements list with IDs; ERD; OpenAPI draft; permission matrix; threat model; data inventory
- [ ] Wireframes for all screens; design tokens
- [ ] Interview 3 to 5 real agents or managers **[ADDED]**
- [ ] Start company registration, developer accounts, lawyer engagement
- **Exit:** you approve design, API and data model

### Phase 1: Foundations
- [ ] Repository, branch protection, CI for all three apps
- [ ] Compose environment; Flyway baseline; error format; logging; health
- [ ] Web and mobile shells with theme, routing, generated API client
- [ ] Scanners, licence check, SBOM
- **Tests:** smoke tests, migration on empty database, CI fails on a planted secret
- **Exit:** a clean machine can run everything from the README

### Phase 2: Tenancy, identity and access
- [ ] Organisations, teams, users, roles, row-level security
- [ ] AUTH-01 to AUTH-09, audit log base
- **Tests:** authorisation matrix, isolation suite, token reuse, lockout, MFA
- **Exit:** security review of this phase done before any lead data exists

### Phase 3: Leads
- [ ] LEAD-01 to 05, 09, 11, 12; sources; configuration lists
- [ ] Web list and form; mobile list, form, detail
- **Tests:** validation, phone normalisation, scope, concurrency, idempotency, search with 200,000 rows
- **Exit:** an agent can add and find a lead on a real phone

### Phase 4: Pipeline and timeline
- [ ] PIPE-01 to 07, ACT-01 to 03, notes and contact logs
- **Tests:** transitions, lost reason, history immutability, stage disable
- **Exit:** every change appears correctly in the timeline

### Phase 5: Follow-ups and site visits
- [ ] TASK and VISIT requirements, reminders, Home screen
- **Tests:** timezone boundaries, notifications after reboot and denied permission
- **Exit:** journeys 2 to 4 pass. **First internal pilot can start**

### Phase 6: Properties and files
- [ ] PROP and FILE requirements
- **Tests:** wrong file type, oversize, malware test file, expired link, cross-tenant file access
- **Exit:** files survive restart and restore

### Phase 7: Import, export, bulk actions
- [ ] LEAD-06 to 08, 10, 13
- **Tests:** 50,000-row import, broken encodings, formula injection, job restart mid-way
- **Exit:** a real customer spreadsheet (anonymised) imports cleanly

### Phase 8: Dashboard and reports
- [ ] REP metrics, charts, drill-down
- **Tests:** reconciliation against hand-calculated fixtures; scope per role; query plans
- **Exit:** every figure matches its list

### Phase 9: Privacy, settings and product polish
- [ ] Privacy requests, retention jobs, notices, settings, onboarding, help
- [ ] Offline cache and states, version gate, white-label settings
- **Tests:** erasure and retention across files and history; upgrade with old app version
- **Exit:** privacy documents ready for lawyer review

### Phase 10: Hardening
- [ ] Full accessibility, performance, soak and security passes
- [ ] Independent penetration test and fixes
- [ ] Backup, restore and server rebuild drills
- [ ] Monitoring, alerts, runbooks
- **Exit:** zero open S1/S2 and critical/high findings

### Phase 11: Staging, UAT and beta
- [ ] Deploy staging; UAT with agents and managers
- [ ] Android closed test and iOS TestFlight; pilot business
- **Exit:** two weeks of pilot use with no S1/S2, crash-free sessions 99.5% or higher, restore drill passed

### Phase 12: Release
- [ ] Store listings, screenshots, Data Safety and App Privacy answers from actual behaviour
- [ ] Reviewer demo account with fictional data
- [ ] Production deploy (your approval), signed builds, key backup, staged rollout
- **Exit:** definition of done (12.1) met

### Phase 13: Commercial launch and operation
- [ ] Section 13 items; customer onboarding and exit process; support and patch schedule

### 12.1 Definition of done for v1
All 13 points in section 12 of your brief, plus: tenant isolation proven, penetration test closed, performance targets met, licence report clean, privacy and contract documents reviewed by a lawyer.

### 12.2 After v1, in suggested order
These are what buyers of real-estate CRMs commonly ask about. Check the order with pilot customers.
1. Automatic lead capture: website form, webhooks, property portals, social lead ads
2. Push notifications and offline editing with conflict handling
3. Inventory: towers, units, availability, holds, bookings
4. Quotations, payment schedules, channel-partner (broker) management
5. Consent-based email, SMS, WhatsApp and telephony integrations
6. Hindi and regional languages; dark mode
7. Self-serve signup and subscription billing
8. SSO, custom fields, public API

Without item 1, agents type leads in by hand or import them. This is probably the biggest sales gap in v1, so consider pulling it forward.

---

## 13. Selling the product **[ADDED]**

### 13.1 Legal and business
- [ ] Company, trademark search and registration, domain
- [ ] Written ownership of all code and designs, including from freelancers
- [ ] Ask a lawyer about ownership and protection of AI-generated code
- [ ] Terms of service or licence agreement, privacy policy, data processing agreement, support terms (uptime promise you can keep, liability limits)
- [ ] GST and invoicing; third-party licence notices in the app

### 13.2 Product readiness
- [ ] Repeatable onboarding script for a new customer
- [ ] Demo environment with fictional data
- [ ] Data import help and full data export on exit
- [ ] Versioned releases, upgrade path, changelog
- [ ] Admin guide, agent quick-start, support channel
- [ ] For installed copies: licence terms, update method, and no hidden access

### 13.3 App stores
- **Google Play:** a new personal account needs a closed test with at least 12 testers for 14 continuous days before production. A company account is the better choice for a commercial product. Target Android 16 (API 36) or higher; recheck, as this rises yearly. Also complete Google's developer verification.
- **Apple:** builds currently need Xcode 26 or later; from April 2027 the iOS 27 SDK is required. Plan for a Mac or macOS CI and a paid developer account.
- **Distribution:** publish one multi-business app. An app built for a single company may need Apple's private (Custom App) distribution. Separate white-labelled apps per customer can be rejected as duplicates.
- Accounts are created by administrators, but still provide an in-app account deletion or deactivation request and a web link for it.

---

## 14. Risks, traceability, sources

### 14.1 Risks
| Risk | Response |
|---|---|
| Cross-customer data leak | Two-layer isolation, dedicated tests, penetration test |
| "Perfect everything" delays launch | Pilot after Phase 5; new ideas go to the after-v1 list |
| AI-written code looks right but is wrong | Small phases, real tests, human review of security code, never weaken a test to pass |
| One person operating production | Automation, runbooks, alerts, a named backup person |
| Agents do not use the app | Real-user interviews, 30-second target, pilot |
| DPDP date or store rules change | Recheck each phase and before release |
| iOS delays | Set up Apple account and macOS builds in Phase 1 |
| Dependency abandoned, as MinIO was | Interfaces around external services; quarterly review |

No plan or test suite can guarantee defect-free software. This one aims to catch serious faults before customers do and to make recovery possible.

### 14.2 Brief coverage
| Brief section | Covered in |
|---|---|
| 1-2 Vision, users | 1, 3 |
| 3 Stack | 2 |
| 4 MVP features | 4 |
| 5 Data model | 5 |
| 6-7 UI and screens | 7 |
| 8 Standards | 8, 9 |
| 9 API | 6 |
| 10 Deployment | 10 |
| 11 Build process | 12 and the agent prompt |
| 12 Definition of done | 12.1 |
| 13 Release | 12, 13.3 |
| 14 Non-goals | 4.9 |
| 15 Required outputs | 1-14 and the agent prompt |
| 16 Principles | Agent prompt |

### 14.3 Sources (checked 22 December 2026)
- [Spring Boot 4.2.0 announcement](https://spring.io/blog/2026/11/19/spring-boot-4-2-0-available-now/) and [support dates](https://www.herodevs.com/blog-posts/spring-boot-versions-eol-dates-and-latest-releases-april-2026)
- [Flutter versions](https://docs.shorebird.dev/getting-started/flutter-version/)
- [Node.js releases](https://nodejs.org/en/about/previous-releases)
- [PostgreSQL documentation](https://www.postgresql.org/docs/current/index.html)
- [MinIO status and alternatives](https://glukhov.org/data-infrastructure/object-storage/minio-dead/)
- [DPDP deadlines](https://www.infosek.in/dpdp-compliance-deadlines) and [status of the shortening proposal](https://dpdprules.org/blog/dpdp-18-months-to-12-months-proposal)
- [Google Play testing rule](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) and [target API level](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)
- [Apple upcoming requirements](https://developer.apple.com/news/upcoming-requirements/) and [April 2027 SDK report](https://www.macobserver.com/news/april-2027-sdk-requirement-five-platforms/)
