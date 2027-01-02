# Real Estate Lead Management CRM

A lead management app for real-estate businesses. A lead is a person who asks about a property. Agents use a mobile app. Admins and managers use a web dashboard. Both talk to one shared server that keeps each business's data separate.

**The goal: no enquiry is left without a next action.**

This README has two parts. The first part explains what the product does today in plain words. The second part explains how to run and check the code.

---

## ✅ What Is Done Today (through Phase 9)

| Phase | Status | What it gives the business |
|-------|--------|----------------------------|
| **Phase 0-2** | ✅ Done | A private workspace for each real-estate business. Sign-in, three roles (Admin, Manager, Agent), users and teams. |
| **Phase 3** | ✅ Done | Full lead handling: add, edit, assign, archive, restore, delete, notes, contacts and the lead's history. |
| **Phase 4** | ✅ Done | A pipeline board that shows every lead by stage. An audit log that records who changed what. |
| **Phase 5** | ✅ Done | Follow-up tasks, site visits, in-app reminders and a Home screen with overdue and due-today work. |
| **Phase 6** | ✅ Done | Property records, links from leads to properties, and file uploads with a virus scan and expiring download links. |
| **Phase 7** | ✅ Done | CSV import and export, saved views (saved filters), bulk actions and duplicate merge. Mobile screens for these exist but were not checked on this machine. |
| **Phase 8** | ✅ Done | Reports: dashboard figures and tables by stage, source, month, conversion and agent. |
| **Phase 9** | ✅ Done | Privacy requests, automatic data clean-up (retention), organisation settings, onboarding and help, an app version check, and an account deletion request. Mobile help screen exists but was not checked on this machine. |
| **Phase 10** | 🟡 Started | Security hardening: local backup, restore drill, health monitor, security checks, MFA key rotation, staging TLS config and runbooks are done. Penetration test, real server deployment, offsite backups and outside checks are still to do. |
| **Phase 11+** | 🔜 Next | Staging, UAT, beta and release. |

---

## 🧩 What the Product Does Today

### For Real-Estate Agents (Mobile App)
- **Capture leads** from phone calls and walk-ins
- **Track each lead** by stage: New → Interested → Visited → Negotiation → Converted or Lost
- **Schedule follow-ups** so no enquiry goes stale
- **Schedule site visits**, link a property and record the result
- **See the Home screen** for overdue work, tasks due today and upcoming visits
- **Upload files** (photos, documents) for leads and properties
- **Ask for account deletion** from the Help screen (sent to an Admin for handling)

### For Admins and Managers (Web Dashboard)
- **Manage users and teams** with roles: Admin, Manager, Agent
- **See every lead** on the pipeline board and in a searchable list
- **Follow the audit trail** of who changed what and when
- **Manage properties** with location, price, status and linked leads
- **Upload and download files** safely with short-lived signed links
- **Import leads from a CSV file** and fix bad rows before import
- **Export leads, follow-ups and visits** to CSV
- **Save views and run bulk actions** (assign, change stage, add or remove tags)
- **Merge duplicate leads** and keep one clean record
- **See reports**: dashboard figures and tables by stage, source, month, conversion and agent
- **Run the organisation settings** (Phase 9):
  - Business name, timezone and currency
  - How long to keep old Lost or archived leads (retention), 1 to 120 months
  - Whether a Lost move needs a reason
  - Round-robin assignment for new leads (Off, whole organisation, or by source)
  - Support contact and help text
  - Two people cannot overwrite each other by mistake: a stale save is refused with a clear message
- **Handle privacy requests** (Phase 9):
  - Record a request: access, export, correction, erasure, do-not-contact, grievance or nomination
  - Set a status and an outcome. The due date is 30 days after the request
  - **Completing an erasure request** deletes the matching leads, their files and their history
  - **Completing a do-not-contact request** marks matching leads as do-not-contact and withdraws consent
- **Keep data only as long as needed** (Phase 9):
  - A daily job erases Lost and archived leads older than the retention period
  - Each clean-up writes an audit record with counts, but no contact details
- **Get a version check** (Phase 9):
  - The app asks the server whether its version is still supported
  - An old version gets an update message, a support contact and a help link
- **See onboarding and help** (Phase 9):
  - A Help page lists quick-start steps, the support contact, the help site and the app version
  - If an update is needed, the Help page shows the update message

### For Customers and Account Holders (Phase 9)
- **A public account deletion page** (`/account-deletion`) explains how to ask for account and data deletion from the mobile app or by email
- **A signed-in user can request deletion** from the mobile Help screen. The request goes to an Admin as an erasure privacy request. A user can have only one open request at a time

### Sign-in, sessions and lead journey (UX upgrade)
- **Sign in with email and password only.** `POST /api/v1/auth/login` takes an optional `organizationSlug`. When it is omitted, the server resolves the workspace from the email and password. When one email and password match more than one active workspace, the server asks the client to choose (after the password is checked) and returns only the workspaces where it matched through `POST /api/v1/auth/workspace`.
- **Two-factor authentication is optional.** New, invited, trial and demo accounts sign in with email and password only. MFA stays available from Help > Security on web (`/mfa-enrol`) and Profile on mobile. Accounts that are explicitly set to `mfa_required` or that have an active MFA credential still get the MFA challenge.
- **Sessions fit a working day.** Refresh sessions default to 14 days on web and 30 days on mobile (`crm.auth.refresh-token-ttl-web-days` and `crm.auth.refresh-token-ttl-mobile-days`). Rotation, revocation, one-device sign-out and all-device sign-out are unchanged. A network failure never clears a valid session; only a real 401/403 from the server does.
- **Invitations finish in one step.** Accepting an invitation sets the password, creates the session and lands on Home. The workspace is resolved from the token, so the invited agent never types an organisation slug.
- **Invitation links open the app.** Android App Links (`https://<host>/accept-invitation?token=...`) and iOS Universal Links are configured. The web page stays as the fallback and has an "Open in app" link. Domain files, fingerprints and build steps are in [docs/runbooks/app-links.md](docs/runbooks/app-links.md).
- **Mobile device unlock.** The app hides its content in the app switcher and, after 5 minutes away, asks for device biometrics or PIN, pattern or password (`local_auth`). This is local device unlock, not server-side MFA. If device authentication is cancelled or unavailable, "Use password instead" falls back to the normal sign-in.
- **Lead journey tracker.** `GET /api/v1/leads/{id}/journey` returns a read-only presentation model built from real follow-ups and site visits. Statuses (`DONE`, `CURRENT`, `UPCOMING`, `OVERDUE`, `RESCHEDULED`, `MISSED`, `CANCELLED`) are computed on the server in the organisation timezone so web and mobile agree. Lead detail shows a "Next action" tracker above the activity notes.

### Key Features
- **One private space per business**: Every real-estate business sees only its own data
- **Database-level separation**: PostgreSQL row-level security blocks access to another business's rows
- **File safety**: Type check by file content, virus scan, 20 MB limit and expiring download links
- **Audit trail**: The log cannot be edited by the running app
- **Settings are safe to change**: Optimistic locking (a version check on save) stops silent overwrites

---

## 🧪 What the End-to-End Journeys Check

The Playwright journeys drive the real web app in a browser against a fresh stack. All 10 journeys plus the offline PWA shell check pass on a fresh stack.

| Journey | What it proves |
|---------|----------------|
| **1** | The first Admin signs in with email and password only, turns on optional MFA from Help > Security, creates a team, invites an Agent and a Manager; both accept their invitation, land on Home and the Admin signs in again with the MFA code |
| **2** | An Agent adds a lead, gets a duplicate warning for the same phone, and schedules a follow-up |
| **3** | The Agent completes a follow-up, schedules a site visit, records the visit outcome, converts the lead and sees the timeline |
| **4** | The Agent marks a lead Lost with a reason, and a Manager reopens it |
| **5** | A Manager creates, reads, edits and archives a property; an Agent uploads a PDF to a lead, downloads the signed file and deletes it |
| **6** | A CSV import keeps good rows, reports a bad row, skips a duplicate and imports the rest |
| **7** | When an Admin deactivates a user, that user is cut off on the next page and on a direct link |
| **8** (Phase 9) | An Admin updates organisation settings, reloads the page and sees the saved values |
| **9** (Phase 9) | An Admin adds a lead, creates an erasure privacy request for its phone, completes it, and the lead is gone from search |
| **10** (Phase 9) | The public version check says an old app must update and a current app does not; a bad platform is refused; `/account-deletion` is public and `/help` needs sign-in; the Help page shows onboarding, support contact and the update notice |

---

## 🔜 What Is Still Left

| Item | Status | What it means for the business |
|------|--------|--------------------------------|
| **Phase 10: hardening, staging and release** | Local part complete; external items open | Local backup, restore drill, health monitor, security checks, runbooks, MFA key rotation, staging Compose/nginx/Caddy config, staging check script and read-load script are done. Still left (needs a human): penetration test by an outside tester, HTTPS/HSTS on a real server (deploy staging), encrypted offsite backups, external monitoring and log storage, release-tag image scan run on a real tag (CI job ready), mobile device checks, accessibility audit, load/soak runs, lawyer review, product identifiers and store accounts. Plans: `docs/phase-10/PHASE_10_REPORT.md`, `docs/phase-11/PHASE_11_PLAN.md`, `docs/phase-12/RELEASE_CHECKLIST.md`, `docs/phase-13/LAUNCH_PLAN.md` |
| **Local load and soak check** | Passed (small local run) | `bash infra/scripts/run-load-soak.sh` ran on a fresh isolated stack with 0 errors: 10 concurrent users for 20 s and 5 concurrent users for 60 s (p95 reads 39.7 ms, writes 49.9 ms at peak). Still open: the full staging run with a realistic dataset, 100 concurrent users and a 24 to 72 hour soak. See `docs/phase-11/LOAD_SOAK_REPORT.md` |
| **Mobile app / Android release** | Signed local build works; device and Play steps open | Flutter 3.50.4 and Dart 3.14.4 pass format, analyze and 30 tests locally. The Android release is set up: app ID `com.realestateleadcrm.app`, label `Real Estate CRM`, version `1.0.0+1`, release signing from ignored `key.properties`, launcher and adaptive icons, HTTPS-only network config, sign-in gate, token refresh and sign-out. `bash mobile/tool/build_android_release.sh https://<api-host>/api/v1` builds a signed `.aab` and `.apk` (checked with the placeholder `https://crm.example.com/api/v1`). Still open: rebuild with the real HTTPS API URL, test on real Android phones, capture Play screenshots, and upload from the Play Console. Runbook: `docs/runbooks/android-play-release.md` |
| **Phase 9 E2E for the mobile deletion request** | Not covered by a browser journey | The web journey checks that the public account deletion page opens without sign-in. The mobile "Request account deletion" button is covered by a mobile widget test that now passes locally, but not by a browser journey |
| **Help page update notice in the E2E run** | Partly mocked | Journey 10 checks the real version check through the server. It checks the Help page update message with a mocked response, because the demo stack has no support contact or help URL set |
| **Retention job run** | Tested directly, not by the clock | The daily clean-up was tested by calling it directly. It was not tested by waiting for the daily schedule to fire |
| **Graphical charts** | Not built | Reports are tables only. No chart library was added |

---

## 🗂 Repository Map

| Path | What it is |
|------|-----------|
| `backend/` | Server: Spring Boot 4.2.1 API (Java 25, Maven, PostgreSQL, Flyway, 16 migrations) |
| `web/` | Web dashboard: React 19 + Vite 8 + TypeScript 6 |
| `mobile/` | Mobile app: Flutter 3.50.4 (Riverpod, go_router, generated API client) |
| `contracts/` | OpenAPI 3.1 contract (v0.1.0, 80 paths / 110 operations) |
| `design/` | Design tokens, generator, README |
| `docs/` | Requirements, security, decisions and phase reports |
| `infra/` | Docker Compose, nginx config and scripts |

---

## 🚀 Quick Start (Docker Compose)

The easiest way to run everything locally:

```bash
# 1. Copy fake local values (change them on shared machines)
cp .env.example .env

# 2. Start all services
docker compose --env-file .env -f infra/compose/docker-compose.yml up --build
```

- **Web + API**: http://localhost:8080 (API at `/api/v1`, `/actuator` blocked)
- The API container runs database migrations at start (16 migrations, schema phase 10)
- Services: PostgreSQL, ClamAV (virus scan), API, Web (nginx). SeaweedFS is an optional `storage` Compose profile and is not started by default; attachments live on the private `files-data` volume.
- Email: leave `MAIL_HOST` empty locally (invite links are returned to the Admin); set `MAIL_*` in `.env` for SMTP, and the `prod` profile requires a real SMTP host and sender.

---

## 💻 Run Each App Separately

### Backend (Spring Boot)

```bash
cd backend
./mvnw verify                    # Run all tests (Spotless, Error Prone, tests, build)
```

Start the server:
```bash
cd backend
DB_URL=jdbc:postgresql://localhost:5432/crm \
DB_USERNAME=crm_app \
DB_PASSWORD=change-me-local-only \
DB_MIGRATION_USERNAME=crm_owner \
DB_MIGRATION_PASSWORD=change-me-local-only \
  ./mvnw spring-boot:run -Dspring-boot.run.profiles=local
```

**Key endpoints:**
- Health: `GET /actuator/health`
- Auth: `POST /api/v1/auth/login` (email + password; optional `organizationSlug`), `POST /api/v1/auth/workspace`, `POST /api/v1/auth/refresh`, `POST /api/v1/auth/invitations/accept` (returns a session)
- Lead journey: `GET /api/v1/leads/{id}/journey`
- Leads: `GET/POST /api/v1/leads`
- Properties: `GET/POST /api/v1/properties`
- Files: `POST /api/v1/attachments`
- Phase 9: `GET/PATCH /api/v1/settings`, `GET/POST /api/v1/privacy-requests`, `PATCH /api/v1/privacy-requests/{id}`, public `GET /api/v1/app-config`, `POST /api/v1/me/deletion-request`

### Web (React/Vite)

```bash
cd web
npm ci
npm run dev                      # http://localhost:5173, API proxied to localhost:8080
npm run format:check && npm run lint && npm run typecheck && npm test && npm run build
```

### Mobile (Flutter)

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1
```

> **Note:** Mobile checks run locally with Flutter 3.50.4 and Dart 3.14.4. Device unlock (`local_auth`), App Links / Universal Links verification (needs the real web host and its two `/.well-known/` files, see [docs/runbooks/app-links.md](docs/runbooks/app-links.md)) and screen-reader checks still need a real Android or iOS device.

### Phase 10 Local Hardening Checks

```bash
bash infra/scripts/backup.sh                  # back up database and files to backups/<time>/ (prunes copies older than BACKUP_RETENTION_DAYS; optional encrypted BACKUP_OFFSITE_CMD)
bash infra/scripts/restore-drill.sh           # restore the newest backup in a separate stack and compare
bash infra/scripts/monitor.sh                 # health, disk, backup age and token scan (use --watch to repeat)
bash infra/scripts/security-check.sh          # local security evidence (add --rate-limit to probe login limits)
bash infra/scripts/run-load-soak.sh           # small local load/soak check on a fresh isolated stack (results: docs/phase-11/LOAD_SOAK_REPORT.md)
```

After staging is deployed behind HTTPS (see `docs/runbooks/staging-deploy.md`):

```bash
bash infra/scripts/staging-check.sh https://<staging-host>
K6_BASE_URL=https://<staging-host> K6_ORG=... K6_EMAIL=... K6_PASSWORD='...' \
  k6 run infra/loadtest/read-load.js
```

Runbooks: `docs/runbooks/backup-and-restore.md`, `docs/runbooks/monitoring-and-alerts.md`, `docs/runbooks/server-hardening.md`, `docs/runbooks/key-rotation.md`, `docs/runbooks/staging-deploy.md`, `docs/runbooks/performance-and-soak-test.md`.

### End-to-End Tests (Playwright)

```bash
bash infra/scripts/run-e2e.sh
```

The script starts a fresh, separate Compose stack on port 18080, waits for the virus scanner to be ready, creates the first Admin, and runs all 10 journeys plus the offline PWA shell check. It removes the stack and its data when it ends. If Chromium is missing, run `cd web && npx playwright install chromium` once. On a slow or offline network, run `CLAMAV_NO_FRESHCLAMD=true bash infra/scripts/run-e2e.sh` to use the virus signatures baked into the scanner image.

---

## 📋 Prerequisites

| Tool | Version | Needed For |
|------|---------|-----------|
| Java (Temurin) | 25 LTS | Backend |
| Docker + Compose v2 | Latest | Local stack, database tests, E2E |
| Node.js | 26.15.1 LTS | Web |
| npm | Latest | Web |
| Flutter | 3.50.4 | Mobile |
| Dart | 3.14.4 | Mobile |
| Python | 3.12 | Token generator, OpenAPI checks |
| Git | Latest | Version control |

---

## 🔒 Security and Privacy Highlights

- **Row-level security** on 29 tenant tables (PostgreSQL RLS)
- **Composite foreign keys** stop links between rows of different businesses
- **Least-privilege database roles**: `crm_app` (running app), `crm_owner` (migrations), `crm_platform` (platform tasks)
- **File uploads**: Type check by content, virus scan (ClamAV), 20 MB limit, image metadata stripped, encrypted at rest (AES-256-GCM)
- **Document clean-up**: export files removed after 7 days; import source removed after the job; import errors removed after 30 days
- **Sessions**: refresh sessions end after 15 minutes idle; web and mobile sign out after 15 minutes of inactivity; Security page (web) and Devices and sessions screen (mobile) list active devices, revoke one device, or sign out all devices
- **Mobile**: tokens in secure storage, sign-out clears tokens, backups disabled, screenshots blocked, HTTPS only in release
- **CRM security parity review**: `docs/security/crm-security-parity.md`
- **Access logs**: query strings stripped, so signed download signatures are never logged
- **Privacy page**: public `/privacy-policy` and `/account-deletion` pages for store compliance; see `docs/security/data-storage.md`
- **Expiring download links**: Signed URLs valid for 15 minutes
- **Audit trail**: Append-only log; the running app cannot edit it
- **Privacy erasure**: Deletes matching leads, files and history; the audit log keeps counts without contact details
- **No secrets in the repo**: `.env` is ignored and `.env.example` holds fake values only

---

## 📁 Phase Reports

Detailed write-ups for each phase:

| Phase | Report | Key Deliverables |
|-------|--------|-----------------|
| 0-1 | `docs/phase-0/PHASE_0_REPORT.md`, `docs/phase-1/PHASE_1_REPORT.md` | Foundation, tenancy |
| 2 | `docs/phase-2/` | Identity, access control |
| 3 | `docs/phase-3/PHASE_3_REPORT.md` | Lead lifecycle (add, edit, assign, archive, restore, delete, notes, contacts, timeline) |
| 4 | `docs/phase-4/PHASE_4_REPORT.md` | Pipeline board (Kanban), audit trail |
| 5 | `docs/phase-5/PHASE_5_REPORT.md` | Follow-ups, site visits, reminders, Home screen |
| 6 | `docs/phase-6/PHASE_6_REPORT.md` | Properties, file storage with virus scan |
| 7 | `docs/phase-7/PHASE_7_REPORT.md` | CSV import/export, saved views, bulk actions, duplicate merge |
| 8 | `docs/phase-8/PHASE_8_REPORT.md` | Dashboard figures and reports (tables, period filter, drill-down links) |
| 9 | `docs/phase-9/PHASE_9_REPORT.md` | Privacy requests, retention, settings, help/onboarding, app version check, E2E journeys |
| 10 | `docs/phase-10/PHASE_10_REPORT.md` | Local backup, restore drill, monitoring, security checks, MFA key rotation, staging config, hardening runbooks, human/outside-tester list (local part complete; external items open) |
| Android release | `docs/runbooks/android-play-release.md` | Signed Play Store build steps, store assets, Data Safety checklist and remaining owner actions |
| 11 | `docs/phase-11/PHASE_11_PLAN.md` | Staging, UAT and beta plan (needs hosting and pilot users) |
| 12 | `docs/phase-12/RELEASE_CHECKLIST.md` | Release gate, production deploy, store release checklist |
| 13 | `docs/phase-13/LAUNCH_PLAN.md` | Commercial launch, onboarding, exit and support plan |

---

## 🧪 Quality Gates

Run these checks before submitting code:

```bash
# Backend: format, Error Prone, tests, jar
cd backend && ./mvnw -B -ntp verify

# Web: format, lint, types, tests, build
cd web && npm run format:check && npm run lint && npm run typecheck && npm test && npm run build

# Mobile: format, analyze, tests
cd mobile && dart format --output=none --set-exit-if-changed lib test && flutter analyze && flutter test

# E2E: Playwright journeys
bash infra/scripts/run-e2e.sh
```

---

## ⚙️ Configuration

Backend environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `DB_URL` | — | PostgreSQL connection URL |
| `DB_USERNAME` | `crm_app` | Runtime login |
| `DB_PASSWORD` | — | Runtime password |
| `DB_MIGRATION_USERNAME` | `crm_owner` | Migration login |
| `DB_MIGRATION_PASSWORD` | — | Migration password |
| `SERVER_PORT` | 8080 | API port |
| `STORAGE_DIR` | — | File storage directory |
| `STORAGE_MAX_SIZE_BYTES` | 20MB | Max upload size |
| `APP_UPDATE_MESSAGE` | Built-in message | Message shown when an app must update (optional) |
| `APP_HELP_URL` | Empty | Help site link in the app config (optional) |
| `APP_SUPPORT_CONTACT` | Empty | Support contact in the app config (optional) |
| `RETENTION_CRON` | `0 30 2 * * *` (02:30 UTC daily) | When the retention clean-up runs (optional) |
| `CRM_AUTH_REFRESHTOKENTTLWEBDAYS` | `14` | Web refresh session lifetime in days (`crm.auth.refresh-token-ttl-web-days`) |
| `CRM_AUTH_REFRESHTOKENTTLMOBILEDAYS` | `30` | Mobile refresh session lifetime in days (`crm.auth.refresh-token-ttl-mobile-days`) |

---

## 📚 More Documentation

- **Master Plan**: `docs/MASTER_PLAN.md` (requirement IDs, tests, phases)
- **Requirements**: `docs/requirements/requirements.md`
- **Design**: `docs/design/erd.md`, `docs/design/wireframes.md`
- **Security**: `docs/security/`, `docs/privacy/data-inventory.md`
- **Decisions**: `docs/adr/README.md`
- **CI & Branch Protection**: `docs/runbooks/ci-and-branch-protection.md`

---

## 🏷️ Version

- **Current phase**: Phase 10 started (local hardening and code follow-ups done; staging deploy needs a host); Phases 0-9 complete (round-robin assignment, Phase 6 report and Phase 12/13 draft docs also done)
- **Schema version**: Migration 16, schema_phase `'10'`
- **Backend tests**: 138 (including the 50,000-row import job)
- **Web tests**: 45 (13 files)
- **Mobile**: Android release build ready (version 1.0.0, app ID `com.realestateleadcrm.app`, signed `.aab`/`.apk` via `mobile/tool/build_android_release.sh`, icons and Play graphics, sign-in gate, token refresh and sign-out); local format, analyze and 30 tests pass; rebuild with the real API URL and real-device checks before upload
- **E2E journeys**: 10 in the suite (1, 2, 3, 4, 5, 6, 7, 8, 9, 10); all 10 pass on a fresh Compose stack
