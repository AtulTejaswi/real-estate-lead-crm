# Phase 1 report: Foundations

Date: 22 December 2026. Scope: Phase 1 only (plan section 12). Phase 2 has not started.
Status: **Complete for review and approval.** Docker and Compose checks were run on 23 December 2026 (section 7). GitHub-hosted CI and mobile device builds were not run locally; see section 4.

## 1. Scope and requirements in scope

Plan section 12, Phase 1 checklist:
- Repository, branch protection, CI for all three apps
- Compose environment; Flyway baseline; error format; logging; health
- Web and mobile shells with theme, routing, generated API client
- Scanners, licence check, SBOM
- Tests: smoke tests, migration on empty database, CI fails on a planted secret
- Exit: a clean machine can run everything from the README

Related plan sections applied: 2.2 (pinned stack, licence rule), 2.3 (decisions), 8.1 (security controls and scans), 10 (Compose, nginx edge, private ports), 11 (repository and module structure), 13.3 (store targets recorded; no feature UI yet), ADR-0004 (plan 8.2 date), ADR-0005 (contract additions), D1-D3 (decided 22 Dec 2026).

No feature requirement IDs (AUTH, LEAD, PIPE, etc.) are implemented in Phase 1; screens are shells marked as placeholders. Those start in Phase 2.

## 2. What was built

| Area | Files | Purpose |
|---|---|---|
| Backend | `backend/pom.xml`, `backend/mvnw`, `backend/mvnw.cmd`, `.mvn/`, `src/main/java/com/example/crm/**` (11 module packages, `CrmApplication`, `shared/web/*`), `src/main/resources/application*.yml`, `db/migration/V1__baseline.sql` | Spring Boot 4.2.1 on Java 25. Error Prone with `-Werror`, Spotless check in `verify`. Baseline migration: `pgcrypto`, `pg_trgm`, `app_metadata`. RFC 9457 Problem Details handler with `traceId` and 422 validation format. `TraceIdFilter`. Health probes (readiness includes DB); only `health,info` exposed. ECS JSON logs in `prod`. Flyway clean disabled. |
| Backend tests | `HealthSmokeTest` (4), `ValidationErrorTest` (4), `FlywayMigrationTest` (1, Testcontainers PostgreSQL 18), `ModuleBoundariesTest` (2, ArchUnit) | Smoke, error format, migration on empty database, module boundaries |
| Web | `web/package.json`, lockfile, `vite.config.ts`, `tsconfig*.json`, `eslint.config.js`, `src/app/*`, `src/features/*`, `src/components/ShellPlaceholder.tsx`, `src/styles/global.css`, `src/styles/generated/tokens.css`, `src/api/client.ts`, `src/api/generated/*`, `src/api/client.test.ts` | React 19.3.1, Vite 8.4.5, TypeScript 6.0.3. Providers (Router, TanStack Query), routing, placeholder pages, generated OpenAPI client (`@hey-api/openapi-ts` 0.99.0), MSW tests, theme tokens imported from the generator |
| Mobile | `mobile/pubspec.yaml`, lockfile, `analysis_options.yaml`, `lib/main.dart`, `lib/app.dart`, `lib/core/theme/{app_theme,tokens}.dart`, `lib/core/router/app_router.dart`, `lib/core/api/api_client.dart`, `lib/features/**`, `android/`, `ios/`, `packages/crm_api/**`, `tool/generate_api.sh`, `test/*` | Flutter 3.50.4 / Dart 3.14.4. `material_ui` 1.14 (Flutter 3.50 deprecates `package:flutter/material.dart`), Riverpod 3.5, go_router 18 (5-tab stateful shell + sign-in), Dio client with Problem Details mapping, generated Dart client (`OpenAPI Generator` 7.28.0, `dart-dio`). Android compile/target API 36, minSdk 24, NDK 28.2.13676358; iOS 15.0 |
| Design tokens | `design/generate_tokens.py`, `design/README.md`, generated `web/src/styles/generated/tokens.css`, `mobile/lib/core/theme/tokens.dart` | Single source `design/tokens.json`; `--check` mode for CI |
| Infrastructure | `infra/compose/docker-compose.yml`, `infra/nginx/local-web.conf`, `backend/Dockerfile`, `backend/.dockerignore`, `web/Dockerfile`, `web/.dockerignore`, `.env.example`, `.gitignore` | Compose stack: PostgreSQL 18, SeaweedFS 4.59, ClamAV 1.5.5, API, nginx-unprivileged edge. Only the edge binds `127.0.0.1:8080`. Edge blocks `/actuator`, adds security headers, CSP, rate limits for auth and API, SPA fallback. Non-root runtime users in both app images. |
| CI and security | `.github/workflows/ci.yml`, `.gitleaks.toml`, `infra/scripts/check-planted-secret.sh`, `infra/scripts/check-licences.py` | Jobs: `backend`, `web`, `mobile`, `generated`, `security`. Security job: gitleaks 8.30.1 (planted-secret test + history), licence check, OSV-Scanner 2.8.1, Trivy 0.77.0 (vuln/secret/misconfig), CycloneDX SBOM artifact |
| Documentation | `README.md`, `CHANGELOG.md`, `design/README.md`, `docs/requirements/decisions.md`, `docs/requirements/dependency-register.md`, `docs/runbooks/ci-and-branch-protection.md`, `docs/phase-1/PHASE_1_REPORT.md`, `docs/MASTER_PLAN.md` (revision 1.1), `docs/adr/0004`, `docs/adr/0005`, `docs/adr/README.md` | Clean-machine run guide, dependency register (purpose, licence, maintenance), CI and branch-protection steps, approved plan changes and accepted ADRs |
| Repository | `.git` (branch `main`, 6 commits), GitHub `AtulTejaswi/real-estate-lead-crm` (private) | Local Git repository with the Phase 0 and Phase 1 work, pushed to GitHub on 22 Dec 2026. Branch protection for `main` is not enabled: the GitHub Free plan does not allow it on private repositories (see the CI runbook) |

Dependencies added are listed with purpose, licence and maintenance status in `docs/requirements/dependency-register.md`. No AGPL dependency is used.

## 3. Checks run (exact commands and results)

Toolchain used locally: JDK 26.0.1 (compiling `--release 25`), temporary Maven 3.9.16, Node 25.2.1 (local system; CI uses 26.15.1), temporary Flutter 3.50.4 / Dart 3.14.4, Python 3.12.4, temporary gitleaks 8.30.1, temporary OSV-Scanner 2.8.1, temporary Trivy 0.77.0.

| Command | Result |
|---|---|
| `cd backend && ./mvnw -B -ntp verify` | **BUILD SUCCESS.** Tests run: 11, Failures: 0, Errors: 0, Skipped: 1 (`FlywayMigrationTest` skipped: Docker daemon not running). Spotless check passed. `target/crm-api-0.1.0-SNAPSHOT.jar` built. |
| `cd web && npm run format:check` | All matched files use Prettier code style (exit 0) |
| `cd web && npm run lint` | exit 0 |
| `cd web && npm run typecheck` | exit 0 |
| `cd web && npm test` | Test Files 2 passed (2), Tests 7 passed (7) |
| `cd web && npm run build` | Built `dist/` (JS 343.96 kB, CSS 7.35 kB), exit 0 |
| `cd web && npm run generate:api` then `git status --porcelain -- web/src/api/generated` | 0 changed files (idempotent) |
| `cd mobile && dart format --output=none --set-exit-if-changed lib test` | 16 files, 0 changed (exit 0) |
| `cd mobile && flutter analyze` | No issues found (exit 0) |
| `cd mobile && flutter test` | 8 tests passed (4 API client, 4 shell) |
| `bash mobile/tool/generate_api.sh` then `git status --porcelain -- mobile/packages/crm_api` | First run changed only `.openapi-generator/FILES` (generator removed `.openapi-generator-ignore` from the list); committed and re-ran: only `FILES` change was then committed, rerun is stable (0 further changes) |
| `python design/generate_tokens.py --check` | OK: generated token files are up to date |
| `python infra/scripts/validate_openapi.py` | 80 paths, 110 operations, 132 schemas; OK: structure checks passed |
| `python infra/scripts/check-licences.py` | 303 packages checked: allowed=299, review=4, forbidden=0, unknown=0; exit 0. Review items: `argparse` (Python-2.0), `caniuse-lite` (CC-BY-4.0), `lightningcss` and `lightningcss-win32-x64-msvc` (MPL-2.0) - all transitive build/test tooling, recorded in the dependency register |
| `GITLEAKS_BIN=... bash infra/scripts/check-planted-secret.sh` | OK: planted secret detected (gitleaks exit 1, as expected); OK: repository secret scan passed (exit 0) |
| `/tmp/tools/osv-scanner.exe scan source --recursive . --format table` | First run: 7 vulnerabilities in dev dependencies (cross-spawn 7.0.6, js-yaml 4.2.0, semver 7.8.4; 1 critical, 5 high, 1 medium). Fixed with npm overrides to 7.1.1 / 4.3.2 / 7.8.6. Rescan: **No issues found**, exit 0 |
| `trivy fs --exit-code 1 --severity CRITICAL,HIGH --scanners vuln,secret,misconfig ... .` | First run: 1 HIGH misconfiguration (DS-0002, no `USER` in `web/Dockerfile`). Fixed with `USER 101`. Rescan: exit 0, 0 failures, 0 secrets, both Dockerfiles 0 misconfigurations |
| `trivy fs --format cyclonedx --output sbom.cdx.json --scanners license ... .` | exit 0; CycloneDX 1.7, 216 components |
| `python -c "import yaml; ..."` on compose and CI files | Both parse as valid YAML |
| `git status --porcelain` after commit | clean working tree |

Defects found and fixed during the phase (not worked around):
- Flutter 3.50 flagged `package:flutter/material.dart` as deprecated: moved to `material_ui` 1.14.0.
- `Serializers` missing in `api_client.dart`: added direct `built_value` dependency and import.
- `prefer_const_constructors` info in `app_theme.dart`: fixed.
- Licence checker initially upper-cased SPDX names and misclassified all packages, then did not flag review licences: fixed; review list now reported.
- `mobile/tool/generate_api.sh` regeneration produced a changed `FILES` list: committed the generator output.
- gitleaks false positive in a README line that mapped the OpenAPI contract file to the generated web client folder (`generic-api-key`): reworded README, no allowlist added.
- OSV-Scanner advisories in dev dependencies: npm overrides added.
- Trivy DS-0002 on `web/Dockerfile`: explicit non-root user added.

## 4. Not done or not verified

| Item | Why | What is needed |
|---|---|---|
| ~~Compose stack start, image builds, API and nginx running together~~ | **Verified 23 Dec 2026** | Section 7: build, `up -d`, health, HTTP edge checks |
| ~~`FlywayMigrationTest` against PostgreSQL 18~~ | **Verified 23 Dec 2026** (1 run, 0 skipped) | Section 7; full `verify`: 11 run, 0 skipped |
| ~~`docker compose config` validation~~ | **Verified 23 Dec 2026** (needs `--env-file .env`) | Section 7 |
| ~~`nginx -t` on `infra/nginx/local-web.conf`~~ | **Verified 23 Dec 2026** inside the web container | Section 7 |
| GitHub Actions workflow execution | No GitHub remote yet; workflow never ran on GitHub | Push to GitHub and confirm all 5 jobs pass; then enable branch protection (`docs/runbooks/ci-and-branch-protection.md` section 2) |
| Branch protection rules on `main` | Needs a GitHub repository and admin access (owner action) | Apply the runbook steps |
| Android APK build, iOS build, 16 KB page-size check, iOS 27 SDK | No Android SDK or Xcode on this Windows machine; Linux CI runs analyzer and widget tests only | First device build in Phase 2/10 with Android SDK and Xcode 26+; confirm 16 KB pages before Play updates (1 Feb 2027) and iOS 27 SDK before April 2027 |
| Trivy scan of Docker images | Images not built | Add image scans in the release pipeline (Phase 10) |
| CI run on pinned local versions (Java 25, Node 26.15.1, Flutter 3.50.4 on PATH) | Local machine has Java 26, Node 25.2.1, Flutter only in a temporary folder | Install the pinned versions locally; CI pins them |

## 5. Risks and notes

- Local tool versions differ from CI (section 3); the build may behave slightly differently on exact pinned versions until CI confirms it.
- TypeScript is pinned to 6.0.3 because typescript-eslint 8.77 rejects TypeScript 7.1.2. Revisit when typescript-eslint supports TypeScript 7.
- OpenAPI Generator 7.28.0 reports OpenAPI 3.1 support as beta and warns about the `LoginResponse` discriminator `mfaRequired` being boolean. Generated Dart code analyzes with warnings only (0 errors) and `mobile/packages/crm_api` is excluded from app analysis.
- `npm overrides` (cross-spawn, js-yaml, semver) must be rechecked when ESLint/TypeScript-ESLint update; OSV-Scanner and Trivy run in CI on every push.
- `material_ui` 1.14 is the new official Material package for Flutter 3.50; watch release notes for API changes.
- Placeholder identifiers (`com.example.crm_mobile`, `crm-api`, `crm-web`, `crm_api`) must not be used for store releases; D2 (product name) is needed before Phase 12.
- ClamAV (GPL-2.0) is a separate container; legal review before distributing the stack to customers is still open (Phase 0 risk).
- The Compose stack and CI are unverified end-to-end until the owner runs them with Docker and on GitHub (section 4).

## 6. Owner actions and recommendation

Owner actions for Phase 1 exit:
1. Create/push the repository to GitHub and enable the branch protection rule from the runbook; confirm all CI jobs pass.
2. Open `http://localhost:8080` to look at the running local stack (Docker verification done 23 Dec 2026, section 7). Stop it with `docker compose --env-file .env -f infra/compose/docker-compose.yml down` when done.
3. Install JDK 25, Node 26.15.1 and Flutter 3.50.4 on the dev machine for parity with CI.
4. Continue D3 (company store accounts and verification) and confirm D2 (product name, domain, identifiers) before store releases.

**Recommendation:** approve the Phase 1 exit and start Phase 2 (Tenancy, identity and access: AUTH-01 to AUTH-09, organisations, teams, users, roles, row-level security, audit log base) after the GitHub check above.

## 7. Docker and Compose verification (23 December 2026)

Docker Desktop was started on the Windows build machine (`Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"`); the daemon was ready in about 20 seconds (Server 28.5.1, Compose v2.40.3, Linux containers). Local `.env` was copied from `.env.example` (ignored by Git).

| Step | Command | Result |
|---|---|---|
| Compose config | `docker compose -f infra/compose/docker-compose.yml config` | **Failed**: `required variable POSTGRES_PASSWORD is missing a value`, because Compose looks for `.env` in `infra/compose`, not the repo root. Fixed by passing `--env-file .env` in README, compose header and error messages. Re-run with `--env-file .env`: exit 0, rendered config has `host_ip: 127.0.0.1`, `published: "8080"`, pinned images |
| Image build | `docker compose --env-file .env -f infra/compose/docker-compose.yml build` | Web image built (`crm-local-web`). API image **failed** in `mvn -DskipTests package`: Error Prone `IllegalAccessError` (missing `--add-exports`) because `.mvn/jvm.config` was excluded by `.dockerignore` and not copied. Fixed: `COPY .mvn .mvn` in `backend/Dockerfile`, removed `.mvn/` from `.dockerignore`, one build step with a BuildKit cache mount at `/root/.m2` instead of `dependency:go-offline` (which took 273 s with no cache). Rebuild: `docker compose ... build api` exit 0, `crm-local-api Built` |
| Migration test | `cd backend && ./mvnw -B -ntp test -Dtest=FlywayMigrationTest` | First run **failed**: `PSQLException: FATAL: invalid value for parameter "TimeZone": "Asia/Calcutta"`. PostgreSQL 18 rejects this legacy JVM zone name at connect time. Fixed: `TimeZone.setDefault(UTC)` at the start of `CrmApplication.main`, Surefire `-Duser.timezone=UTC`, `-Duser.timezone=UTC` in the API container entrypoint. Rerun: Tests run 1, Failures 0, Errors 0, Skipped 0, BUILD SUCCESS |
| Full backend verify | `cd backend && ./mvnw -B -ntp verify` | Tests run 11, Failures 0, Errors 0, Skipped 0 (migration now runs), Spotless check passed, BUILD SUCCESS |
| Start stack | `docker compose --env-file .env -f infra/compose/docker-compose.yml up -d` | First run **failed**: `crm-local-db-1 is unhealthy`. Cause: the PostgreSQL 18 image expects the volume at `/var/lib/postgresql`, not `/var/lib/postgresql/data` (the old path is treated as an unused mount and initdb stops). Fixed the `db-data` mount; `docker compose ... down`, removed the failed `crm-local_db-data` volume, started again: exit 0; db Healthy, api Healthy, web started, storage up, clamav Healthy |
| Containers and ports | `docker compose --env-file .env -f infra/compose/docker-compose.yml ps` | api, clamav, db healthy; storage up; web up. Only `crm-local-web-1` publishes a host port: `127.0.0.1:8080->8080`; all other services show internal ports only |
| API startup and schema | `docker logs crm-local-api-1`; `docker exec crm-local-db-1 psql -U crm_owner -d crm ...` | Flyway validated 1 migration, applied `1 - baseline`, `now at version v1`; `Started CrmApplication in 7.662 seconds`. DB: `flyway_schema_history` = `1\|true`; `app_metadata` = `schema_phase=1`; extensions `pg_trgm, pgcrypto` |
| Edge config | `docker exec crm-local-web-1 nginx -t` | `syntax is ok`, `test is successful` |
| Non-root users | `docker exec crm-local-web-1 id`; `docker exec crm-local-api-1 id` | web `uid=101(nginx)`, api `uid=10001(appuser)` |
| Edge health and SPA | `curl http://localhost:8080/healthz`; `curl http://localhost:8080/`; `curl http://localhost:8080/leads` | `/healthz` 200 `ok`; `/` 200 `text/html` with title `Real Estate CRM`; `/leads` 200 with the SPA `index.html` (client route fallback). Headers on `/`: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Permissions-Policy`, `Content-Security-Policy` |
| Actuator blocked | `curl http://localhost:8080/actuator/health` | 404 HTML from nginx (not proxied) |
| API through edge | `curl http://localhost:8080/api/v1/app-config`; `POST /api/v1/auth/login` with `{}` | Both reach the API and return 404 `application/problem+json` with `code: NOT_FOUND` and a `traceId` (no `/api/v1` controllers exist yet in Phase 1; this proves the proxy and the RFC 9457 error format) |
| Auth rate limit | 8 rapid `POST /api/v1/auth/login` requests | First run: `404 404 404 404 404 503 503` (nginx default status 503). Fixed with `limit_req_status 429;` and `nginx -s reload`; retest: `404 404 404 404 404 404 429 429` |
| API rate limit | 80 parallel `GET /api/v1/app-config` requests | All 404: the requests arrived below the 20 requests/second rate over the test window, so the API-zone limit did not trigger; only the auth-zone 429 is proven. The `/api/` block uses the same directive with `api_limit` |

Defects fixed in this verification: Compose env-file lookup, PostgreSQL 18 volume path, JVM timezone for PostgreSQL 18, `.mvn/jvm.config` missing in the API image (plus cached Maven downloads), nginx rate-limit status 429.

The stack is left running at `http://localhost:8080`. Stop it with `docker compose --env-file .env -f infra/compose/docker-compose.yml down`. Other unrelated containers on the machine were not touched. The GitHub CI workflow is still unverified on GitHub.

## 8. Code review pass (23 December 2026)

A second review of the Phase 1 code, CI workflow and scanner scripts found and fixed these points:

| Area | Finding | Fix |
|---|---|---|
| Git / CI | `backend/mvnw` was stored as mode 100644. The `backend` CI job runs `./mvnw`, which would fail with permission denied on the Linux runner | Marked `backend/mvnw`, `mobile/tool/generate_api.sh`, `design/generate_tokens.py` and the shell/Python scripts in `infra/scripts/` as executable (100755) in the Git index |
| Repository | `flutter-releases.json` (276 KB tool download) was committed by mistake | Removed with `git rm` |
| Web client wrapper | `configureApiClient()` and `apiBaseUrl()` repeated the `/api/v1` default that `@hey-api/openapi-ts` already writes into `client.gen.ts`; `toApiError` was an unused one-line alias | Removed them; `configureApiClient(baseUrl)` is explicit for tests or split-origin use; added a test for `ApiError` (web tests: 8 passed) |
| Mobile client wiring | `apiSerializersProvider` wrapped a constant; `built_value` was a direct app dependency only to name `Serializers`; `dioProvider` never closed its Dio instance | Removed the serializers provider and the direct `built_value` entry; `AppConfigApi` receives `standardSerializers`; `dioProvider` calls `dio.close` on dispose |
| Mobile theme | Theme repeated the same text style code six times, hard-coded `FontWeight.w600` and `Colors.white`, and repeated defaults (`useMaterial3`, `visualDensity`, `splashFactory`, `isDense`) | Added a small `_textStyle` helper, removed the redundant settings, and used generated token colours and weights. The generator now emits `FontWeight` constants and typography weights; removed the unused hard-coded `fontFamily` and `minTouchTarget` (duplicate of `size_touch_target_min`) |
| Mobile app and router | Five repeated branch blocks; `CrmApp.dispose` disposed a router passed in by the caller | Added a `_branch` helper; `CrmApp` disposes only the router it created |
| Secret script | Treated any non-zero gitleaks exit as "secret found", so a broken gitleaks run could be read as a pass | The planted-secret test now also requires `leaks found` in the gitleaks output; otherwise it fails with the log |
| Licence check | Only top-level `web/node_modules` was read; 11 nested `node_modules` were skipped | Recursive scan; 314 packages checked (was 303), 0 forbidden, 0 unknown, same 4 review items |
| Generator script | `curl -sSL` could save an error page as the generator jar and cache it | `curl -fsSL` to a `.part` file, then rename; empty jar re-downloads |
| CI workflow | No job timeouts; unpinned `pyyaml`; `git diff --exit-code` misses new untracked generated files; scanner downloads had no checksum | Added timeouts (10-20 min), `pyyaml==6.0.3`, `git status --porcelain` checks for both generated clients, and SHA-256 checks for gitleaks 8.30.1, OSV-Scanner 2.8.1 and Trivy 0.77.0 (hashes taken from the downloaded Linux release assets) |
| OpenAPI validator | Docstring said contract tests arrive in Phase 1 | Corrected to Phase 2 |

Checks after the review: `python design/generate_tokens.py --check` OK; web format, lint, typecheck, 8 tests and build passed; mobile format, analyze (no issues) and 8 tests passed; `python infra/scripts/check-licences.py` 314 packages, exit 0; `python infra/scripts/validate_openapi.py` OK; planted-secret script OK; `ci.yml` parses as YAML. Not re-run: Docker stack rebuild (no backend or container input changed except none) and the GitHub workflow itself.
