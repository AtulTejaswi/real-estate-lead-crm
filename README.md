# Real Estate Lead Management CRM

Multi-tenant CRM for real-estate businesses: Flutter mobile app for agents, React web console for admins and managers, Spring Boot API, PostgreSQL. Goal: no enquiry is left without a next action.

**Status: Phase 2 (tenancy, identity and access) is complete (tag `v2.0.0`). Phase 3 (leads), Phase 4 (pipeline and timeline: Kanban board, notes with corrections, contact logs, audit for assignments, reopens and settings) and Phase 5 (follow-ups, site visits, in-app reminders and Home screen) are implemented with tests. Playwright journeys 1, 2, 3, 4 and 7 pass on the Compose stack. See `docs/phase-3/PHASE_3_REPORT.md`, `docs/phase-4/PHASE_4_REPORT.md` and `docs/phase-5/PHASE_5_REPORT.md` for scope, open items and unverified mobile checks. Phase 6 (properties and files) is next.**

## Repository map

| Path | What it is |
|---|---|
| `docs/MASTER_PLAN.md` | Master plan (binding requirement IDs, tests, phases). Revision 1.1 records the owner-approved changes (ADR-0004, ADR-0005, D1-D3). |
| `AI_Agent_Master_Prompt.md` | Working rules for the coding agent. |
| `backend/` | Spring Boot 4.2.1 API (Java 25, Maven wrapper, Error Prone with `-Werror`, Spotless, Flyway, PostgreSQL). Module packages from plan section 11; only `shared` has code in Phase 1. |
| `web/` | React 19 + Vite 8 + TypeScript 6 web console shell (react-router, TanStack Query, generated OpenAPI client). |
| `mobile/` | Flutter 3.50.4 app shell (go_router, Riverpod, `material_ui` 1.14, Android/iOS platform folders, generated Dart client in `mobile/packages/crm_api`). |
| `contracts/openapi.yaml` | OpenAPI 3.1 contract (v0.1.0, 80 paths / 110 operations / 132 schemas). |
| `design/` | Design tokens (`tokens.json`), generator and README. |
| `infra/compose/docker-compose.yml` | Local stack: db, storage (SeaweedFS), clamav, api, web (nginx edge). |
| `infra/nginx/local-web.conf` | Edge server block: SPA, `/api` proxy, `/actuator` blocked, security headers, rate limits. |
| `infra/scripts/` | `validate_openapi.py`, `check-planted-secret.sh`, `check-licences.py`. |
| `.github/workflows/ci.yml` | CI jobs: backend, web, mobile, e2e (Playwright journeys 1 and 7 on Compose), generated files, security. |
| `docs/` | Requirements, design, security, privacy, ADRs, runbooks, phase reports. |
| `CHANGELOG.md` | Change history. |

## Prerequisites (pinned versions)

- Java 25 LTS (Temurin) and Docker with Compose v2 (local stack and Flyway migration test).
- Node.js 26.15.1 LTS with npm (web).
- Flutter 3.50.4 / Dart 3.14.4 (mobile), plus Android SDK or Xcode for device builds.
- Python 3.12 with PyYAML (token generator, OpenAPI and licence checks).
- Git.

## Run the local stack (Compose)

```bash
cp .env.example .env            # fake local values; change them on shared machines
docker compose --env-file .env -f infra/compose/docker-compose.yml up --build
```

- Web console and API through nginx: http://localhost:8080 (API under `/api/v1`; `/actuator/*` returns 404 through the edge).
- The api container starts after PostgreSQL is healthy and runs Flyway migrations as `crm_owner` at start. The API itself connects as `crm_app`, which is subject to row-level security.
- On a fresh data volume, `infra/postgres/init/01-roles.sh` creates the runtime logins `crm_app` and `crm_platform` (no superuser, no `BYPASSRLS`) using `CRM_APP_DB_PASSWORD` and `CRM_PLATFORM_DB_PASSWORD` from `.env`. An existing volume from Phase 1 does not have these logins: recreate the volume (`docker compose --env-file .env -f infra/compose/docker-compose.yml down -v`) or create the logins by hand before you start the stack again.
- `storage` and `clamav` start with the stack but are not called by the API until Phase 6.

## Run each app without Compose

### Backend

```bash
cd backend
./mvnw verify                    # Spotless check, Error Prone, tests, jar (Windows: mvnw.cmd verify)
DB_URL=jdbc:postgresql://localhost:5432/crm \
DB_USERNAME=crm_app \
DB_PASSWORD=change-me-local-only \
DB_MIGRATION_USERNAME=crm_owner \
DB_MIGRATION_PASSWORD=change-me-local-only \
  ./mvnw spring-boot:run -Dspring-boot.run.profiles=local
```

- Health: `GET /actuator/health`, `/actuator/health/liveness`, `/actuator/health/readiness` (readiness includes the database). Only `health` and `info` are exposed.
- Error format: RFC 9457 Problem Details with `traceId`; validation errors return 422 `validation_failed`.
- The migration test (`FlywayMigrationTest`), the row-level security and isolation tests (`RowLevelSecurityTest`, `TenantIsolationTest`), the authorisation matrix (`AuthorizationMatrixTest`), contract validation (`ContractTest`) and the bootstrap integration test (`BootstrapAdminTest`) use Testcontainers and need a running Docker daemon. Without Docker they are skipped (reported as skipped, not passed).
- First Admin (AUTH-02): a fresh install has no usable account. Create the first Admin once with the `bootstrap` profile. It refuses to run when an organisation already exists. The password is prompted twice on an interactive console, or read as the first line of stdin with `--password-stdin`. It is checked by the password rules (12 to 128 characters, common passwords blocked) and stored as Argon2id. The command runs without an HTTP server and exits 0 on success and 1 on failure.

```bash
# From the built jar (run migrations first or let the command run them)
cd backend && ./mvnw -B -ntp -DskipTests package
DB_URL=jdbc:postgresql://localhost:5432/crm \
DB_MIGRATION_USERNAME=crm_owner DB_MIGRATION_PASSWORD=change-me-local-only \
  java -Duser.timezone=UTC -jar target/crm-api-0.1.0-SNAPSHOT.jar \
  --spring.profiles.active=bootstrap --org-name="Example Realty" --org-slug=example-realty \
  --admin-name="Asha Rao" --admin-email=asha@example.test --password-stdin < /path/to/password-file

# Through Compose (stack database service; pipe the password on stdin)
docker compose --env-file .env -f infra/compose/docker-compose.yml run --rm -T api \
  --spring.profiles.active=bootstrap --org-name="Example Realty" --org-slug=example-realty \
  --admin-name="Asha Rao" --admin-email=asha@example.test --password-stdin < /path/to/password-file
```

- Logging: one line per request with `traceId`; `prod` profile uses ECS JSON (`logging.structured.format.console=ecs`).

### Web

```bash
cd web
npm ci
npm run dev                      # http://localhost:5173, /api proxied to http://localhost:8080
npm run format:check && npm run lint && npm run typecheck && npm test && npm run build
```

- Shell screens: sign-in placeholder, Home/Leads/Follow-ups/Properties/Profile placeholders, 404.

### Mobile

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1   # Android emulator; use the host LAN IP on a device
```

- Android targets API 36 (minSdk 24); iOS deployment target is 15.0.
- Identifiers are placeholders (`com.example.crm_mobile`) until D2 (product name) is confirmed. They are not signed and must not be used for a store release.

## Regenerate generated files (commit the result)

```bash
python design/generate_tokens.py --check      # tokens: web/src/styles/generated/tokens.css, mobile/lib/core/theme/tokens.dart
cd web && npm run generate:api                # rebuild the generated web client folder
bash mobile/tool/generate_api.sh              # rebuild mobile/packages/crm_api (downloads OpenAPI Generator 7.28.0)
```

CI runs all three and fails on a diff.

## Quality gates

| Check | Command | CI job |
|---|---|---|
| Backend format, Error Prone, tests, jar | `cd backend && ./mvnw -B -ntp verify` | `backend` |
| Web format, lint, types, tests, build | `cd web && npm run format:check && npm run lint && npm run typecheck && npm test && npm run build` | `web` |
| Mobile format, analyze, tests | `cd mobile && dart format --output=none --set-exit-if-changed lib test && flutter analyze && flutter test` | `mobile` |
| Playwright journeys 1, 2, 3, 4 and 7 | `bash infra/scripts/run-e2e.sh` (fresh isolated `crm-e2e` Compose stack on port 18080; needs `.env`, Docker and Playwright Chromium) | `e2e` |
| Tokens, OpenAPI, generated clients | `python design/generate_tokens.py --check`, `python infra/scripts/validate_openapi.py`, regenerate steps above | `generated` |
| Secret scan and planted-secret test | `bash infra/scripts/check-planted-secret.sh` (needs gitleaks 8.30.1 on `PATH` or `GITLEAKS_BIN`) | `security` |
| Licence check (web) | `python infra/scripts/check-licences.py` (needs `web/node_modules`) | `security` |
| OSV-Scanner, Trivy, SBOM | see `docs/runbooks/ci-and-branch-protection.md` | `security` |

## Configuration and secrets

- No secret is stored in this repository. `.env` is ignored; `.env.example` has fake local values only.
- Backend environment variables: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` (runtime login, default `crm_app`), `DB_MIGRATION_USERNAME`, `DB_MIGRATION_PASSWORD` (migration login, default `crm_owner`), `SERVER_PORT`. Compose also sets `STORAGE_*` and `CLAMAV_*` for later phases.
- App identifiers are placeholders until D2 (product name) is confirmed.

## Documentation

- Phase reports: `docs/phase-0/PHASE_0_REPORT.md`, `docs/phase-1/PHASE_1_REPORT.md`; Phase 2 plan and progress: `docs/phase-2/PHASE_2_PLAN.md`, `docs/phase-2/PHASE_2_PROGRESS.md` (slice S0)
- Requirements: `docs/requirements/requirements.md`, `docs/requirements/decisions.md`, `docs/requirements/dependency-register.md`
- Design: `docs/design/erd.md`, `docs/design/wireframes.md`, `design/README.md`
- Security and privacy: `docs/security/`, `docs/privacy/data-inventory.md`
- Decisions: `docs/adr/README.md`
- CI and branch protection: `docs/runbooks/ci-and-branch-protection.md`
