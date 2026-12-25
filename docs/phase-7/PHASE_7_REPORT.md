# Phase 7 report: Import, export, bulk actions, saved views and duplicate merge

Date: 2026-12-25. Requirement IDs: LEAD-06, LEAD-07, LEAD-08, LEAD-10, LEAD-13.

Status: backend done and verified. Web and mobile screens for Phase 7, and Playwright journeys, are not done yet.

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
  - `POST /imports/{id}/commit` (Admin, `Idempotency-Key` required, body `duplicateStrategy` `SKIP` or `IMPORT_ANYWAY`, optional `defaultSourceId` and `defaultAssigneeId`): returns 202 with `COMMITTING` and starts the background worker. Bad or duplicate rows do not stop good rows; each row is saved on its own.
  - The worker saves the last finished row after every row (`last_processed_row`, `imported_rows`), so a job that stops mid-way resumes after the last finished row at the next start (`ApplicationReadyEvent`).
  - At the end the worker writes the error CSV (`Row, Column, Code, Message`), stores it as an attachment with parent type `IMPORT_JOB`, sets `error_file_attachment_id` and `COMPLETED`, and audits `IMPORT_COMPLETED`. `GET /imports/{id}` returns the job.
- `shared/csv/CsvFiles`: RFC 4180 parser, CSV writer with formula neutralisation, and decoder (UTF-8 BOM, UTF-16 LE/BE BOM, strict UTF-8 with windows-1252 fallback for broken encodings).
- `shared/jobs/JobConfig`: `crmJobExecutor` worker pool (bean). Jobs are durable rows, so a restart does not lose them.
- `file/AttachmentService`: `IMPORT_JOB` parent type (Admin only, job must exist).

### Tests
- `shared/csv/CsvFilesTest` (unit): formula injection, quoting and commas, CRLF, UTF-8 BOM, UTF-16 BOM, windows-1252 fallback for broken UTF-8.
- `exports/ExportImportHttpTest` (Testcontainers, 3 tests): export CSV with neutralised formulas, signed link works without a token, expired link 410, changed signature 403, audit events, idempotency replay, tenant isolation, Manager own-jobs only, Agent 403; import validation, error and duplicate counts, commit as a background job, error file download, audit events per step, Agent 403, and resume from `last_processed_row` after a simulated restart mid-way.
- Gates updated: `AuthorizationMatrixTest` (11 new routes and CSV multipart support), `FlywayMigrationTest` (11 migrations, phase 7, 27 RLS tables), `RowLevelSecurityTest` (27 policies), `TenantIsolationTest` (4 new tables).

## Commands and results
- Backend `./mvnw -B -ntp verify` (Spotless check, Error Prone with `-Werror`, 118 tests): 118 tests, 0 failures, 0 errors, 0 skipped, BUILD SUCCESS.

## Not done / known risks
- Web UI for Phase 7 (bulk actions, saved views, export button, import wizard, merge) is not done.
- Mobile screens for Phase 7 are not done.
- Playwright journeys for Phase 7 are not done.
- The 50,000-row import test is not in this pass; the largest import in tests has 5 rows. The limit itself is enforced at upload (50,000 rows, 10 MB).
- After a job is resumed, `last_processed_row` is a spreadsheet row number; a row that failed during an earlier run is validated again and gets a second `import_row_error` row if it fails again (the error file lists both).
