# Phase 9 report: Privacy, retention, settings, onboarding, help and app version check

Date: 2026-12-26. Requirement IDs: SET-01 to SET-08, STORE-01, PRIV-01 to PRIV-05.

Status: backend and web done and verified locally. Mobile screens and test added but Flutter/Dart are not installed locally, so mobile checks were not run. Playwright journeys were not added or run.

## Done

### Database (migration 13)
- `V13__settings_privacy.sql` adds to `organization`: `retention_months` (default 36, check 1..120), `round_robin_scope` (`OFF`/`ORGANIZATION`/`BY_SOURCE`, default `OFF`), `lost_requires_reason` (default false), `support_contact`, `help_text`. It grants `UPDATE` on `organization` to `crm_app`.
- New table `privacy_request` (type, status, subject name/phone/email, details, outcome, handled_by, due_at, completed_at, timestamps, version) with row-level security, tenant foreign keys and `GRANT SELECT, INSERT, UPDATE` to `crm_app`.
- Grants `DELETE` on `attachment` to `crm_app` so erasure can remove attachment rows after the stored file is deleted.
- Schema phase is now `9`; row-level security covers 28 tables.

### Backend
- `settings/SettingsController` + `SettingsService`: `GET /api/v1/settings` returns the organisation settings with `ETag: "<version>"`; `PATCH /api/v1/settings` requires `If-Match`, Admin only, validates `businessName`, `timezone` (must be a known `ZoneId`), `currency` (ISO 4217, 3 letters), `retentionMonths` (1..120), `roundRobinScope`, `lostRequiresReason`, `supportContact` (email or phone-like text, max 200) and `helpText` (max 1000). Stale `If-Match` gives 412, bad fields 400 `VALIDATION_FAILED`, non-Admin 403. Writes audit `SETTINGS_UPDATED`.
- `lost_requires_reason` is OR-ed with the per-stage flag in `LeadService.changeStage` and `LeadBulkService` (`CHANGE_STAGE`): a move to `LOST` without a reason gives 400 `LOST_REASON_REQUIRED` when either flag is set.
- `appconfig/AppConfigController` + `AppConfigProperties`: public `GET /api/v1/app-config?platform=ANDROID|IOS|WEB&version=x.y.z` reads `crm.app-config.*` (`APP_UPDATE_MESSAGE`, `APP_HELP_URL`, `APP_SUPPORT_CONTACT` optional env overrides). `updateRequired` is true when `version` is lower than `minimumSupportedVersion`; a missing `version` gives `updateRequired=false`; semver compare ignores pre-release/build suffixes; an unknown platform gives 400 `VALIDATION_FAILED`.
- `privacy/PrivacyRequestController` + `PrivacyRequestService`, Admin only:
  - `GET /api/v1/privacy-requests` with `status` and `type` filters and paging.
  - `POST /api/v1/privacy-requests` creates a request with `dueAt = now + 30 days` and audit `PRIVACY_REQUEST_CREATED`.
  - `GET /api/v1/privacy-requests/{id}` and `PATCH /api/v1/privacy-requests/{id}` with `If-Match`; audit `PRIVACY_REQUEST_UPDATED`.
  - Completing an `ERASURE` request runs `PersonalDataErasureService.eraseLeads`: leads matching the subject phone (E.164, raw or alternate) or lower-cased email are hard-deleted with cascaded history, follow-ups, visits and property links; attachment files are removed from object storage and their rows deleted. Audit `PRIVACY_ERASURE_COMPLETED` keeps counts without contact details.
  - Completing a `DO_NOT_CONTACT` request sets `do_not_contact = true` and `consent_status = WITHDRAWN` on matching leads; audit `PRIVACY_DO_NOT_CONTACT_COMPLETED`.
  - Completed or rejected requests cannot change again and need an outcome.
- `privacy/RetentionService` + `RetentionJob` (daily cron `crm.retention.cron`, default `0 30 2 * * *` UTC, enabled by `shared/config/SchedulingConfig`): for each organisation, LOST leads older than `retention_months` (by `COALESCE(lost_at, updated_at, created_at)`) and archived leads older than the cutoff are erased with the same erasure path; each organisation writes audit `RETENTION_PURGED` (actor SYSTEM, entity organisation, details `leadsErased`, `retentionMonths`).
- STORE-01: `POST /api/v1/me/deletion-request` (`AuthController` + `AuthService.requestAccountDeletion`) creates an `ERASURE` privacy request for the signed-in user with the user's name, email and phone (one open request per user, 409 `CONFLICT` otherwise) and returns 202.
- `SecurityConfig`: `/api/v1/app-config` is public (CSRF ignored); `/api/v1/settings`, `/api/v1/settings/**`, `/api/v1/privacy-requests`, `/api/v1/privacy-requests/**` require authentication and are Admin-only at the service level.
- Contract fix: `RoundRobinScope.enum` in `contracts/openapi.yaml` quotes `'OFF'` because YAML 1.1 parsed unquoted `OFF` as boolean `false`. Web generated API types were regenerated (no path or operation change: 80 paths / 110 operations).

### Tests
- `privacy/PrivacySettingsHttpTest` (Testcontainers, 4 tests): settings workflow (Admin only, ETag/If-Match 412, validation, audit, `lostRequiresReason` on lead move); erasure across files and history plus DO_NOT_CONTACT and request list filters; retention purge; app-config gate and own deletion request (202 and 409).
- Gates updated: `AuthorizationMatrixTest` (7 protected cases plus public `/api/v1/app-config`), `ContractTest` (settings, app-config, privacy CRUD, deletion-request 202/409), `FlywayMigrationTest` (13 migrations, schema phase 9, 28 RLS tables, new grants), `RowLevelSecurityTest` (28 policies, `privacy_request` tenant table), `TenantIsolationTest` (cross-tenant privacy-request calls).

### Web
- `web/src/api/phase9.ts`: typed client for settings (ETag/If-Match), app-config (public), privacy requests and account deletion request.
- `web/src/features/settings/SettingsPage.tsx` replaces the placeholder: Admin form for organisation settings (business name, timezone, currency, retention months, round-robin scope, lost reason requirement, support contact, help text); privacy requests create form, list and per-row status/outcome update; non-Admin sees "Settings are available to Admins."
- `web/src/features/help/HelpPage.tsx` (`/help`, linked in the main navigation): onboarding quick-start steps, support contact and help link from `/app-config`, update notice when required, app version details and a link to account deletion.
- `web/src/features/help/AccountDeletionPage.tsx` (`/account-deletion`, public): STORE-01 instructions for the mobile app and email route.
- Tests: `web/src/features/settings/Phase9Pages.test.tsx` (4 tests: settings save with If-Match, privacy create and update, non-Admin restriction, help page with update notice, public account deletion page).

### Mobile (not verified locally)
- `mobile/lib/features/help/help_screen.dart`: `/help` screen that calls `GET /app-config` with the platform and `0.1.0`, shows onboarding steps, update notice, support details, and a "Request account deletion" form that calls `POST /me/deletion-request`.
- Profile screen: new "Help & getting started" entry; router: new `/help` route.
- Test: `mobile/test/help/help_screen_test.dart`.

## Commands and results
- Backend `./mvnw -B -ntp verify` (Spotless check, Error Prone with `-Werror`, tests, jar): 127 tests, 0 failures, 0 errors, 0 skipped, BUILD SUCCESS.
- Contract check: `python infra/scripts/validate_openapi.py` passes (80 paths / 110 operations / 132 schemas).
- Web: `npm run format:check`, `npm run lint`, `npm run typecheck`, `npm test` (44 tests in 13 files) and `npm run build` all pass.
- Mobile: not run (Flutter/Dart not installed).

## Not done / known risks
- Mobile code and widget test were not compiled or run locally.
- Playwright journeys for Phase 9 (settings, privacy request, help, app-config) were not added or run.
- Retention job was tested by calling the service directly, not by waiting for the cron fire; the scheduler wiring is configuration only.
- App version gate uses the static version `0.1.0` in web (`WEB_APP_VERSION`) and mobile (`appVersion`); it must be bumped with the release.
- Round-robin scope is stored in settings but lead assignment round-robin behaviour itself was not changed in this phase.
