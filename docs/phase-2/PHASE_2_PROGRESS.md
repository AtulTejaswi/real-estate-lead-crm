# Phase 2 progress report: Tenancy, identity and access

Plan: `docs/MASTER_PLAN.md` section 12, Phase 2, as approved on 22 December 2026 (slices S0 to S7); full plan in `docs/phase-2/PHASE_2_PLAN.md`.
Owner decisions of 23 December 2026 (recorded in `docs/requirements/decisions.md` sections 4 and 5): D4 settled — **no SMTP server for now**, use the no-op email adapter and admin-issued links; security defaults accepted — password 12 to 128 characters, invite link 7 days, reset link 1 hour, MFA challenge 5 minutes, access token 10 minutes, refresh session 30 days, lockout 5 failures / 30 seconds doubling to 15 minutes / clear after 60 quiet minutes, 10 recovery codes; **PLAT-01 moved to Phase 3**, so Phase 2 is limited to AUTH-01 to AUTH-09, the audit log base and the 26 existing API routes.
This report covers **slices S0 and S1** in detail. Slices S2 to S7 are built; section 6 summarises their status and the S7 security gate review is in `docs/phase-2/PHASE_2_REVIEW_REPORT.md`.

## 1. Slice S0 scope

| Item | Delivered |
|---|---|
| Tenancy and reference schema | `organization`, `role`, `permission`, `role_permission`, `team` (`V2__tenancy.sql`) |
| Identity schema | `user_account`, `user_role`, `refresh_session`, `one_time_token`, `mfa_credential`, `mfa_recovery_code`, `auth_throttle`, `audit_event` (`V3__identity.sql`) |
| Database logins | `crm_owner` (migration login and table owner), `crm_app` (runtime login under RLS), `crm_platform` (reserved for Phase 3, PLAT-01). No superuser, no `BYPASSRLS`, no inheritance. |
| Row-level security | Enabled on the 8 tenant tables with one `tenant_isolation` policy each (`USING` and `WITH CHECK`). The helper `app.current_organization_id()` returns NULL when the transaction setting is missing or malformed, so queries fail closed. |
| Token lookups | `app.lookup_refresh_token(text)` and `app.lookup_one_time_token(text)` are narrow `SECURITY DEFINER` functions for calls that arrive before a tenant is known. They return only key fields, and only `crm_app` can execute them. |
| Grants | `crm_app`: read-only on reference tables, least-privilege DML on tenant tables, `SELECT` and `INSERT` only on `audit_event`, no object creation. `crm_platform`: no table grants in S0. |
| Schema phase | `app_metadata.schema_phase = '2'` (`V5__schema_phase_2.sql`) |

Role seeds follow `docs/security/permission-matrix.md` section 2: 3 roles, 35 permissions, 76 role-permission rows (ADMIN 34, MANAGER 25, AGENT 17). `platform.manage` is not granted to a tenant role.

## 2. Files added or changed

**Added**

- `backend/src/main/resources/db/migration/V2__tenancy.sql`
- `backend/src/main/resources/db/migration/V3__identity.sql`
- `backend/src/main/resources/db/migration/V4__rls_and_grants.sql`
- `backend/src/main/resources/db/migration/V5__schema_phase_2.sql`
- `infra/postgres/init/01-roles.sh` (executable; runs once on a fresh Compose data volume)
- `backend/src/test/resources/db/test-roles.sql` (same logins for Testcontainers, non-superuser `crm_owner` as database and schema owner)
- `backend/src/test/java/com/example/crm/tenant/RowLevelSecurityTest.java`
- `docs/phase-2/PHASE_2_PROGRESS.md` (this file)

**Changed**

- `backend/src/test/java/com/example/crm/migration/FlywayMigrationTest.java`: runs Flyway as `crm_owner`, expects V1 to V5, checks seeds, RLS flags, table owner and grants.
- `backend/src/main/resources/application.yml`: runtime datasource defaults to `crm_app`; Flyway uses `DB_MIGRATION_USERNAME` / `DB_MIGRATION_PASSWORD` (default `crm_owner`).
- `infra/compose/docker-compose.yml`: mounts the init script, passes `CRM_APP_DB_PASSWORD` and `CRM_PLATFORM_DB_PASSWORD`, runs the API as `crm_app` and Flyway as `crm_owner`.
- `.env.example`: new `CRM_APP_DB_PASSWORD`, `CRM_PLATFORM_DB_PASSWORD`, `DB_MIGRATION_USERNAME`, `DB_MIGRATION_PASSWORD`; `DB_USERNAME=crm_app`.
- `README.md`: status, database logins, Compose note for existing volumes, environment variables.
- `docs/design/erd.md`: RLS helper and fail-closed rule, `refresh_session.last_used_at`, `mfa_credential.last_used_step`, salted recovery-code hashes, `auth_throttle`, lookup functions.
- `docs/runbooks/ci-and-branch-protection.md`, `CHANGELOG.md`.

No new dependencies were added in S0 (S1 adds password hashing libraries; see section 5).

## 3. Checks run (exact commands and results)

Toolchain: JDK 26.0.1 (compiles with `--release 25`), Maven 3.9.16 (wrapper), Docker 28.5.1, PostgreSQL 18 image.

| Command | Result |
|---|---|
| `cd backend && ./mvnw -B -ntp spotless:apply` | BUILD SUCCESS (formatting applied to the two test classes) |
| `cd backend && ./mvnw -B -ntp verify` | **BUILD SUCCESS.** Tests run: 20, Failures: 0, Errors: 0, Skipped: 0. `FlywayMigrationTest`: 1, `RowLevelSecurityTest`: 9, `HealthSmokeTest`: 4, `ValidationErrorTest`: 4, `ModuleBoundariesTest`: 2. Spotless check passed; jar built. |
| `sh -n infra/postgres/init/01-roles.sh` | exit 0 |
| `docker compose --env-file .env -f infra/compose/docker-compose.yml config -q` | exit 0 |
| Throwaway `postgres:18` container with `infra/postgres/init/01-roles.sh` mounted and test passwords | Init completed; `crm_app` and `crm_platform` exist with `rolsuper=f`, `rolbypassrls=f`, `rolcanlogin=t`; `crm_app` connected to database `crm`; container removed |

`RowLevelSecurityTest` cases (all on PostgreSQL 18 via Testcontainers, real `crm_owner` and `crm_app` logins):

1. `appRoleIsNotOwnerAndCannotBypassOrDisableRls`
2. `missingOrMalformedTenantContextSeesNoRows` (unset, empty, non-UUID, injection text)
3. `tenantSeesOnlyItsOwnRows`
4. `crossTenantUpdatesDeletesAndInsertsAreBlocked`
5. `compositeForeignKeyStopsCrossTenantTeamLink`
6. `auditEventIsAppendOnlyForAppRole`
7. `tokenLookupFunctionsWorkWithoutTenantContext`
8. `platformLoginCannotReadTenantDataOrCallLookupFunctions`
9. `referenceTablesAreReadOnlyForAppRole`

## 4. Not done or not checked in S0

- The Compose stack was not rebuilt or restarted in S0. The running local stack still uses the Phase 1 configuration and its existing volume has no `crm_app` or `crm_platform` logins. Before the next `up`, recreate the local volume (destroys local data only) or create the two logins by hand. The new Compose config was validated with `docker compose config` only.
- No application code reads these tables yet. The tenant transaction wrapper, JWT filter and login flow arrive in S1 and S2.
- `crm_platform` has no tables or grants yet; platform tables and `/platform/v1` arrive in Phase 3 (PLAT-01).
- The changes are not committed or pushed in S0. CI has not run on them yet.
- Web and mobile are unchanged in S0.

## 5. Slice S1: first-run admin command and audit writer (AUTH-02)

### Scope delivered

| Item | Delivered |
|---|---|
| First-admin command (AUTH-02) | `BootstrapAdminService` creates the organisation, the first Admin (`ACTIVE`, `mfa_required = true`), its `ADMIN` role and a `SYSTEM` audit event in one transaction. It locks `organization`, refuses to run when an organisation exists, and validates all inputs. |
| Command-line entry | `BootstrapAdminRunner` active with `--spring.profiles.active=bootstrap`; `BootstrapOptions` parses `--org-name`, `--org-slug`, `--admin-name`, `--admin-email`, optional `--timezone` (default `Asia/Kolkata`), optional `--currency` (default `INR`) and `--password-stdin`. The password comes from the console prompt (twice) or stdin with `--password-stdin`; it is never a command-line value. `application-bootstrap.yml` runs without an HTTP server and connects with the migration login (table owner). `CrmApplication` exits with the runner's exit code in this profile. |
| Password policy base (AUTH-05) | `PasswordPolicy`: 12 to 128 Unicode code points, no composition rules, common-password blocklist (`backend/src/main/resources/security/common-passwords.txt`, 10,000 entries from SecLists `10k-most-common.txt`, MIT, pinned commit, SHA-256 in the file header), case-insensitive. `PasswordHasher`: Argon2id via Spring Security `Argon2PasswordEncoder` with OWASP baseline parameters (19 MiB, 2 iterations, parallelism 1, 16-byte salt). |
| Audit writer | Shared contract `com.example.crm.shared.audit.AuditEvent` and `AuditEventWriter` port; implementation `com.example.crm.audit.JdbcAuditEventWriter` inserts into `audit_event` on the caller's transaction. Details contain only the new admin id; no email, password or token. |
| Id generation | `com.example.crm.shared.id.Uuids.v7()` (UUIDv7) used for new organisation, user and audit ids. |

### Files added or changed

**Added**

- `backend/src/main/java/com/example/crm/shared/id/{Uuids,package-info}.java`, `backend/src/main/java/com/example/crm/shared/audit/{AuditEvent,AuditEventWriter,package-info}.java`
- `backend/src/main/java/com/example/crm/audit/JdbcAuditEventWriter.java`
- `backend/src/main/java/com/example/crm/identity/{BootstrapAdminService,BootstrapAdminRunner,BootstrapOptions,BootstrapRequest,BootstrapResult,BootstrapException,PasswordPolicy,PasswordHasher}.java`
- `backend/src/main/resources/application-bootstrap.yml`, `backend/src/main/resources/security/common-passwords.txt`
- Tests: `backend/src/test/java/com/example/crm/identity/{BootstrapAdminTest,BootstrapOptionsTest,PasswordPolicyTest,PasswordHasherTest}.java`, `backend/src/test/java/com/example/crm/shared/id/UuidsTest.java`

**Changed**

- `backend/pom.xml`: added `spring-security-crypto` (Spring Security BOM 7.2.1) and `bcprov-jdk18on` 1.87 for Argon2id. No full Spring Security web starter yet (that is S2).
- `backend/src/main/java/com/example/crm/CrmApplication.java`: bootstrap profile closes the context and exits with the runner's exit code.
- `backend/src/main/java/com/example/crm/identity/package-info.java`, `backend/src/main/java/com/example/crm/audit/package-info.java`.
- `docs/requirements/dependency-register.md` (new backend dependencies and the bundled password list), `README.md` (first-admin command), `CHANGELOG.md`, `docs/phase-2/PHASE_2_PLAN.md`, this report, `docs/runbooks/ci-and-branch-protection.md`.

### Checks run (exact commands and results)

Toolchain: JDK 26.0.1 (compiles with `--release 25`), Maven 3.9.16 (wrapper), Docker 28.5.1, PostgreSQL 18 image.

| Command | Result |
|---|---|
| `cd backend && ./mvnw -B -ntp spotless:apply` | BUILD SUCCESS |
| `cd backend && ./mvnw -B -ntp verify` | **BUILD SUCCESS.** Tests run: 48, Failures: 0, Errors: 0, Skipped: 0. Spotless check passed; jar built. |
| Built jar run against a throwaway `postgres:18` container with `infra/postgres/init/01-roles.sh` (profile `bootstrap`, password piped with `--password-stdin`) | First run exit 0, printed `OK: organisation 'acme-realty' and its first Admin were created.`; second run exit 1, printed `FAIL: Bootstrap has already run...` with no stack trace; weak password run exit 1 with `FAIL: Password rejected...`; database had 1 organisation (`ACTIVE|Asia/Kolkata|INR`), 1 Admin (`asha@acme.test|Asha Rao|ACTIVE|mfa=true|argon2=true|plain=false`) and 1 audit row (`SYSTEM|null|ADMIN_BOOTSTRAPPED|organization`, details `{"adminUserId": ...}`, no email). Container removed. |
| `GITLEAKS_BIN=... bash infra/scripts/check-planted-secret.sh` | OK: planted secret detected; OK: repository secret scan passed (8 commits) |
| `gitleaks dir . --config .gitleaks.toml ...` (working tree, includes the password list) | exit 0, no leaks found |
| `trivy fs --exit-code 1 --severity CRITICAL,HIGH --scanners vuln,secret,misconfig --skip-dirs web/node_modules --skip-dirs '**/.dart_tool' .` | exit 0, 0 HIGH/CRITICAL, 0 secrets, 0 misconfigurations |

Test breakdown: `BootstrapAdminTest` 7 (fresh install has no usable account; creates organisation and first Admin; second run refused and data unchanged; weak/common passwords rejected without rows; invalid inputs rejected without rows; custom timezone and currency; audit write failure rolls back organisation and Admin), `BootstrapOptionsTest` 6, `PasswordPolicyTest` 9, `PasswordHasherTest` 3, `UuidsTest` 3, plus the S0/Phase 1 tests (20).

### Not done or not checked in S1

- The Compose stack and API image were not rebuilt or restarted; the bootstrap command was verified with the built jar and a throwaway database only. The README shows the Compose invocation, but it was not run here.
- No interactive console prompt was tested (the test session has no terminal); the `--password-stdin` path and its errors were tested with the jar.
- The no-op email adapter, tenant transaction wrapper, JWT filter, login and API routes arrive in S2 and S3. No web or mobile change in S1.
- Changes are still not committed or pushed; CI has not run on Phase 2 yet.

## 6. Slices S2 to S7 status

| Slice | Delivered | Verification |
|---|---|---|
| S2 sign-in, tokens, sign out, sessions | Login, refresh rotation/reuse detection, logout/logout-all, `GET /me`, tenant filter, transaction wrapper, session list/revoke base | Covered by HTTP/integration tests in `./mvnw verify` |
| S3 password reset | Forgot/reset HTTP flows, one-time tokens, password policy, web forgot/reset screens | `AuthPasswordHttpTest` (4), `PasswordResetTest` (6), `PasswordPages.test.tsx` (4) |
| S4 invitations, users, teams | Invite/accept, user admin, teams, ETag concurrency, Manager/Agent scopes, web users/teams screens | `UserAdminTest` (6), `DirectoryPages.test.tsx` (3) |
| S5 MFA | TOTP enrol/verify, recovery codes, restricted Admin token, web/mobile MFA screens | `TotpTest`, `SecretCipherTest`, `MfaHttpTest`, `MfaPages.test.tsx`, mobile MFA tests |
| S6 deactivation, reassignment, audit viewer | Deactivate with last-Admin lock and reassignment port, throttling cap, audit viewer with cursor/filters, web deactivate/audit screens | `UserDeactivateTest` (3), `SecurityS6HttpTest` (3), `AuthThrottleTest` (2), `AuditLogPage.test.tsx` (2), bounded k6 script added (not run) |
| S7 security gate | Authorisation matrix + route coverage, tenant isolation suite, contract validation, Playwright journeys 1 and 7, CI `e2e` job, threat model/checklist updates, review report, M-1 CSRF/SameSite fix | Backend 93 tests pass; web 29 tests pass; Playwright 2 journeys passed locally (6.2 s). See `docs/phase-2/PHASE_2_REVIEW_REPORT.md` |

Open items from S7: M-1 refresh/logout CSRF and explicit `SameSite=Strict` closed (see review report); M-2 contract gap for `PATCH /teams/{id}` 400 closed; M-3 three planned session routes (`PATCH /me`, `GET /me/sessions`, `DELETE /me/sessions/{id}`) implemented. M-4 mobile e2e, k6 and ZAP are environment-bound: Flutter/Dart SDK is not installed on this host, so mobile widget tests cannot run; the k6 script ran and its checks passed, but the `http_req_failed` threshold exits with code 99 because the script intentionally receives 401/429; the ZAP baseline timed out after 5 minutes and could not finish. Backend 93 tests pass; web 29 tests pass; Playwright 2 journeys passed locally. Nothing is committed or pushed; CI has not run on the Phase 2 changes.
