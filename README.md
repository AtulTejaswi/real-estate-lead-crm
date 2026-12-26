# Real Estate Lead Management CRM

A multi-tenant CRM (Customer Relationship Management) app built for real-estate businesses. Agents use a mobile app, admins and managers use a web dashboard, and everything connects to a Spring Boot API backed by PostgreSQL.

**The goal: no enquiry is left without a next action.**

---

## 📊 Current Status (Phase 9 Backend, Web & Mobile)

| Phase | Status | What was built |
|-------|--------|----------------|
| **Phase 0-2** | ✅ Done | Tenancy, identity, access control, user/team management |
| **Phase 3** | ✅ Done | Full lead lifecycle (CRUD, assign, archive, restore, delete, notes, contacts, timeline) |
| **Phase 4** | ✅ Done | Pipeline board (Kanban), audit events, settings |
| **Phase 5** | ✅ Done | Follow-ups, site visits, in-app reminders, Home screen |
| **Phase 6** | ✅ Done | Property records, lead→property links, file uploads with malware scan |
| **Phase 7** | ✅ Done | CSV import/export jobs, saved views, bulk actions, duplicate merge (mobile screens unverified locally) |
| **Phase 8** | ✅ Done | Dashboard figures and reports (by stage, by source, monthly trend, conversion cohorts, agent performance) |
| **Phase 9** | ✅ Done | Privacy requests, retention job, organisation settings, onboarding, help, app version check (mobile unverified locally) |
| **Phase 10+** | 🔜 Next | Hardening, staging and release |

---

## 🧩 What This App Does

### For Real-Estate Agents (Mobile)
- **Capture leads** from phone enquiries and walk-ins
- **Track every lead** with a clear status (New → Interested → Visited → Negotiation → Converted/Lost)
- **Schedule follow-ups** so no enquiry goes stale
- **Schedule site visits** with property links and outcome tracking
- **View the Home screen** for overdue items, today's tasks, and upcoming visits
- **Upload files** (photos, documents) linked to leads and properties

### For Admins & Managers (Web Dashboard)
- **Manage users and teams** with role-based access (Admin, Manager, Agent)
- **View pipeline board** showing all leads by stage (Kanban)
- **Track activities** with a full audit trail
- **Manage properties** with location, price, status, and linked leads
- **Upload and download files** securely with expiring signed links
- **Generate reports**: dashboard figures and tables by stage, by source, monthly trend, conversion cohorts and per-agent performance
- **Manage settings, privacy requests and help**: organisation settings, privacy request handling with lead erasure, onboarding/help page, app version notice

### Key Features
- **Multi-tenant**: Each real-estate business gets its own isolated data space
- **Row-level security**: PostgreSQL enforces data isolation at the database level
- **File security**: Type-checking by content (not just extension), malware scanning, 20MB limit, expiring download links
- **Property linking**: Leads can be linked to properties they're interested in

---

## 🗂 Repository Map

| Path | What it is |
|------|-----------|
| `backend/` | Spring Boot 4.2.1 API (Java 25, Maven, PostgreSQL, Flyway, 13 migrations) |
| `web/` | React 19 + Vite 8 + TypeScript 6 web console |
| `mobile/` | Flutter 3.50.4 app (Riverpod, go_router, generated Dart API client) |
| `contracts/` | OpenAPI 3.1 contract (v0.1.0, 80 paths / 110 operations) |
| `design/` | Design tokens, generator, README |
| `docs/` | Requirements, security, ADRs, phase reports |
| `infra/` | Docker Compose, nginx config, scripts |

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
- The API container runs Flyway migrations at start (13 migrations, schema phase 9)
- Services: PostgreSQL, SeaweedFS (storage), ClamAV (malware scan), API, Web (nginx)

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
- Auth: `POST /api/v1/auth/login`
- Leads: `GET/POST /api/v1/leads`
- Properties: `GET/POST /api/v1/properties`
- Files: `POST /api/v1/attachments`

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

> **Note:** Flutter is not installed on this machine. Mobile code exists but is unverified locally.

---

## 📋 Prerequisites

| Tool | Version | Needed For |
|------|---------|-----------|
| Java (Temurin) | 25 LTS | Backend |
| Docker + Compose v2 | Latest | Local stack, migration tests |
| Node.js | 26.15.1 LTS | Web |
| npm | Latest | Web |
| Flutter | 3.50.4 | Mobile |
| Dart | 3.14.4 | Mobile |
| Python | 3.12 | Token generator, OpenAPI checks |
| Git | Latest | Version control |

---

## 🔒 Security Highlights

- **Row-level security** on 28 tenant tables (PostgreSQL RLS)
- **Composite foreign keys** prevent cross-tenant data leaks
- **Least-privilege roles**: `crm_app` (runtime), `crm_owner` (migrations), `crm_platform` (platform ops)
- **File uploads**: Content-type sniffing by magic bytes, malware scan (ClamAV), 20MB limit, image metadata stripping
- **Expiring download links**: HMAC-SHA256 signed URLs with 15-minute TTL
- **Audit trail**: Append-only audit log, append-only for runtime role
- **No secrets in repo**: `.env` ignored, `.env.example` has fake values only

---

## 📁 Phase Reports

Detailed documentation for each phase:

| Phase | Report | Key Deliverables |
|-------|--------|-----------------|
| 0-1 | `docs/phase-0/PHASE_0_REPORT.md`, `docs/phase-1/PHASE_1_REPORT.md` | Foundation, tenancy |
| 2 | `docs/phase-2/` | Identity, access control |
| 3 | `docs/phase-3/PHASE_3_REPORT.md` | Lead lifecycle (CRUD, assign, archive, restore, delete, notes, contacts, timeline) |
| 4 | `docs/phase-4/PHASE_4_REPORT.md` | Pipeline board (Kanban), audit events, settings |
| 5 | `docs/phase-5/PHASE_5_REPORT.md` | Follow-ups, site visits, reminders, Home screen |
| 6 | _Pending write-up_ | Properties, file storage with malware scan |
| 7 | `docs/phase-7/PHASE_7_REPORT.md` | CSV import/export, saved views, bulk actions, duplicate merge |
| 8 | `docs/phase-8/PHASE_8_REPORT.md` | Dashboard figures and reports (tables, period filter, drill-down links) |
| 9 | `docs/phase-9/PHASE_9_REPORT.md` | Privacy requests, retention, settings, help/onboarding, app version check |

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

---

## 📚 More Documentation

- **Master Plan**: `docs/MASTER_PLAN.md` (binding requirement IDs, tests, phases)
- **Requirements**: `docs/requirements/requirements.md`
- **Design**: `docs/design/erd.md`, `docs/design/wireframes.md`
- **Security**: `docs/security/`, `docs/privacy/data-inventory.md`
- **Decisions**: `docs/adr/README.md`
- **CI & Branch Protection**: `docs/runbooks/ci-and-branch-protection.md`

---

## 🏷️ Version

- **Current phase**: Phase 9 (Privacy, retention, settings, onboarding, help and app version check)
- **Schema version**: Migration 13, schema_phase `'9'`
- **Backend tests**: 128 (including the 50,000-row import job)
- **Web tests**: 44 (13 files)
- **Mobile**: Phase 9 help screen and account deletion request added; Flutter/Dart not installed locally so mobile checks were not run
- **E2E journeys**: 9 in the suite (1, 2, 3, 4, 6, 7, 8, 9, 10); all 9 pass on a fresh Compose stack