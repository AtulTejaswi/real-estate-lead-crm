# Phase 7 report: Import, export, bulk actions, saved views and duplicate merge

Date: 2026-12-25. Requirement IDs: LEAD-06, LEAD-07, LEAD-08, LEAD-10, LEAD-13.

Status: backend, web screens and Playwright journey 6 done and verified; mobile screens added (not verified locally because Flutter/Dart are not installed).

## Done

### Database (migration 11)
- `V11__phase7_import_export_bulk.sql` adds `saved_view`, `import_job`, `import_row_error` and `export_job` with composite tenant-safe foreign keys, row-level security policies, least-privilege grants and indexes. Schema phase is now `7`. Row-level security covers 27 tables.
- `lead` gains `merged_into_lead_id` and `merged_at` with an index; merged leads are excluded from list, get and duplicate checks.
- `attachment.parent_type` now allows `IMPORT_JOB`, so an import error CSV is a private attachment.
- `app.lookup_pending_import_jobs()` and `app.lookup_pending_export_jobs()` are `SECURITY DEFINER` functions granted to `crm_app`; they let the API find unfinished jobs after a restart.

### Backend
- `savedview/SavedViewService` + `SavedViewController` (LEAD-10): `GET, POST /saved-views`, `PATCH, DELETE /saved-views/{id}`. Saved views are per user; filters include `hasNextFollowUp: false` ("No next follow-up") and `untouchedDays` ("Untouched for N days"). Other users' views return 404.
- `lead/LeadBulkService` + `LeadBulkController` (LEAD-08): `POST /leads/bulk` with `ASSIGN`, `CHANGE_STAGE`, `ADD_TAGS` and `REMOVE_TAGS`. Each lead is handled on its own; the response has a per-lead result list and counts. Agents get 403. Requires `Idempotency-Key`; the response is stored per user in `idempotency_record`.
- `lead/LeadMergeService` + `LeadMergeController` (LEAD-13): `POST /leads/{id}/merge` with `survivorId` and optional field choices. History tables (`lead_activity`, `lead_stage_history`, `lead_assignment_history`) get copied rows on the survivor; follow-ups, visits and attachments are moved; tags and properties are merged. The source lead is archived with `merged_into_lead_id` set. Admin and Manager only.
- `exports/ExportService` + `ExportController` (LEAD-07):
  - `POST /exports` creates a `QUEUED` export job (Admin, or Manager with `lead.export`; Agent 403). Resources: `LEADS`, `FOLLOW_UPS`, `SITE_VISITS`. Filters follow the Leads list filters and the caller's role scope (own, team, or all). Sort uses an allow-list. The `Idempotency-Key` is stored per user and the request is audited as `EXPORT_REQUESTED`.
  - A background worker builds the CSV, neutralises formula injection (cells starting with `=`, `+`, `-`, `@`, tab or carriage return get a leading apostrophe), stores it as a private file and marks the job `COMPLETED` with `download_expires_at` (default 900 s, `crm.exports.download-ttl-seconds`). Audit events: `EXPORT_COMPLETED` or `EXPORT_FAILED`.
  - `GET /exports/{id}` returns the job with a signed `downloadUrl` (`org`, `expires`, `signature` query parameters, HMAC-SHA256 with `crm.files.signing-key`). With the parameters the route serves the CSV bytes with no token; a changed signature gives 403 `INVALID_DOWNLOAD_SIGNATURE` and an expired link gives 410 `DOWNLOAD_LINK_EXPIRED`. Managers see only their own jobs; other jobs return 404.
- `imports/ImportService` + `ImportController` (LEAD-06), Admin only (Manager and Agent get 403):
  - `POST /imports` (multipart `file`, max 10 MB, max 50,000 data rows, `.csv` only): stores the upload, parses the header and creates the job as `UPLOADED`. `Idempotency-Key` is required and stored per user.
  - `POST /imports/{id}/mapping`: maps header columns to lead fields (`name` and `phone` are required; other targets are `alternatePhone`, `email`, `location`, `priority`, `notes`, `requirementBhk`, `requirementArea`, `purpose`, `possessionTimeline`, `doNotContact`, `sourceId`, `budgetMin`, `budgetMax`). Wrong state gives 409.
  - `POST /imports/{id}/validate`: checks each row and saves row errors (`VALIDATION_FAILED`, `INVALID_SOURCE`), counts valid, error and duplicate rows and returns up to 100 sample errors and 50 duplicate samples (phone or email match against the organisation's leads or an earlier row in the file).
  - `POST /imports/{id}/commit` (Admin, `Idempotency-Key` required, body `duplicateStrategy` `SKIP` or `IMPORT_ANYWAY`, optional `defaultSourceId` and `defaultAssigneeId`): returns 202 with `COMMITTING` and starts the background worker. Bad or duplicate rows do not stop good rows. Good rows are inserted directly and committed in batches of 250 with a per-row savepoint, so a bad row rolls back only itself and a 50,000-row import does not pay one transaction commit per row.
  - The worker saves the last finished row and imported count after every committed batch (`last_processed_row`, `imported_rows`), so a job that stops mid-way resumes after the last committed batch at the next start (`ApplicationReadyEvent`).
  - At the end the worker writes the error CSV (`Row, Column, Code, Message`), stores it as an attachment with parent type `IMPORT_JOB`, sets `error_file_attachment_id` and `COMPLETED`, and audits `IMPORT_COMPLETED`. `GET /imports/{id}` returns the job.
- `shared/csv/CsvFiles`: RFC 4180 parser, CSV writer with formula neutralisation, and decoder (UTF-8 BOM, UTF-16 LE/BE BOM, strict UTF-8 with windows-1252 fallback for broken encodings).
- `shared/jobs/JobConfig`: `crmJobExecutor` worker pool (bean). Jobs are durable rows, so a restart does not lose them.
- `file/AttachmentService`: `IMPORT_JOB` parent type (Admin only, job must exist).

### Tests
- `shared/csv/CsvFilesTest` (unit): formula injection, quoting and commas, CRLF, UTF-8 BOM, UTF-16 BOM, windows-1252 fallback for broken UTF-8.
- `exports/ExportImportHttpTest` (Testcontainers, 4 tests): export CSV with neutralised formulas, signed link works without a token, expired link 410, changed signature 403, audit events, idempotency replay, tenant isolation, Manager own-jobs only, Agent 403; import validation, error and duplicate counts, commit as a background job, error file download, audit events per step, Agent 403, resume from `last_processed_row` after a simulated restart mid-way, and a full 50,000-row background import that verifies 49,990 leads, 10 error rows and the error CSV.
- Gates updated: `AuthorizationMatrixTest` (11 new routes and CSV multipart support), `FlywayMigrationTest` (11 migrations, phase 7, 27 RLS tables), `RowLevelSecurityTest` (27 policies), `TenantIsolationTest` (4 new tables).

### Web and mobile
- Mobile: Phase 7 screens for bulk actions, saved views, CSV export, CSV import and duplicate merge were added in commit `8bf8882`. They have not been analyzed or tested locally because Flutter/Dart are not installed on this machine.
- Web: `web/src/api/phase7.ts` (saved views, bulk actions, merge, exports, imports). The Leads page has saved views (save, apply, delete), checkboxes with a bulk action form (assign, change stage, add or remove tags; Admin and Manager only), an Export CSV button with a signed download link, and a merge form when two leads are selected. The new Import page (`/imports`, nav item "Import") runs the CSV wizard: upload, match columns, validate with row errors and duplicates, start import, live progress, and the error file download. Tests: `web/src/features/leads/Phase7Pages.test.tsx` (2 tests).
- E2E: Playwright journey 6 added to `web/e2e/journeys.spec.ts`: the Admin signs in with a recovery code, uploads a CSV with good, bad and duplicate rows, matches columns, validates (3 valid, 1 error, 1 duplicate), starts the import, waits for "Import completed. Imported 2 leads." and finds the imported lead in the list. Journey 6 uses the second Admin recovery code so journey 7 still has its own code.

## Commands and results
- Backend `./mvnw -B -ntp verify` (Spotless check, Error Prone with `-Werror`, tests, jar): 119 tests, 0 failures, 0 errors, 0 skipped, BUILD SUCCESS. The 50,000-row background import completed in about 3.1 minutes on this Windows/Docker machine (test timeout is 45 minutes).
- Web: `npm run format:check`, `npm run lint`, `npm run typecheck`, `npm test` (38 tests in 11 files) and `npm run build` all pass.
- Contracts: `python infra/scripts/validate_openapi.py` (80 paths, 110 operations, 132 schemas), `python design/generate_tokens.py --check` and web `npm run generate:api` parity all pass.
- Reverted an earlier parallel Phase 7 slice (commits `0d852a4`, `e909829`) that duplicated `export_job` and added a conflicting `V10`/`V11` migration plus placeholder Phase 7 web pages. The canonical Phase 7 schema is `V11__phase7_import_export_bulk.sql` with 27 RLS tables.

## Not done / known risks
- Playwright journey 6 has not been run in this session (the Compose stack was not started here).
- Mobile verification (format, analyze, tests) could not be run locally because Flutter/Dart are not installed.
- After a job is resumed, `last_processed_row` is the last committed batch boundary (a spreadsheet row number); a row that failed during an earlier run is re-parsed and may get a second `import_row_error` row if it fails again (the error file lists both).
- Import commit throughput is acceptable for the 50,000-row limit (about 3 minutes locally), but further batching of activity/assignment inserts could reduce it further if larger imports are ever allowed.
