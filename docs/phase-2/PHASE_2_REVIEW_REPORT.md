# Phase 2 S7 security gate review report

Date: 2026-12-24. Scope: slice S7 of `docs/phase-2/PHASE_2_PLAN.md` — no new features; close findings; full authorisation matrix, tenant isolation suite, contract validation, Playwright journeys 1 and 7 in CI, threat model and security checklist update.

Status: **gate items implemented and local checks pass.** The GitHub `e2e` job is added but has not run on GitHub yet. Nothing is committed or pushed.

## 1. Gate results

| Gate item | Result | Evidence |
|---|---|---|
| Full authorisation matrix | Pass | `AuthorizationMatrixTest` (5 tests): route coverage, Admin/Manager/Agent matrix, bad identity states, MFA-restricted token, self/team/unassigned/no-team/other-team/other-tenant scope |
| Tenant isolation suite | Pass | `TenantIsolationTest` (5 tests): list/audit scope, cross-tenant ids return 404 on every target route, cross-tenant reassignee, login scope, raw `crm_app` zero rows without context, append-only audit; `RowLevelSecurityTest` (9 tests) retained |
| Contract validation | Pass | `ContractTest` (1 test): 23 implemented operations and error shapes validated against `contracts/openapi.yaml` with Atlassian `openapi-request-validator-core` 3.0.0 |
| Playwright journeys 1 and 7 | Pass locally; CI job added | `web/e2e/journeys.spec.ts` on fresh Compose project `crm-e2e`: 2 passed (10.5 s), exit 0 |
| Web session cutoff | Pass | `AppLayout` validates `/me` before rendering a protected page; revoked token or failed refresh redirects to `/sign-in`; journey 7 and `App.test.tsx` |
| Threat model update | Done | `docs/security/threat-model.md` section 4, Phase 2 S7 review update |
| Security checklist update | Done | `docs/security/security-checklist.md` section 7 and S-01/S-03/S-05 status |
| Review report | This file | — |

## 2. Authorisation matrix

`backend/src/test/java/com/example/crm/identity/AuthorizationMatrixTest.java`:

- **Route coverage:** reads Spring `RequestMappingHandlerMapping` routes under `/api/v1` and fails when a route has no matrix entry or no matching path/method in `contracts/openapi.yaml`, or when the matrix has an entry that is not a Spring route. All 23 implemented routes are listed (8 public auth routes, 15 protected session/user/team/audit routes).
- **Role matrix:** each protected route is called as Admin, Manager (own team) and Agent (self), with expected allow/deny results from `docs/security/permission-matrix.md` section 3. Public routes are called without a token.
- **Role matrix denial body:** every 403 response from the role matrix must also contain Problem Details `code: FORBIDDEN`.
- **Identity states:** every protected route is called with no token, malformed token, expired token, revoked token version, deactivated user token, suspended-organisation token and MFA challenge token; all return 401 with Problem Details and `code: UNAUTHENTICATED`.
- **MFA restriction:** every protected route is called with a restricted Admin token; only `GET /me` and `POST /me/mfa` pass the filter, `POST /auth/logout` returns 204 as a public logout route, all other routes return 403 `MFA_REQUIRED`.
- **Scope:** Manager own-team list/team/read checks, Manager cannot read unassigned users, a Manager without a team sees no users or teams and cannot read targets, Agent self-read check for assigned and unassigned Agents, other-team 404, other-tenant 404 for every target-id route (users get/patch/activate/deactivate/reset-link, teams patch/delete) in both directions.

Scope note: the Phase 2 plan lists 26 routes. 23 are implemented; `PATCH /me`, `GET /me/sessions` and `DELETE /me/sessions/{id}` are not implemented. The coverage test checks implemented routes, not unimplemented contract operations.

## 3. Tenant isolation suite

`backend/src/test/java/com/example/crm/tenant/TenantIsolationTest.java`:

- List endpoints (`GET /users`, `GET /teams`, `GET /audit-events`) return only the caller's organisation; Manager user list stays in the Manager's team.
- Every implemented target-id route returns 404 for a cross-tenant id, in both directions (org one against org two, org two against org one).
- Deactivation with a cross-tenant reassignee returns 422 `INVALID_REASSIGNEE` and leaves the target active.
- Login is organisation-scoped: the same email fails under another organisation slug; a valid login returns only its own organisation on `/me`.
- Raw `crm_app` JDBC queries see zero rows in all 8 RLS tenant tables without context, and only the scoped rows with `app.organization_id` set in the transaction. The test reads the RLS-enabled table list from `pg_class` and requires exactly those 8 tables, so a new tenant table cannot be missed silently.
- `UPDATE` and `DELETE` on `audit_event` each run in a separate `crm_app` transaction with tenant context, fail with `permission denied`, and leave the audit row count and content unchanged (append-only).

## 4. Contract validation

`backend/src/test/java/com/example/crm/identity/ContractTest.java` calls the running API over HTTP and validates real responses against `contracts/openapi.yaml` with `com.atlassian.oai:openapi-request-validator-core:3.0.0` (`test` scope). It covers all 23 implemented operations including success responses, 400/401/403/404/409/412/422 errors, 429 lockout response, and ETag/Retry-After headers when present.

Findings closed while adding validation:

1. `POST /auth/logout` with an existing refresh token returned 500 because logout called an insert-only `save()` on an existing session row. Added `RefreshSessionRepository.revoke(sessionId)` (UPDATE) and used it in `AuthService.logout`.
2. `POST /auth/logout` and `POST /auth/logout-all` returned 200 `{}`; the contract requires 204 No Content. Both now return 204.
3. 401 responses from `JwtAuthenticationFilter` and the Spring Security entry point had empty or plain-text bodies; the contract requires RFC 9457 Problem Details. Added `ProblemResponses` and use it for 401 `UNAUTHENTICATED` and 403 `MFA_REQUIRED`.
   Follow-up cleanup: `TenantFilter` duplicated `JwtAuthenticationFilter` (token decode, context reload, public-route list) and was removed. `JwtAuthenticationFilter` now runs once in the security chain; servlet-container auto-registration of the filter bean is disabled with a `FilterRegistrationBean`.
4. Team name validation returned 422 for `POST /teams`; the contract only defines 400 BadRequest for that operation. `TeamService` and `TeamController` now return 400 `VALIDATION_FAILED`.

## 5. Playwright journeys 1 and 7

Files: `web/playwright.config.ts`, `web/e2e/totp.ts`, `web/e2e/journeys.spec.ts`, `web/e2e` config in `tsconfig.node.json`, npm script `test:e2e`. Runner: `infra/scripts/run-e2e.sh`, which resets an isolated Compose project `crm-e2e` (own volumes, network and port 18080 so a local dev stack on 8080 is untouched), builds the stack, waits for `/healthz`, runs the `bootstrap` profile with `--password-stdin`, and runs Playwright. It uses `infra/nginx/e2e-web.conf` (same edge rules as local, higher auth rate limit for multi-user browser flows). The trap removes the `crm-e2e` project and volumes after the run.

- **Journey 1** (`journey 1: first Admin enrols MFA, configures a team, invites a user and the user signs in`): unauthenticated `/` redirects to sign in; bootstrapped Admin signs in and is sent to MFA enrolment; the test computes RFC 6238 TOTP from the shown secret, confirms, sees 10 recovery codes, continues to CRM; creates a team; invites an Agent into that team; a second browser context accepts the one-time link, sets a password, signs in and reaches Home. Pipeline stage configuration is Phase 3, so this journey reserves stages for then and covers team setup now.
- **Journey 7** (`journey 7: a deactivated user is cut off on the web`): Admin signs in with a recovery code from journey 1; invites and activates a fresh Agent; the Agent signs in on a second context; Admin reloads the Users list and deactivates the Agent with no reassignment; the Agent clicks a protected navigation link with the live access token and is redirected to `/sign-in`; a direct visit to `/users` without a token also returns to `/sign-in` (the revoked refresh session is rejected).

Verification: first local run had journey 1 pass and journey 7 fail because the Users list still showed the pre-activation row (no Deactivate button) and the web shell had no session gate before rendering pages. Fixed by adding the `AppLayout` session gate (`validateSession`/`refresh` before rendering protected pages; 401 or failed refresh redirects to sign in) and re-entering the Users page in journey 7. CI job `e2e` added to `.github/workflows/ci.yml` (checkout, Node 26, `npm ci`, `npx playwright install --with-deps chromium`, copy `.env.example` to `.env`, `bash infra/scripts/run-e2e.sh`, upload traces on failure); not yet run on GitHub. Playwright retries are 0 because the serial journeys share one database and a retry would replay stale state. Latest local run: `2 passed (10.5s)`, exit 0.

## 6. Web findings closed

- Protected pages rendered before any session check, and a revoked/deactivated user could keep seeing the shell. `AppLayout` now waits for a session check before rendering an Outlet: existing access token is validated with `GET /me`; without a token it tries `POST /auth/refresh`; failure or 401 clears the token and redirects to `/sign-in`. On reload with a valid refresh cookie the session is restored before page data calls start.
- Updated component tests (`App.test.tsx`, `DirectoryPages.test.tsx`, `AuditLogPage.test.tsx`) to cover the guard and the session check; all assertions remain active.

## 7. Open findings and gaps

| ID | Severity | Finding | Next step |
|---|---|---|---|
| M-1 | Medium | Closed in the M-1 fix: refresh cookie is `HttpOnly; Secure; SameSite=Strict`; the readable CSRF cookie uses path `/`; `AuthController` requires `X-CSRF-Token` (validated against the refresh token) on web refresh, logout and logout-all, including cookie-based requests; the web client sends `X-CSRF-Token` from the `X-CSRF-Token` response header (with cookie fallback). | Closed by `WebSessionCsrfTest` (2 tests), `ContractTest` CSRF 401 cases, and Playwright journeys 1 and 7 |
| M-2 | Low | `PATCH /teams/{id}` does not declare 400 in the frozen Phase 2 contract although invalid names return 400 (POST /teams does declare 400). | Align in the next contract revision (no contract change in Phase 2) |
| M-3 | Scope gap | Three planned Phase 2 routes are missing: `PATCH /me`, `GET /me/sessions`, `DELETE /me/sessions/{id}` (23 of 26 implemented). | Owner decision before Phase 2 exit; not added in S7 because S7 adds no features |
| M-4 | Verification gap (environment-bound) | Journey 7 ran on web (Playwright) and backend session revocation; no mobile device/emulator e2e ran because Flutter/Dart SDK is not installed on this host. The bounded k6 login-guess script ran and its checks passed, but its `http_req_failed` threshold exits with code 99 because it intentionally receives 401/429. The ZAP baseline timed out after 5 minutes and could not finish. | Mobile e2e in device/emulator phase; k6 in a load-test environment; ZAP baseline before Phase 10 |

## 8. Commands and results

Toolchain: JDK 26.0.1 (compiles `--release 25`), Maven 3.9.16 (wrapper), Node 25.2.1 (project targets Node 26), Chromium 1260 via Playwright 1.66.1, Docker 28.5.1, PostgreSQL 18 image.

| Command | Result |
|---|---|
| `cd backend && ./mvnw -B -ntp spotless:apply -q && ./mvnw -B -ntp verify` | **BUILD SUCCESS.** Tests run: 93, Failures: 0, Errors: 0, Skipped: 0. Includes new `AuthorizationMatrixTest` (5), `TenantIsolationTest` (5), `ContractTest` (1), `WebSessionCsrfTest` (2). |
| `cd web && npm run lint && npm run typecheck && npm test` | Lint clean, typecheck pass, 7 test files / 26 tests passed. |
| `cd web && npm run build` | Exit 0; built in 1.20 s. |
| `bash infra/scripts/run-e2e.sh` | Exit 0; Compose project `crm-e2e` fresh; bootstrap OK; Playwright 2 passed (10.5 s): journey 1 5.4 s, journey 7 3.2 s. |
| `python infra/scripts/validate_openapi.py` | OK: 80 paths, 110 operations, 132 schemas; structure checks passed. No contract change. |
| `python infra/scripts/check-licences.py` | 317 packages checked: allowed 313, review 4, forbidden 0, unknown 0. |

Not run: mobile analyze/tests (no mobile change in S7), k6 script, ZAP, GitHub Actions run of the new `e2e` job. No commits or pushes were made.

## 9. Files added or changed

**Backend tests:** `AuthorizationMatrixTest.java`, `TenantIsolationTest.java`, `ContractTest.java`.

**Backend main:** `shared/web/ProblemResponses.java` (new), `shared/security/{JwtAuthenticationFilter,SecurityConfig}.java`, `shared/security/TenantFilter.java` (removed; duplicate of `JwtAuthenticationFilter`), `identity/{AuthController,AuthService,RefreshSessionRepository,TeamController,TeamService}.java`.

**Backend build:** `backend/pom.xml` test dependency `com.atlassian.oai:openapi-request-validator-core:3.0.0`.

**Web:** `src/app/AppLayout.tsx`, `src/api/auth.ts`, tests `src/app/App.test.tsx`, `src/features/users/DirectoryPages.test.tsx`, `src/features/audit/AuditLogPage.test.tsx`, `vite.config.ts` test include, `package.json` (`@playwright/test` 1.66.1, `test:e2e`), `package-lock.json`, `tsconfig.node.json`, `playwright.config.ts`, `e2e/totp.ts`, `e2e/journeys.spec.ts`.

**Infra/CI/docs:** `infra/scripts/run-e2e.sh`, `infra/nginx/e2e-web.conf`, `infra/compose/docker-compose.yml` (`WEB_PORT`, `WEB_NGINX_CONF` overrides with unchanged defaults), `.github/workflows/ci.yml` `e2e` job, `.gitignore`, `docs/security/{permission-matrix,threat-model,security-checklist}.md`, `docs/requirements/dependency-register.md`, `docs/phase-2/PHASE_2_PROGRESS.md`, `README.md`, `CHANGELOG.md`, this report.
