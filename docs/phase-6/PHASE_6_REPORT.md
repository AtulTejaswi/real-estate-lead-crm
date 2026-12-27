# Phase 6 report: Properties and files

Date: written 2026-12-27 for the Phase 6 slice. Requirement IDs: PROP-01, PROP-02, FILE-01, FILE-02.

The Phase 6 code and tests were built before this report. This report records what exists,
what was verified, and what is still open.

## Done

### Backend

- `V10__properties_and_files.sql`: `property` and `attachment` tables with tenant-safe
  composite foreign keys, row-level security, least-privilege grants and schema phase 6.
  `site_visit.property_id` now references a real property; placeholder ids are cleared
  before the foreign key is added (PROP-02).
- `property/PropertyService` and `PropertyServiceController` (PROP-01, PROP-02):
  - `GET /api/v1/properties` with paging, name search, property type, status and
    include-archived filters.
  - `POST /api/v1/properties`, `GET /api/v1/properties/{id}`, `PATCH /api/v1/properties/{id}`
    and `DELETE /api/v1/properties/{id}` (archive).
  - Validation for name, prices and range, currency, status, RERA registration number and
    notes. Optimistic concurrency with `If-Match`. Admin and Manager can write; every role
    can read their organisation's properties. Audit events: `PROPERTY_CREATED`,
    `PROPERTY_UPDATED`, `PROPERTY_ARCHIVED`.
  - Property detail returns linked leads (PROP-02). Leads can link interested properties
    through `PUT /api/v1/leads/{id}/properties`; site visits can reference a property.
- `file/AttachmentService` and `AttachmentController` (FILE-01, FILE-02):
  - `POST /api/v1/attachments` (multipart, max 20 MB by default) with parent scope checks
    for `LEAD`, `PROPERTY`, `ORGANIZATION_LOGO` and `IMPORT_JOB`.
  - File type is checked by content signature, not just extension (JPEG, PNG, GIF, WebP,
    PDF and approved office/text types). Image metadata is stripped (JPEG, PNG, WebP).
  - Malware scan through ClamAV `zINSTREAM` (`ClamAvScanner`); an unreachable scanner fails
    closed as `FAILED`. The upload returns `scanStatus`; only `CLEAN` files can be downloaded.
  - Private storage (`FileSystemObjectStorage`, storage key under the organisation prefix),
    SHA-256 recorded, idempotency key support, audit events `ATTACHMENT_UPLOADED` and
    `ATTACHMENT_DELETED`, and a timeline entry on lead uploads.
  - `GET /api/v1/attachments/{id}/download-url` returns a signed link valid for 15 minutes
    by default; `GET /api/v1/attachments/{id}/download-url?org=...&expires=...&signature=...`
    serves the bytes without a bearer token. Expired, tampered and cross-tenant links fail.
  - `DELETE /api/v1/attachments/{id}` soft-deletes an attachment.
- Tests:
  - `PropertyHttpTest` (2 tests): CRUD validation, ETag concurrency, archive, role scope,
    lead-property links, linked-lead visibility and site visit property link.
  - `AttachmentHttpTest` (3 tests): clean upload with EXIF/metadata strip, scan status,
    signed link, expiry and tamper checks, cross-tenant protection, wrong types, infected
    file, oversize file, idempotency, organisation-logo permission and soft delete.
  - `ClamAvScannerTest`: `zINSTREAM` framing and response mapping.
  - Gates updated with the Phase 6 tables: `AuthorizationMatrixTest`, `ContractTest`,
    `FlywayMigrationTest`, `RowLevelSecurityTest`, `TenantIsolationTest`.

### Web

- `web/src/api/properties.ts`: typed client for properties and attachments.
- `PropertiesPage` (in `web/src/features/shell/ShellPages.tsx`): list, add form and
  archive action.
- `PropertyDetailPage`: property fields, linked leads and an edit form (name, location,
  status, price range, currency, notes) that sends `PATCH /properties/{id}` with `If-Match`
  and shows `Property updated.`.
- `LeadDetailPage`: interested-property links, attachment upload and delete. The Download
  button opens the signed link in the same tab, so the browser downloads the bytes and the
  page stays.

### Mobile

- `mobile/lib/features/properties/properties_screen.dart`: the Properties tab now lists
  properties from `GET /properties?size=50&includeArchived=true`. Each row shows status,
  location, price range, linked-lead count and an archived marker. It has Refresh and
  Add property actions and an empty state.
- `property_form_screen.dart`: add and edit forms for name, location, status, price range,
  currency and notes. Create sends `POST /properties`; edit sends `PATCH /properties/{id}`
  with `If-Match` and the loaded version.
- `property_detail_screen.dart`: shows property fields and linked leads. Edit opens the
  form; Archive sends `DELETE /properties/{id}` with `If-Match` and returns to the list.
- Property attachments section: uses `file_picker` 13.6.3 to pick a file, uploads it as a
  `PROPERTY` attachment with an idempotency key, and lists files uploaded in the session
  with content type, size and scan status. Download fetches the signed URL and opens it
  with `url_launcher` 6.3.3. Delete sends `DELETE /attachments/{id}` and removes the row.
- `attachment_actions.dart` defines the picker and URL-opener interfaces and providers so
  widget tests can inject fakes.
- Tests: `mobile/test/properties/properties_screens_test.dart` has 4 tests: list, create
  form POST, edit PATCH with `If-Match`, and upload/download/delete with a multipart form
  check. `app_shell_test.dart` now expects the real Properties tab instead of the
  placeholder. Android manifest adds an HTTPS VIEW query for the browser.

## Verification

- Backend: no backend code changed in this follow-up. The Phase 6 tests are part of
  `./mvnw -B -ntp verify` (Testcontainers with PostgreSQL 18); the last full local pass
  was 27 Dec 2026 (131 tests, 0 failures, 0 skipped).
- Web: `npm run lint`, `npm run typecheck`, `npm test` (44 tests in 13 files) and
  `npm run build` passed. Prettier passed on the changed TypeScript files.
- Mobile: `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`
  (no issues) and `flutter test` passed (26 tests, including the 4 new property tests).
- E2E: `CLAMAV_NO_FRESHCLAMD=true bash infra/scripts/run-e2e.sh` passed all 10 journeys
  on a fresh Compose stack (`10 passed (1.8m)`); journey 5 ran in 12.4 s. Journey 5 covers
  property create, read, update and archive plus a real ClamAV-scanned PDF upload, signed
  download with byte comparison, and delete. The stack was removed after the run.
- Nginx: `nginx -t` passed for `local-web.conf`, `staging-web.conf` and `e2e-web.conf`.
- CI: the `e2e` job name and `infra/scripts/run-e2e.sh` now refer to the 10-journey suite.
  The GitHub run for this push is the remaining check.

## Not done / known risks

- The API has no list-attachments endpoint. The mobile property screen and the web lead
  screen show only attachments uploaded in the current session. Existing files remain in
  storage and are not lost; they are just not listed.
- Mobile file picking and external browser opening are covered by widget tests with fake
  picker and opener providers. They have not run on a real Android or iOS device; device
  checks remain open in Phase 10.
- Signed download links use the public base URL from forwarded headers. Any proxy in front
  of the API must forward `Host` and `X-Forwarded-Host` with the client port; the local,
  staging and E2E nginx configs now do this. Without it, a non-default port is lost and
  links point to port 80.
- A real ClamAV service is exercised by the Compose stack and E2E environment (journey 5
  uploads a clean PDF and expects `CLEAN`). Local unit tests use the scanning adapter and
  stub behaviour for infected and failed files.
- Files survive a container restart because storage is a named volume. The restore drill in
  Phase 10 checks the attachment volume and row counts; it has not been run on a real host.
