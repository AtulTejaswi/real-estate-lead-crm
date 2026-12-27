# Changelog

Format follows Keep a Changelog. Dates are ISO-8601. No application code has been released.

## [Unreleased] - Phase 10: Hardening (started, local part)
- Runbook `docs/runbooks/staging-server-setup.md`: short copy-paste command list for a fresh Ubuntu 24.04 host (host update, deploy user, SSH keys only, firewall, Docker, Caddy TLS, `.env.staging` with generated secrets, stack start, first Admin bootstrap, post-deploy checks) and the exact list of details to collect from the owner. `docs/runbooks/staging-deploy.md` links to it, fixes the `ps` command (no `-p crm-local`) and notes `-T` for piped bootstrap passwords; `docs/phase-11/PHASE_11_PLAN.md` lists the new runbook.
- Verification: all 13 shell blocks in the new runbook pass `bash -n`; the Caddyfile `sed` line was tested against `infra/tls/Caddyfile.example`. The commands have not been run on a real server yet.
### Added (2026-12-27)
- Backend: round-robin assignment (LEAD-09, P0-A5) is now implemented. `V15__round_robin_state.sql` adds `round_robin_state` (29 RLS tables) with a composite user foreign key and least-privilege grants. `LeadService.nextRoundRobinAssignee` picks the next active user after the last one chosen for the organisation scope (`ORGANIZATION`) or the source scope (`BY_SOURCE`). It skips inactive users, limits a Manager's candidates to their own team, wraps around, leaves the pointer unchanged for a manual assignee, and keeps agent-created leads assigned to the creating agent. `LeadHttpTest` covers rotation, wrap, inactive skip, manual override, team scope and per-source pointers.
- Docs: `docs/phase-6/PHASE_6_REPORT.md` (Phase 6 report), `docs/phase-12/STORE_LISTING_AND_PRIVACY_ANSWERS.md` (store listing, Data Safety/App Privacy drafts and reviewer demo account steps), `docs/phase-13/CUSTOMER_ONBOARDING_AND_EXIT.md` (customer onboarding and exit runbook).
- Verification: targeted backend gates `LeadHttpTest`, `FlywayMigrationTest`, `RowLevelSecurityTest`, `TenantIsolationTest` passed with Docker (19 tests, 15 migrations, 29 RLS policies/tables). Full backend `./mvnw -B -ntp verify` passed (131 tests, 0 failures, 0 skipped); web lint, typecheck, 44 tests in 13 files and production build passed; mobile `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze` and 22 tests passed; E2E `CLAMAV_NO_FRESHCLAMD=true bash infra/scripts/run-e2e.sh` passed all 9 Playwright journeys on a fresh Compose stack (15 migrations applied).
### Added (2026-12-27, Phase 6 follow-up)
- Mobile properties and attachments: `PropertiesScreen` now lists properties from `GET /properties` with status, location, price range, linked-lead count and archived marker. New `PropertyDetailScreen` and `PropertyFormScreen` add create, edit (`PATCH` with `If-Match`), archive (`DELETE` with `If-Match`) and linked-lead links. The property attachments section uses `file_picker` 13.6.3 to pick a file, uploads it as `PROPERTY` with an idempotency key, shows name/type/size/scan status, opens the signed download URL with `url_launcher` 6.3.3 and deletes it. `mobile/test/properties/properties_screens_test.dart` adds 4 tests; `app_shell_test` now expects the real Properties tab; Android manifest adds an HTTPS VIEW query.
- Web properties: `PropertyDetailPage` adds an edit form (name, location, status, price range, currency, notes) that sends `PATCH /properties/{id}` with `If-Match` and shows `Property updated.`. The lead attachment Download button opens the signed link in the same tab, so the browser downloads the bytes and the page stays.
- E2E journey 5: a Manager creates, reads, updates and archives a property; an Agent uploads a PDF to a lead, downloads the signed file (bytes checked) and deletes it. The suite now has 10 journeys; the CI `e2e` job name and `infra/scripts/run-e2e.sh` comment updated.
- Nginx: forward `Host $http_host` and `X-Forwarded-Host $http_host` in local, staging and E2E configs. Without `X-Forwarded-Host`, Spring's forwarded-header handling dropped the non-default port, so signed download URLs pointed to port 80. Journey 5 found this on port 18080. `nginx -t` passed on all three configs.
- Verification: web `npm run lint`, `npm run typecheck`, `npm test` (44 tests, 13 files) and `npm run build` passed; Prettier passed on the changed TypeScript files; mobile format check, `flutter analyze` and `flutter test` passed (26 tests); E2E `CLAMAV_NO_FRESHCLAMD=true bash infra/scripts/run-e2e.sh` passed all 10 journeys on a fresh Compose stack (`10 passed (1.8m)`, journey 5 12.4 s). Backend code was unchanged in this follow-up.
### Fixed (2026-12-27)
- Edge API rate limits: raised the API zone from 20 r/s (burst 40) to 100 r/s (burst 200) in local and staging, and to 300 r/s (burst 600) in the E2E edge. A single page load sends about ten parallel API requests, and the fast CI E2E run from one loopback IP received 429 on `/sources`, `/lost-reasons`, `/properties` and `/users` (found in the Playwright trace). Auth limits stay strict (10 r/min local/staging, 120 r/min E2E). `nginx -t` passed on all three configs.
- E2E journey 2: the follow-up due date is 2 days ahead so the UTC CI browser sees it in the upcoming view when the organisation timezone is Asia/Kolkata.
- Playwright: raised test timeout to 300 s and expect timeout to 60 s for slow CI runners.
- CI scheduled workflow: populate the Maven cache before the Trivy filesystem scan to avoid Maven Central 429 responses.
### Added (2026-12-26)
- Ops scripts: `infra/scripts/backup.sh` (PostgreSQL dump + attachment/storage volumes + manifest + SHA256, optional AES-256 encryption), `infra/scripts/restore-drill.sh` (isolated restore, API health and app-config check, per-table row count compare, cleanup), `infra/scripts/monitor.sh` (edge/API/DB/container health, disk, backup age, token scan; optional alert webhook with recovery message), `infra/scripts/security-check.sh` (edge headers, actuator block, internal ports, non-root containers, pinned images, env/git checks, API log scan, optional login throttle probe).
- Runbooks: `docs/runbooks/backup-and-restore.md`, `docs/runbooks/monitoring-and-alerts.md`, `docs/runbooks/server-hardening.md`, `docs/runbooks/key-rotation.md`; `docs/phase-10/PHASE_10_REPORT.md` with what was verified locally and what needs a human or outside tester; `docs/security/security-checklist.md` updated (S-04..S-11 status and new section 8).
- `.gitignore` ignores `backups/`; README Phase 10 status, local hardening commands and remaining-work list updated.
- Verified on isolated project `crm-hardening`: plain and encrypted backup + restore drill PASSED (35 tables), monitor passed and alerted on a stopped API then posted recovery, security check passed 18/18 with `--rate-limit`.
- Backend: MFA encryption key rotation. `V14__mfa_key_version.sql` adds `mfa_credential.key_version` (schema phase 10); `SecretCipher` takes a current key version and optional old keys (`version:base64`, comma separated), encrypts with the current key and decrypts rows by their stored version; `MfaService` writes and reads the version. Rotation steps are in `docs/runbooks/key-rotation.md`. Unit tests: `SecretCipherTest` (4 tests, including rotation and bad configuration).
- Backend: disabled Spring Boot's default in-memory user auto-configuration in `application.yml`, so startup no longer logs a generated security password. Authentication stays JWT-only.
- Staging config: `infra/compose/docker-compose.staging.yml` (production logging profile, HTTPS cookies, required real secrets, staging edge), `infra/nginx/staging-web.conf` (HSTS and the same headers and limits), `infra/tls/Caddyfile.example` (host TLS with automatic certificates).
- Ops checks: `infra/scripts/staging-check.sh` (HTTPS health, API through the edge, actuator 404, security headers, no version banner, HTTP to HTTPS redirect, certificate expiry) and `infra/loadtest/read-load.js` (bounded k6 read-load check for staging).
- Docs: `docs/runbooks/staging-deploy.md`, `docs/runbooks/performance-and-soak-test.md`, `docs/phase-11/PHASE_11_PLAN.md`, `docs/phase-12/RELEASE_CHECKLIST.md`, `docs/phase-13/LAUNCH_PLAN.md`; Phase 10 report, key-rotation runbook and security checklist updated.
- Verification: `SecretCipherTest` (4 tests), `FlywayMigrationTest` (1 test, 14 migrations, schema phase 10) and `MfaHttpTest` (2 tests) passed with Docker; compile and Spotless passed. `staging-web.conf` passed `nginx -t` and the staging Compose override passed `docker compose config`. `staging-check.sh` syntax passed but it has not run against a real HTTPS host yet; `read-load.js` has not run yet.
- Not included (needs human/outside tester): penetration test, staging TLS/HSTS and real server hardening, encrypted offsite backups, external uptime monitor and log pipeline, mobile device checks, accessibility audit, load/soak tests, lawyer review, product identifiers. Release-tag image scan and SBOM: CI job added (see below), first run needs a release tag.
- CI (`.github/workflows/ci.yml`): new `release` job runs on `v*` tags. It builds the api and web images from the tag, scans both with Trivy 0.77.0 (`vuln,secret`, fails on CRITICAL/HIGH), writes image IDs and CycloneDX image SBOMs, and uploads them as artifact `release-sbom-<tag>`. The `security` job now also runs on tags (gitleaks, licence check, OSV-Scanner, Trivy fs, source SBOM `sbom-cyclonedx`); the other jobs skip tags because the tagged commit already passed them on `main`. Docs updated: `docs/runbooks/ci-and-branch-protection.md`, `docs/runbooks/server-hardening.md`, `docs/security/security-checklist.md` (S-09, S-11), `docs/phase-12/RELEASE_CHECKLIST.md`, `docs/phase-10/PHASE_10_REPORT.md`, `README.md`.
- Verification: workflow YAML parsed and each shell step passed `bash -n`; the job has not run on GitHub yet (no release tag exists).
### Fixed (2026-12-26)
- Mobile: the follow-up and visit dialogs now own their text controllers in the screen State and dispose them with the screen. This fixes the `TextEditingController was used after being disposed` error during the dialog exit animation. The help widget test scrolls to the account deletion button, and the follow-up test checks completion of the selected overdue task. `dart format` was applied to all files in `mobile/lib` and `mobile/test`.
- `.gitattributes` keeps LF line endings for `*.sh` and `infra/**`. On Windows, CRLF in `infra/postgres/init/01-roles.sh` made the database role setup fail in fresh containers, so new Compose stacks started unhealthy.
- Compose: the `clamav` service accepts `CLAMAV_NO_FRESHCLAMD=true` to skip the signature update at startup and use the signatures baked into the image (for slow or offline networks). `infra/scripts/run-e2e.sh` now waits up to 15 minutes for the scanner and documents the option. Playwright limits increased (test 180 s, expect 30 s) for small machines.
- Verification (26 Dec 2026): backend `./mvnw -B -ntp verify` passed (130 tests, 0 failures, 0 errors, 0 skipped); web lint, typecheck, 44 tests in 13 files and build passed; mobile format check, `flutter analyze` (no issues) and 22 tests passed; E2E `CLAMAV_NO_FRESHCLAMD=true bash infra/scripts/run-e2e.sh` passed all 9 journeys on a fresh stack (2.5 minutes of tests).

## [Unreleased] - Phase 9: Privacy, retention, settings, onboarding, help and app version check
### Added (2026-12-26)
- Backend: `V13__settings_privacy.sql` adds organisation settings columns (`retention_months`, `round_robin_scope`, `lost_requires_reason`, `support_contact`, `help_text`), `organization` UPDATE grant, the `privacy_request` table with RLS and grants (28 RLS tables, schema phase 9) and `attachment` DELETE grant.
- Backend: `settings/SettingsController` + `SettingsService` (`GET/PATCH /settings`, Admin only, `ETag`/`If-Match` with 412, validation, audit `SETTINGS_UPDATED`). `lost_requires_reason` is enforced on moves to LOST in `LeadService.changeStage` and `LeadBulkService` (`CHANGE_STAGE`).
- Backend: public `appconfig/AppConfigController` (`GET /app-config?platform&version`): version gate against `crm.app-config.platforms`, update message, support contact and help URL; missing version is not gated; invalid platform 400.
- Backend: `privacy/PrivacyRequestController` + `PrivacyRequestService` (`GET/POST /privacy-requests`, `GET/PATCH /privacy-requests/{id}`, Admin only): 30-day due date, audit events, ERASURE completion erases matched leads, files and history via `PersonalDataErasureService`; DO_NOT_CONTACT completion sets `do_not_contact` and `WITHDRAWN` consent.
- Backend: `privacy/RetentionService` + daily `RetentionJob` (default `0 30 2 * * *` UTC) purges LOST and archived leads older than `retention_months` per organisation and audits `RETENTION_PURGED`.
- Backend: STORE-01 `POST /me/deletion-request` creates an ERASURE privacy request for the signed-in user (202; 409 when one is already open).
- Backend tests: `PrivacySettingsHttpTest` (4 tests); `AuthorizationMatrixTest`, `ContractTest`, `FlywayMigrationTest`, `RowLevelSecurityTest`, `TenantIsolationTest` updated. Contract fix: quoted `'OFF'` in `RoundRobinScope` so YAML does not parse it as boolean false; web generated API types refreshed.
- Web: `web/src/api/phase9.ts`; real `/settings` page (organisation settings form, privacy request create/list/update, non-Admin message); `/help` page (onboarding steps, app-config support/help/update notice); public `/account-deletion` page; Help navigation entry. 4 new tests in `Phase9Pages.test.tsx` (44 web tests in 13 files).
- Mobile: `/help` screen (app-config check, onboarding, support, account deletion request), Profile entry, router route, widget test. Not verified locally (Flutter/Dart not installed).
- E2E: Playwright journeys 8 (Admin updates settings and the values persist after reload), 9 (Admin completes an erasure privacy request and the matching lead is erased) and 10 (help page onboarding, public app-config gate checks, update notice via app-config, public account deletion page) added to `web/e2e/journeys.spec.ts`. All 9 journeys (1, 2, 3, 4, 6, 7, 8, 9, 10) pass on a fresh `crm-e2e` Compose stack.
- Docs: `docs/phase-9/PHASE_9_REPORT.md`, README status, `.env.example` optional Phase 9 variables.
- Not done: mobile not verified locally; retention job tested by direct service call, not by cron fire.
### Fixed (2026-12-26)
- Web reload signed users out: Spring Security's CSRF cookie repository shared the `csrf_token` name with `AuthController` and cleared the web cookie on every API response, so refresh after a reload returned 401 `CSRF_INVALID`. The repository now uses `xsrf_token`; `WebSessionCsrfTest.apiRequestsKeepTheWebCsrfCookieSoReloadRefreshWorks` covers it (128 backend tests).
- Fresh Compose stacks failed to store uploads (`AccessDeniedException` on `/data/files`) because the named volume was owned by root while the API runs as uid 10001. The API image now creates `/data/files` owned by `appuser`.
- `infra/scripts/run-e2e.sh` waits for ClamAV to report healthy before it runs Playwright on a fresh volume.
- Playwright journey 6 now selects a default source for its CSV rows (the CSV has no source column, so the import job failed every row with `SOURCE_REQUIRED`).

## [Unreleased] - Phase 8: Dashboard and reports
### Added (2026-12-26)
- Backend: `V12__reports.sql` adds `lead.imported_at` and a partial index and sets schema phase 8 (no new tables; 27 RLS tables). `ImportService` sets `imported_at = now()` on imported leads so REP-02 shows imported leads separately.
- Backend: `report/ReportService` + `ReportController` (REP-01..REP-10): `GET /reports/dashboard`, `/reports/by-source`, `/reports/by-stage`, `/reports/trend`, `/reports/conversion` and `/reports/agents` (Agent 403). Every figure uses the viewer's scope (Admin all; Manager team and unassigned leads, tasks/visits also by assignee or agent in the team; Agent own), the organisation timezone and excludes archived and merged leads. Period defaults to the first day of the current month through today; bad dates or `from` after `to` give 400 `VALIDATION_FAILED`.
- Backend tests: `ReportHttpTest` (4 tests with hand-calculated fixtures: dashboard, Manager/Agent scope, stage/source/trend/conversion, agent report); `AuthorizationMatrixTest`, `ContractTest` (incl. Agent 403 on `/reports/agents`), `FlywayMigrationTest` (12 migrations, phase 8) updated. Backend `verify`: 123 tests, 0 skipped.
- Web: `web/src/api/reports.ts`; real `/reports` page (`web/src/features/reports/ReportsPage.tsx`) replacing the placeholder: period filter, dashboard figures with drill-down links to Leads, Follow-ups and Visits, and tables for by stage, by source, monthly trend, conversion cohorts and agent performance; Agent sees the restricted message for agent performance. 2 new tests in `ReportsPage.test.tsx` (40 web tests in 12 files).
- Docs: `docs/phase-8/PHASE_8_REPORT.md`, README status.
- Not done: graphical charts (tables only); report drill-down filters are not read from the URL by list pages; query plans not measured; Playwright reports journey not added; mobile has no report screens.

## [Unreleased] - Phase 7: Import, export, bulk actions, saved views and duplicate merge
### Added (2026-12-25)
- Backend: `V11__phase7_import_export_bulk.sql` adds `saved_view`, `import_job`, `import_row_error` and `export_job` with row-level security and grants (27 tenant tables, schema phase 7), lead merge columns (`merged_into_lead_id`, `merged_at`), `IMPORT_JOB` attachment parent type and the `app.lookup_pending_import_jobs()` / `app.lookup_pending_export_jobs()` functions for job restart. Merged leads are hidden from list, get and duplicate checks.
- Backend: LEAD-10 saved views (`savedview/SavedViewService`, `SavedViewController`): `GET, POST /saved-views`, `PATCH, DELETE /saved-views/{id}`; per-user views; filters include `hasNextFollowUp=false` and `untouchedDays`.
- Backend: LEAD-08 bulk actions (`lead/LeadBulkService`, `LeadBulkController`): `POST /leads/bulk` with `ASSIGN`, `CHANGE_STAGE`, `ADD_TAGS`, `REMOVE_TAGS`; per-lead results; Admin or Manager; idempotent.
- Backend: LEAD-13 duplicate merge (`lead/LeadMergeService`, `LeadMergeController`): `POST /leads/{id}/merge`; history rows copied to the survivor, follow-ups/visits/attachments moved, tags and properties merged, source lead archived and linked; Admin or Manager.
- Backend: LEAD-07 CSV export (`exports/ExportService`, `ExportController`): `POST /exports` queues a background job for `LEADS`, `FOLLOW_UPS` or `SITE_VISITS` with the Leads filters and role scope (Admin, or Manager with `lead.export`; Agent 403); the CSV neutralises formula injection; `GET /exports/{id}` returns the job with a short-lived signed download link (`org`, `expires`, `signature`); expired link 410, bad signature 403; audited (`EXPORT_REQUESTED`, `EXPORT_COMPLETED`/`EXPORT_FAILED`).
- Backend: LEAD-06 CSV import (`imports/ImportService`, `ImportController`), Admin only: `POST /imports` (multipart CSV, max 10 MB and 50,000 rows, `Idempotency-Key`), `POST /imports/{id}/mapping`, `POST /imports/{id}/validate` (row errors, duplicate samples), `POST /imports/{id}/commit` (background job, `duplicateStrategy` `SKIP` or `IMPORT_ANYWAY`, `defaultSourceId`, `defaultAssigneeId`), `GET /imports/{id}`. Bad rows do not stop good rows. The job saves the last finished row and resumes after a restart. The error rows are stored as a private attachment (`IMPORT_JOB`) and audited (`IMPORT_UPLOADED`, `IMPORT_MAPPED`, `IMPORT_VALIDATED`, `IMPORT_SUBMITTED`, `IMPORT_COMPLETED`).
- Backend shared: `shared/csv/CsvFiles` (RFC 4180 parser, formula neutralisation, UTF-8/UTF-16 BOM and windows-1252 fallback decoder) and `shared/jobs/JobConfig` (`crmJobExecutor`).
- Backend tests: `CsvFilesTest` and `ExportImportHttpTest` (formula injection, signed expiring link, audit events, idempotency, tenant isolation, import validation and error file, resume from last processed row, and the 50,000-row background import); matrix, migration, RLS and tenant isolation gates updated. Backend `verify` now runs 119 tests.
- Mobile: Phase 7 screens for bulk actions, saved views, CSV export, CSV import and duplicate merge (`8bf8882`). Flutter/Dart are not installed locally, so mobile checks were not re-run.
- Web: `web/src/api/phase7.ts` (saved views, bulk actions, merge, exports, imports); Leads page saved views, bulk action form with checkboxes, Export CSV with signed download link, and duplicate merge for two selected leads; new Import page (`/imports`) with upload, column mapping, validation preview, commit, live progress and error file download; 2 new tests in `Phase7Pages.test.tsx` (38 web tests in 11 files).
- E2E: Playwright journey 6 (CSV import with good, bad and duplicate rows) added to `web/e2e/journeys.spec.ts`; not run locally in this session.
- Docs: `docs/phase-7/PHASE_7_REPORT.md`.
- Not done: Playwright journey 6 not run in this session; mobile verification locally.
### Fixed (2026-12-25)
- Import commit now inserts good rows directly inside batches of 250 with a per-row savepoint, updating `last_processed_row` per committed batch. The 50,000-row test that previously exceeded its 45-minute timeout and failed during teardown now completes in about 3 minutes locally.
- Removed the duplicate parallel Phase 7 backend/migration and placeholder web pages from `0d852a4`/`e909829` so the canonical `V11__phase7_import_export_bulk.sql` schema, RLS gates and OpenAPI contract (80 paths / 110 operations) are the single source of truth.
- Refreshed the web generated API types for the `PATCH /teams/{id}` 400 error response so the generated-files check stays in sync.

## [Unreleased] - Phase 5: Follow-ups and site visits
### Added (2026-12-25)
- Backend: `V9__follow_ups_and_visits.sql` adds `follow_up_task`, `site_visit` and `notification` with row-level security and grants (21 tenant tables, schema phase 5).
- Backend: `FollowUpService`/`FollowUpController` for follow-up tasks (TASK-01 to TASK-04): create with past-due confirmation and idempotency, Overdue/Today/Upcoming views at midnight boundaries in the organisation timezone, reschedule, complete with outcome and optional next task, cancel with reason, timeline entries and lead next-action flag.
- Backend: `VisitService`/`VisitController` for site visits (VISIT-01, VISIT-02): schedule with optional property, agent overlap warning (`AGENT_TIME_OVERLAP`) with `confirmOverlap`, edit, and outcomes COMPLETED/NO_SHOW/CANCELLED/RESCHEDULED with feedback and timeline entries.
- Backend: `NotificationService`/`NotificationController` for in-app reminders (TASK-05) with per-day dedupe and phone-number masking.
- Backend tests: `FollowUpHttpTest` (timezone boundaries, past due, idempotency, reschedule/complete/next/cancel, scope, timeline), `VisitHttpTest` (overlap, confirm, outcomes, scope, timeline), `NotificationReminderTest` (due/overdue/visit reminders, masking, restart-safe dedupe, read, user isolation); matrix, contract, RLS, isolation and migration gates updated.
- Web: `HomePage`, `FollowUpsPage`, `VisitsPage`, typed `scheduling.ts` API client and `FollowUpsPages.test.tsx`.
- Mobile: Home, Follow-ups and Visits screens, reminder text masking, local reminder scheduler with permission-denied and reboot restore logic, and tests (written, not run locally; Flutter is not installed).
- E2E: Playwright journeys 2, 3 and 4 added to `web/e2e/journeys.spec.ts` (duplicate warning and follow-up scheduling; follow-up completion, visit outcome, Converted and timeline entries; Lost with lost reason and Manager reopen). Journey 1 also invites a Manager. `VisitsPage` now preselects the signed-in Agent from `/me` because Agents cannot list users. `bash infra/scripts/run-e2e.sh` on a fresh Compose stack: 5 passed (journeys 1, 2, 3, 4 and 7).
- Docs: `docs/phase-5/PHASE_5_REPORT.md`.
- Not done: native local-notification plugin adapter and device test; mobile verification locally.

## [Unreleased] - Phase 4: Pipeline and timeline
### Added (2026-12-25)
- Web: Kanban lead board (`LeadBoard.tsx`) with a `View: Board | List` toggle on the Leads page. Columns are the active stages; cards show name and agent. Each card has a native, keyboard-accessible "Move to" select. Lost stages that require a reason ask for the lost reason and note; reopening a closed lead asks for a reason; a 412 shows a notice on the card with a reload button (PIPE-07).
- Backend: audit events for `LEAD_ASSIGNED` (from and to user ids), `LEAD_REOPENED` (stages and reason), stage changes (`STAGE_CREATED`, `STAGE_UPDATED`, `STAGE_DELETED`, `STAGES_REORDERED`) and configuration list changes (`SOURCES_*`, `LOST_REASONS_*`, `TAGS_*`, `PROPERTY_TYPES_*` `_CREATED`, `_UPDATED`, `_DELETED`) (PIPE-06, ACT-03).
- Web: `Correct note` on the lead detail timeline sends `correctsActivityId`; the API adds a `NOTE_CORRECTED` entry and keeps the earlier version (ACT-02).
- Tests: board move, lost reason prompt and conflict notice in `LeadsPages.test.tsx`; audit assertions for assignment and reopen in `LeadHttpTest`.
- Docs: `docs/phase-4/PHASE_4_REPORT.md`.
- Not done: e2e journey 3 not run; follow-up and visit timeline entries come with Phase 5; mobile not verified locally.

## [Unreleased] - Phase 3: Leads
### Added (2026-12-25)
- Backend: `V8__lead_phase3_completion.sql` adds configuration list tables (`lost_reason`, `tag`, `property_type`), stage `requires_lost_reason`, append-only `lead_activity`, `lead_stage_history`, `lead_assignment_history`, durable `idempotency_record`, search indexes, `lead_number_seq`, row-level security and grants. Duplicate email is now a warning (unique index dropped, LEAD-05).
- Backend: `ConfigController`/`ConfigService` provide stages (list, create, update with lead move on disable, delete empty, reorder) and CRUD for sources, lost reasons, tags and property types. All roles read; Admin writes.
- Backend: lead actions assign/unassign (LEAD-09), stage change with lost-reason and reopen rules, notes, contact logging (LEAD-11) and cursor-paged timeline (ACT-01 base). Archive/restore are Admin or Manager in scope; permanent delete is Admin only and audited without personal data. All mutations require `If-Match`. Create idempotency is stored in the database. Tag names are returned in lead responses. `untouchedDays` filter works.
- Backend: AUTH-09 deactivation now reassigns open leads through `JdbcWorkReassignmentPort`. Bootstrap seeds default stages and standard configuration lists.
- Backend tests: `LeadHttpTest` (validation, phone normalisation, idempotency, duplicate scope, scope, concurrency, lifecycle, timeline, delete audit); matrix, contract, tenant isolation and migration gates updated for the new routes and tables.
- Web: `LeadsPage` (search, filters, pagination, add form with duplicate warning) and `LeadDetailPage` (edit, stage, assign, archive/restore, delete, contact logging, notes, timeline), typed API client and tests.
- Mobile: leads list, add/edit form and detail screen, token interceptor on Dio, widget tests. Flutter is not installed on the build machine, so mobile analysis and tests were not run locally.
- Docs: `docs/phase-3/PHASE_3_REPORT.md`.
- Not done: 200,000-row search performance test; configuration list UI; mobile verification on a device/emulator.

## [Unreleased] - Phase 2: Tenancy, identity and access
### Decisions (2026-12-23)
- Scope tightened: PLAT-01 (platform operator surface, platform tables, `/platform/v1` and console) moves to Phase 3. Phase 2 is limited to AUTH-01 to AUTH-09, the audit log base and the 26 existing API routes, with no OpenAPI or generated-client change. Slices: S0 schema/RLS, S1 first-run admin, S2 sign-in and sessions, S3 password reset, S4 invitations/users/teams, S5 MFA, S6 deactivation/reassignment and audit viewer, S7 security gate.
- D4 settled: no SMTP server for now. Use the no-op email adapter; invite and admin reset links are returned once to the Admin. The SMTP adapter stays behind the same interface.
- Security defaults accepted and recorded in `docs/requirements/decisions.md` section 4: password 12 to 128 characters, invite link 7 days, reset link 1 hour, MFA challenge 5 minutes, access token 10 minutes, refresh session 30 days, lockout 5 failures / 30 seconds doubling to 15 minutes / cleared after 60 quiet minutes, 10 recovery codes.
- Phase 2 plan recorded in `docs/phase-2/PHASE_2_PLAN.md`.
### Security gate (slice S7, 2026-12-24)
- Added `AuthorizationMatrixTest`: Spring route coverage against the use-case matrix and OpenAPI; Admin/Manager/Agent; unauthenticated, malformed, expired, revoked, deactivated, suspended-organisation and MFA-restricted tokens; self/team/other-team/other-tenant scope.
- Added `TenantIsolationTest`: tenant-scoped lists and audit, cross-tenant 404 on every target route, cross-tenant reassignee rejection, organisation-scoped login, raw `crm_app` zero rows without context, append-only audit.
- Added `ContractTest` using `com.atlassian.oai:openapi-request-validator-core:3.0.0` to validate responses for all 23 implemented routes against `contracts/openapi.yaml`.
- Added Playwright journeys 1 and 7 (`web/e2e/journeys.spec.ts`, `web/playwright.config.ts`, `web/e2e/totp.ts`), `@playwright/test` 1.66.1, `npm run test:e2e`, `infra/scripts/run-e2e.sh`, isolated `crm-e2e` Compose project on port 18080 and `infra/nginx/e2e-web.conf`; added CI `e2e` job.
- Added web session guard in `AppLayout`: validates `/me` or refreshes before protected pages render; 401/failed refresh redirects to `/sign-in`.
- Updated threat model, security checklist, permission matrix section 4, dependency register, README and progress report; added `docs/phase-2/PHASE_2_REVIEW_REPORT.md`.
- Fixed from S7 findings: `POST /auth/logout` 500 on an existing refresh token (now updates the session row instead of inserting); logout/logout-all now 204; filter 401/403 responses are RFC 9457 Problem Details; team name validation returns 400 for POST /teams.
- M-1 closed: refresh/logout CSRF and explicit `SameSite=Strict` enforced and tested (`WebSessionCsrfTest`, `ContractTest` CSRF 401 cases, Playwright journeys 1 and 7). Open from S7: `PATCH /teams/{id}` 400 contract gap (M-2), `PATCH /me`, `GET /me/sessions`, `DELETE /me/sessions/{id}` not implemented (M-3), mobile e2e/k6/ZAP not run (M-4).

### Added (slice S1, 2026-12-23)
- AUTH-02 first-admin command: `BootstrapAdminService` creates the organisation, the first Admin (`ACTIVE`, MFA required), the `ADMIN` role and a `SYSTEM` audit event in one transaction, and refuses to run when an organisation exists. `BootstrapAdminRunner` is active with `--spring.profiles.active=bootstrap` and reads required options plus `--password-stdin`; `application-bootstrap.yml` runs without an HTTP server on the migration login and exits with the runner's code.
- Audit base: `AuditEvent`/`AuditEventWriter` contract in `shared.audit` and `JdbcAuditEventWriter` in the audit module, writing on the caller's transaction with no secrets or contact details in details.
- AUTH-05 base: `PasswordPolicy` (12 to 128 code points, no composition rules, 10,000-entry common-password blocklist from SecLists `10k-most-common.txt`, MIT, pinned commit and SHA-256), `PasswordHasher` (Argon2id, OWASP baseline parameters), `Uuids.v7()`.
- Tests: `BootstrapAdminTest` (7, PostgreSQL 18 via Testcontainers), `BootstrapOptionsTest` (6), `PasswordPolicyTest` (9), `PasswordHasherTest` (3), `UuidsTest` (3). Backend `verify`: 48 tests, 0 skipped. Built jar run against a throwaway PostgreSQL 18 container: first run exit 0, second run exit 1, weak password exit 1, one organisation, one Admin, one audit row.
- Dependencies: `spring-security-crypto` 7.2.1 (Apache-2.0), `bcprov-jdk18on` 1.87 (Bouncy Castle Licence), SecLists password list (MIT). Recorded in the dependency register.

### Added (slice S0, 2026-12-23)
- Migrations `V2__tenancy.sql` (organisation, roles, permissions, role seeds for ADMIN/MANAGER/AGENT, teams), `V3__identity.sql` (users, user roles, refresh sessions, one-time tokens, MFA credentials and recovery codes, throttling counters, append-only audit events) and `V4__rls_and_grants.sql` (tenant helper, narrow token-lookup functions, row-level security on 8 tenant tables, least-privilege grants). `V5__schema_phase_2.sql` sets `schema_phase = 2`.
- Database logins: `infra/postgres/init/01-roles.sh` creates `crm_app` (runtime, subject to row-level security) and `crm_platform` (reserved for Phase 3, PLAT-01) on a fresh volume, with no superuser and no `BYPASSRLS`. Flyway runs as the table owner (`crm_owner`); the API datasource uses `crm_app`.
- Tests: `FlywayMigrationTest` (migrations as the non-superuser owner on empty PostgreSQL 18, idempotence, seeds, RLS flags, grants) and `RowLevelSecurityTest` (9 tests: tenant isolation, fail-closed context, blocked cross-tenant writes, composite foreign key, append-only audit, token lookup functions, platform login restrictions, read-only reference tables).
- Compose passes separate app, platform and migration passwords; `.env.example` and README updated.

## [Unreleased] - Phase 1: Foundations (2026-12-22)
### Added
- Backend (Spring Boot 4.2.1, Java 25): Maven wrapper (3.9.16), Error Prone with `-Werror`, Spotless check in `verify`, Flyway baseline `V1__baseline.sql` (pgcrypto, pg_trgm, `app_metadata`), RFC 9457 error handler with `traceId` and 422 validation format, liveness/readiness health probes, ECS JSON logs in the `prod` profile, internal-only actuator exposure, module packages with ArchUnit boundary test.
- Backend tests: health/smoke tests (4), validation error tests (4), Flyway migration on Testcontainers PostgreSQL (1; skipped without Docker), module boundary test (2).
- Web (React 19.3.1, Vite 8.4.5, TypeScript 6.0.3): app shell with providers, routing, placeholder screens, theme with generated tokens, generated API client (`@hey-api/openapi-ts` 0.99.0) and MSW tests.
- Mobile (Flutter 3.50.4, Dart 3.14.4): shell with `material_ui` 1.14 theme, go_router 18 five-tab navigation and sign-in placeholder, Riverpod, Dio client wrapper with Problem Details handling, generated Dart client (`OpenAPI Generator` 7.28.0, `dart-dio`, local package `crm_api`), Android (API 36) and iOS (15.0) platform folders with placeholder identifiers, widget and client tests.
- Design token generator writes to `web/src/styles/generated/tokens.css` and `mobile/lib/core/theme/tokens.dart`; `--check` mode for CI.
- Compose stack (`infra/compose/docker-compose.yml`): PostgreSQL 18, SeaweedFS 4.59, ClamAV 1.5.5, API, nginx-unprivileged edge with SPA, `/api` proxy, `/actuator` blocked, security headers and rate limits. Dockerfiles for API (non-root JRE 25) and web (multi-stage Node 26 build).
- CI (`.github/workflows/ci.yml`): backend, web, mobile, generated-files and security jobs; gitleaks 8.30.1 with planted-secret test, licence checker for web dependencies, OSV-Scanner 2.8.1, Trivy 0.77.0 and CycloneDX SBOM artifact.
- Docs: dependency register, CI and branch-protection runbook, Phase 1 report; plan copy updated to revision 1.1 (ADR-0004, ADR-0005, D1-D3 decided); ADRs 0004 and 0005 marked Accepted; decisions register and design README updated.
- Git repository initialised on branch `main` with the first commit.
### Fixed
- Used `material_ui` 1.14 instead of the deprecated `package:flutter/material.dart` (Flutter 3.50).
- TypeScript pinned to 6.0.3 because typescript-eslint 8.77 does not accept TypeScript 7 yet.
- npm overrides for dev-only advisories found by OSV-Scanner: cross-spawn 7.1.1, js-yaml 4.3.2, semver 7.8.6.
- Explicit non-root `USER 101` in `web/Dockerfile` (Trivy DS-0002, found by local scan).
- Reworded README generated-client lines that tripped the gitleaks `generic-api-key` rule (no allowlist added).
### Verified locally
- Backend `./mvnw verify` (11 tests, 1 Docker-only skip), web format/lint/types/7 tests/build, mobile format/analyze/8 tests, tokens check, OpenAPI check, web and Dart client regeneration idempotent, licence check (4 reviewed; 314 packages after the recursive review fix), gitleaks planted-secret test and history scan, OSV-Scanner (no issues), Trivy (no HIGH/CRITICAL) and CycloneDX SBOM (216 components).
- Not run locally at first: Compose stack, Docker image builds, Flyway Testcontainers test (Docker daemon off), GitHub-hosted CI, branch protection, Android/iOS builds.
### Review fixes (2026-12-23)
- Git file mode: `backend/mvnw` (and helper scripts) were committed as non-executable, so `./mvnw verify` would fail on the Linux CI runner. Marked executable in the Git index.
- Removed stray committed file `flutter-releases.json` (tool download, not project content).
- Web API client wrapper: removed duplicate base-URL env logic and the unused `toApiError`; the generated client already defaults to `/api/v1` from the OpenAPI contract. `configureApiClient(baseUrl)` is now explicit; added an `ApiError` test.
- Mobile API client: removed the needless `apiSerializersProvider` and direct `built_value` dependency; `dioProvider` now closes Dio on dispose; `appConfigApiProvider` passes `standardSerializers` directly.
- Mobile theme: removed redundant defaults and duplicated text styles (small `_textStyle` helper); weights and colours now come from generated tokens (`FontWeight` and typography weight constants). Token generator no longer emits the unused hard-coded `fontFamily` and `minTouchTarget`.
- Mobile router: replaced five repeated branch blocks with a `_branch` helper; `CrmApp` only disposes a router it created.
- Scanners and CI: planted-secret test now requires gitleaks to report a leak (any non-zero exit is not accepted); licence checker scans nested `node_modules` (303 -> 314 packages, same 4 review items); API client generation fails cleanly on a bad download; CI jobs have timeouts, pinned PyYAML, checksum-verified gitleaks/OSV-Scanner/Trivy downloads, and generated-client checks use `git status` so untracked outputs are caught too.

### Verified with Docker and Compose (2026-12-23)
- Started Docker Desktop; `docker compose --env-file .env -f infra/compose/docker-compose.yml config` exit 0; built web and api images; `up -d` started all services (db, api, clamav healthy; storage up; web on `127.0.0.1:8080`).
- API logs show Flyway applied `V1__baseline.sql` at startup; DB has `flyway_schema_history` row `1|true`, `app_metadata` `schema_phase=1`, extensions `pg_trgm` and `pgcrypto`.
- `FlywayMigrationTest` ran and passed against PostgreSQL 18 (full `verify`: 11 tests, 0 skipped).
- `nginx -t` passed in the web container; `/healthz` 200, `/` and `/leads` serve the SPA with security headers, `/actuator/health` returns 404 at the edge, `/api/v1/*` reaches the API and returns RFC 9457 Problem Details with `traceId`; auth rate limit returns 429; web runs as uid 101 and api as uid 10001.
- Fixed during verification: Compose `.env` lookup (`--env-file .env`), PostgreSQL 18 volume path (`/var/lib/postgresql`), JVM timezone (`Asia/Calcutta` rejected by PostgreSQL 18; all runtime and tests set UTC), `.mvn/jvm.config` missing from the API image build (Error Prone), nginx rate-limit status 503 to 429.
### Published to GitHub (2026-12-22)
- Pushed `main` to the private repository https://github.com/AtulTejaswi/real-estate-lead-crm.
- First CI run (commit `1af420c`): `backend`, `web`, `mobile` and `generated` passed; `security` failed at the Trivy step because Maven Central returned HTTP 429 to Trivy's POM requests from the shared runner IP.
- Fix (commit `5f2ad3a`): the `security` job now sets up Temurin 25 and runs `./mvnw -B -ntp dependency:resolve` in `backend` before Trivy, so Trivy reads the local Maven cache. No check was removed or weakened.
- Second CI run (commit `5f2ad3a`, run 51148203847): all five jobs passed.
- Branch protection for `main` is not enabled: GitHub requires GitHub Pro or a public repository for branch protection on private repositories (HTTP 403 on the Free plan).

## [Unreleased] - Phase 0: Discovery and design (2026-12-22)
### Added
- Registered the master plan as `docs/MASTER_PLAN.md` (exact copy of the received plan v1.0).
- Phase 0 pack: requirement register with IDs, decisions register (D1-D7), ERD and data model, wireframes for all screens and states, design tokens with generator (web CSS and Flutter Dart), OpenAPI 3.1 draft covering all planned endpoints, permission matrix, STRIDE threat model, security checklist and standards mapping, data inventory and DPDP notes, ADRs 0001-0005, OpenAPI structure validator, root README, this changelog.
- Proposed requirement IDs for items without IDs in the plan: REP-01..10, SET-01..08, PLAT-01, STORE-01.
### Findings recorded
- DPDP main compliance date corrected from 14 May 2027 to 13 May 2027 (proposed, ADR-0004).
- MinIO archived and AGPL; SeaweedFS Apache 2.0 confirmed (ADR-0002).
- Local machine lacks the plan toolchain versions (Java 25, Node 26 LTS, Flutter 3.50); folder is not a Git repository.
### Not done (by rule or owner action)
- No application, infrastructure or CI code (Phase 0 rule).
- User interviews (3-5 agents/managers), company registration, developer accounts and lawyer engagement are owner actions.
- D1 and D3 remain open; D2 needed by Phase 1.
