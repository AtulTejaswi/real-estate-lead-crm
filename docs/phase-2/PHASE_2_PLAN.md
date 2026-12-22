# Phase 2 plan: Tenancy, identity and access (AUTH-01 to AUTH-09)

Status: **approved and in progress.** The owner approved the plan and the slice order on 22 December 2026. On 23 December 2026 the owner decided D4 (no SMTP server for now), accepted the security defaults in `docs/requirements/decisions.md` section 4, and moved PLAT-01 to Phase 3 (`docs/requirements/decisions.md` section 5). Phase 2 is limited to AUTH-01 to AUTH-09, the audit log base and the 26 existing API routes. Slice S0 is built; S1 has not started.

Source: `docs/MASTER_PLAN.md` section 12, Phase 2; AUTH-01 to AUTH-09 in section 4.1. PLAT-01 is in Phase 3 (`docs/requirements/requirements.md`).

## 1. Scope and boundary

**In scope**

- Schema and database rules for organisations, teams, users, roles and permissions, sessions, one-time tokens, MFA, throttling and audit events.
- Row-level security (RLS: a database rule that limits each row to one organisation), with a separate login for migrations and a runtime login that cannot bypass it.
- The 26 existing API routes from `contracts/openapi.yaml` (no contract change in Phase 2):
  - Auth (8): `login`, `mfa/verify`, `refresh`, `password/forgot`, `password/reset`, `invitations/accept`, `logout`, `logout-all`.
  - Session (6): `GET/PATCH /me`, `POST /me/password`, `POST /me/mfa`, `GET /me/sessions`, `DELETE /me/sessions/{id}`.
  - Users and teams (11): list/invite/get/update/activate/deactivate/reset-link for users; list/create/rename/delete for teams.
  - Audit (1): `GET /audit-events` (Admin only).
- First-admin command (AUTH-02).
- Web screens: sign in, MFA challenge, MFA enrolment, forgot/reset password, accept invitation, sessions, users and teams, audit log.
- Mobile screens: sign in, MFA challenge, MFA enrolment, forgot password, profile sessions, change password, sign out.

**Out of scope (moved to Phase 3 or later)**

- PLAT-01 and the platform operator surface: `platform_operator` and `support_access_grant` tables, `/platform/v1` routes, platform console, organisation create/list/suspend/resume and support grants. These go to Phase 3 with the first lead data. The OpenAPI contract and generated clients do not change in Phase 2.
- `crm_platform`: the login exists from S0 for Phase 3, with no table grants and no API use in Phase 2.
- Lead and task data. AUTH-09 reassigns leads and tasks, but those tables arrive in Phase 3 and Phase 5. Phase 2 defines one reassignment interface with a no-op adapter. The Phase 3 adapter replaces it and the full AUTH-09 test runs then.
- `/me/deletion-request` (STORE-01, Phase 9) and `/app-config` (SET-07, Phase 9).
- Mobile deep links for invite and reset. The default is that those links open the web console in Phase 2. Deep links need the final domain (D2).

## 2. Approved decisions

| Topic | Decision |
|---|---|
| SMTP (D4) | **No SMTP server for now.** One `EmailSender` interface with a no-op adapter. Invite and admin reset-link responses return the single-use link once to the Admin, who shares it out of band. The SMTP adapter is added behind the same interface when a server exists. Forgot-password always returns 202 with the same body and timing class. |
| Lifetimes and limits | Password 12 to 128 characters (contract allows up to 1024), common-password blocklist on, no composition rules, no forced change. Invite link 7 days. Reset link 1 hour. MFA challenge 5 minutes. Access token 10 minutes. Refresh session 30 days, rotated on each use. Lockout: 5 failures, 30 seconds doubling to a 15-minute cap, cleared after 60 quiet minutes. 10 single-use recovery codes. All are configurable properties. Full table: `docs/requirements/decisions.md` section 4. |
| Database logins | `crm_owner` runs migrations and owns the tables. `crm_app` is the runtime login: not owner, no `BYPASSRLS`, no `UPDATE`/`DELETE` on `audit_event`. The migration role is created by a database init script, not a migration. `crm_platform` is created but reserved for Phase 3 with no grants to tenant tables. |
| Tenant context | A filter verifies the access token and sets the organisation. A transaction-manager wrapper runs `set_config('app.organization_id', ?, true)` on every transaction. The `true` makes the value transaction-local, so it cannot leak through the connection pool. Missing context returns zero rows. |
| Public token lookup | Refresh, invite and reset calls arrive without tenant context. Two narrow `SECURITY DEFINER` functions return only the organisation id and key fields needed to set context. The app login has no direct cross-tenant read. |
| Access token | Signed JWT (Nimbus, via Spring Security), 10 minutes. Claims: user id, organisation id, role, token version. Each request checks user status, token version and organisation status in the database. |
| Refresh token | Random 256-bit value, stored as SHA-256 hash, rotated on each use. Reuse of a rotated token revokes the whole session family. Web: `HttpOnly; Secure; SameSite=Strict` cookie with `X-CSRF-Token` check. Mobile: token in the body, stored in Keychain/Keystore. |
| Passwords | Argon2id (Spring Security crypto with Bouncy Castle). Length-based rules and blocklist as above. |
| Throttling | PostgreSQL table keyed by hashed account and by IP. Same path and response for unknown accounts, so lockout cannot reveal accounts and never becomes permanent. |
| MFA | TOTP (RFC 6238, 30 s step, 6 digits, ±1 step), replay of a used step blocked. Secret encrypted with AES-256-GCM using a key from environment or secret file, never the database. Recovery codes stored hashed. An Admin without active MFA gets a restricted token that only allows `GET /me`, `POST /me/mfa` and `POST /auth/logout`. |
| First admin | `bootstrap-admin` command in the API jar with a dedicated Spring profile. It reads the password from the console or stdin and validates it with the same policy. It refuses to run when `organization` already has a row. It writes a `SYSTEM` audit event. |
| Auditing | Append-only `audit_event`. Records actor, action, entity, IP, user agent, trace id and safe details. No passwords, tokens or contact details. `GET /audit-events` is Admin only. |

## 3. Vertical slices

Each slice adds database, API, web, mobile where it applies, and tests. Each slice is a working demo with persisted data.

| Slice | Requirement | Database and API | Web and mobile | Main tests |
|---|---|---|---|---|
| **S0** Schema, logins and RLS harness | Foundation for all | `V2__tenancy.sql`, `V3__identity.sql`, `V4__rls_and_grants.sql`, `V5__schema_phase_2.sql`. Separate Flyway and runtime logins in config and Compose. Set `schema_phase = 2`. | None | Migration on empty database, RLS visibility test with two organisations, login cannot bypass RLS or change audit rows, missing context sees zero rows |
| **S1** First-run admin and audit base | AUTH-02 | `bootstrap-admin` command, audit writer | None | Fresh install has no usable account, command creates org and Admin once, second run fails, audit row written |
| **S2** Sign in, tokens, sign out, sessions | AUTH-01, AUTH-08, AUTH-05 base, AUTH-06 base | Login, refresh, logout, logout-all, `GET /me`, session list and revoke, password policy, login throttling, JWT filter, tenant filter | Web sign-in page, in-memory token, cookie refresh, session list. Mobile sign-in, secure token store, refresh interceptor, profile sessions | Token reuse revokes family, revoked or expired token fails next request, logout-all bumps version, weak passwords rejected, session of another user returns 404, web and mobile tests |
| **S3** Change, forgot and reset password | AUTH-05, AUTH-04 | `POST /me/password`, forgot, reset, `POST /users/{id}/reset-link`, no-op email adapter with links returned to the Admin | Web forgot and reset pages. Mobile change password and forgot | Reset token single use and expiry, same 202 for known and unknown accounts, reset revokes other sessions, blocklist unit tests |
| **S4** Invitations, users and teams | AUTH-03, AUTH-09 admin part | `GET/POST /users`, `GET/PATCH /users/{id}`, activate, teams CRUD, invitation token (link returned to Admin), ETag/If-Match | Web users and teams page, invite dialog, activation page | Invite link works once and fails after expiry, duplicate email returns 409, last active Admin cannot be demoted, team delete only when empty, stale ETag returns 412 |
| **S5** TOTP MFA and recovery codes | AUTH-07 | `POST /me/mfa` begin/confirm, `POST /auth/mfa/verify`, recovery codes, restricted token for Admin without MFA | Web and mobile MFA challenge and enrolment screens | RFC 6238 test vectors, wrong code rejected, used code rejected, recovery code single use, Admin cannot call other routes before enrolment |
| **S6** Deactivation, reassignment and audit viewer | AUTH-09, AUTH-06 final, ACT-03 base | `POST /users/{id}/deactivate`, reassignment port with no-op adapter, last-Admin rule with lock, final backoff cap, `GET /audit-events` | Web deactivate dialog with reassignment choice, web audit log page | Last Admin deactivation returns 422, target must be active in same org, sessions end on next request, port runs in same transaction, backoff cap and unlock with injected clock, bounded guess load script, Admin reads own-tenant audit events, Manager and Agent get 403 |
| **S7** Security gate | Phase 2 exit | No new features. Close findings. | End-to-end journeys 1 and 7 in CI | Full authorisation matrix, isolation suite, contract validation, Playwright journeys, threat model and checklist update, review report |

## 4. Files

**Backend (new)**

- Migrations: `V2__tenancy.sql`, `V3__identity.sql`, `V4__rls_and_grants.sql`, `V5__schema_phase_2.sql` (done in S0). Phase 2 ends at V5; platform tables (`platform_operator`, `support_access_grant`) start Phase 3 at V6.
- Database init: `infra/postgres/init/01-roles.sh` (done in S0).
- `backend/src/main/java/com/example/crm/tenant/`: organisation, role, permission, team, repositories and services, published read interface for other modules.
- `backend/src/main/java/com/example/crm/identity/`: user account, auth controller and service, token service, refresh session, one-time token, password policy, throttle, TOTP, secret cipher, email adapter (no-op adapter first, SMTP adapter later), bootstrap command.
- `backend/src/main/java/com/example/crm/audit/`: audit writer and query service (`GET /audit-events`).
- `backend/src/main/java/com/example/crm/shared/security/`: Spring Security config, JWT filter, tenant filter, tenant transaction wrapper, current-user accessor, CSRF and cookie helpers.
- Config: `application.yml` (Flyway login, JWT key, TOTP key, lifetimes, link base URL, no-op email adapter default), `application-local.yml` (dev-only keys), `infra/compose/docker-compose.yml`, `.env.example`.
- Test helpers: `backend/src/test/java/com/example/crm/support/` (Testcontainers PostgreSQL with role init script, user and token factories, request helpers), `backend/src/test/resources/authz-matrix.csv`, `infra/k6/auth-guessing.js`.

**Web (new)**

- `web/src/api/auth.ts` (in-memory access token, single-flight refresh, `X-CSRF-Token`, 401 retry). No contract change, so generated files stay as they are.
- `web/src/features/auth/`: `SignInPage`, `MfaPage`, `MfaEnrolPage`, `ForgotPasswordPage`, `ResetPasswordPage`, `AcceptInvitationPage`, `AuthProvider`, `RequireAuth`.
- `web/src/features/sessions/SessionsPage.tsx`, `web/src/features/users/{UsersPage,TeamsPage}.tsx`, `web/src/features/audit/AuditLogPage.tsx`.
- `web/src/app/routes.tsx` (auth guard and new routes), tests next to each feature, `web/e2e/auth.spec.ts`.

**Mobile (new)**

- `mobile/lib/core/auth/{auth_controller,auth_repository,token_store}.dart`, `mobile/lib/core/api/auth_interceptor.dart`, router redirect in `mobile/lib/core/router/app_router.dart`.
- `mobile/lib/features/auth/{sign_in_screen,mfa_screen,mfa_enrol_screen,forgot_password_screen}.dart`, `mobile/lib/features/profile/{profile_screen,sessions_screen,change_password_screen}.dart`.
- Tests under `mobile/test/auth/` and `mobile/test/profile/`. Generated client stays as it is (no contract change).

**CI and docs**

- `.github/workflows/ci.yml`: secrets for tests, `e2e` job (Compose stack, Playwright, bounded k6 run), updated timeouts.
- No OpenAPI or generated-client changes in Phase 2. `/platform/v1` arrives in Phase 3.
- `docs/security/permission-matrix.md`, `docs/design/erd.md` (if details change), `docs/requirements/dependency-register.md`, `docs/requirements/decisions.md`, `docs/runbooks/` (key rotation, bootstrap), `docs/phase-2/PHASE_2_PROGRESS.md`, `CHANGELOG.md`, `README.md`.

## 5. Tests and gates

| Plan gate | Phase 2 test |
|---|---|
| Authorisation matrix | `AuthorizationMatrixIT`: every implemented route × Admin/Manager/Agent × self/team/other-team/other-tenant/unassigned × unauthenticated/expired/revoked/deactivated/suspended. Route-coverage test fails when a Spring route has no matrix entry or no OpenAPI path. |
| Tenant isolation | `TenantIsolationIT` and `RlsIT` (S0): cross-tenant ids return 404 on every route, raw `crm_app` queries see zero rows without context, login cannot bypass RLS, audit rows are append-only |
| Token reuse | `AuthFlowIT`: rotation, family revoke on reuse, logout-all, version bump |
| Lockout | `LockoutIT`: account and IP limits, backoff sequence, cap, automatic unlock, same response for unknown accounts. Bounded k6 guess run in CI |
| MFA | `MfaIT` and unit tests: vectors, replay, recovery codes, Admin restriction |
| Password policy | Unit tests: length, Unicode, blocklist entries, breach check stub |
| API contract | `ContractIT`: responses for the 26 routes validate against `contracts/openapi.yaml` (Atlassian swagger-request-validator) |
| Migration | `FlywayMigrationTest` (S0): applies V1 to V5 on empty PostgreSQL 18, idempotent, `schema_phase = 2` |
| Web | Vitest + Testing Library + MSW for every auth and admin page state; Playwright journeys 1 and 7 on the Compose stack |
| Mobile | `flutter_test` with a fake Dio adapter: form states, MFA, secure store, refresh on 401, sign-out clears tokens, session revoke sends user to sign in |
| Architecture | ArchUnit: module boundaries, no repository use outside tenant transaction |

## 6. Dependencies (to confirm at the start of each slice)

| Area | Library | Purpose | Licence |
|---|---|---|---|
| Backend | `spring-boot-starter-security` | Auth filter chain, Argon2id | Apache-2.0 |
| Backend | `spring-security-oauth2-jose` (Nimbus JOSE JWT) | Sign and verify access tokens | Apache-2.0 |
| Backend | `bcprov-jdk18on` | Argon2id provider | Bouncy Castle licence (permissive) |
| Backend | `com.eatthepath:otp` | TOTP generation and check | MIT |
| Backend | `spring-boot-starter-mail` | SMTP adapter, added when D4 changes (not needed for the no-op adapter) | Apache-2.0 |
| Backend test | `swagger-request-validator-mockmvc` | Contract tests | Apache-2.0 |
| Backend test | Awaitility | Lockout time tests | Apache-2.0 |
| Web | none (maybe Playwright as dev dependency) | E2E tests | Apache-2.0 |
| Mobile | `flutter_secure_storage` | Keychain/Keystore token store | BSD-3-Clause |

No AGPL or unclear licence. Each entry goes in the dependency register with version, purpose, licence and maintenance status.

## 7. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| RLS policy or grant mistake leaks one organisation's rows to another | S1 | S0 before any other code; policy tests with raw SQL; isolation suite in every slice; security review in S7; fail-closed default |
| Token theft or replay (XSS, stolen phone) | S1 | In-memory access token on web, strict cookie with CSRF header, rotation with family revoke, mobile secure store, short access token life, session list and revoke |
| Account lockout used to block a known user | Medium | Time cap, automatic unlock, per-IP and per-account counters, alerts; never permanent |
| TOTP secret key lost or leaked | High | Key outside database, rotation runbook, 10 recovery codes, no secret in logs |
| No SMTP server (D4) means links pass through the Admin | Medium | Links are single use and short-lived (invite 7 days, reset 1 hour); do not log links; SMTP adapter ready behind the interface for later |
| AUTH-09 cannot fully pass without lead and task tables | Scope | Reassignment port now, full test in Phase 3 and Phase 5, stated in the report |
| PLAT-01 now adds work to Phase 3 (platform tables, `/platform/v1`, console) | Phase 3 schedule | Kept out of Phase 2 to limit Phase 2 risk. The reserved `crm_platform` login and separate platform tables are specified in `docs/design/erd.md` and `docs/security/permission-matrix.md`; Phase 2 has no dependency on them |
| Generated clients change with `LoginResponse` | Build | Phase 2 makes no contract change; if a contract bug is found, regenerate both clients in the same commit and run the sync job |
| E2E on Compose in CI is slow or flaky | Time | One job with fixed fixtures and deterministic clock; keep within the existing 20-minute limit or raise it |
| No local SMTP or real device store on this Windows machine | Verification gap | No-op email adapter is the supported mode; a test double covers the SMTP interface; mobile secure storage covered by widget tests, device check listed as an owner action |
| Phase is large; DPDP duties start 13 May 2027 | Schedule | Slice order puts isolation, sign-in and sessions first; owner review after S0 and S7 |

## 8. Open items

1. **Mobile invite and reset:** default is that those links open the web console in Phase 2. App deep links need the final domain (D2).

## 9. Progress

S0 and S1 are complete: see `docs/phase-2/PHASE_2_PROGRESS.md`. Next is S2 (sign in, tokens, sign out, sessions).
