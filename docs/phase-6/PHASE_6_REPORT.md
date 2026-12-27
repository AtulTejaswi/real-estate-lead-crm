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
- `PropertyDetailPage`: property fields and linked leads.
- `LeadDetailPage`: interested-property links, attachment upload, signed download link and
  delete.

### Mobile

- The generated API client (`mobile/packages/crm_api`) includes the properties API.
- The Properties tab is still a Phase 1 shell placeholder. No mobile property or file
  screens were built for Phase 6.

## Verification

- Backend: the Phase 6 tests run in `./mvnw -B -ntp verify` (Testcontainers with
  PostgreSQL 18). The full local suite passed on 26 Dec 2026 (130 tests at that time) and
  the Phase 6 gates were re-run on 27 Dec 2026 after the V15 round-robin migration.
- No Playwright journey covers properties or file upload yet.
- No mobile property/file screen test exists.

## Not done / known risks

- Mobile properties and attachments screens are not built.
- No browser E2E journey for property CRUD or file upload/download/delete.
- A real ClamAV service was exercised by the Compose stack and E2E environment; local
  unit tests use the scanning adapter and stub behaviour.
- Files survive a container restart because storage is a named volume. The restore drill in
  Phase 10 checks the attachment volume and row counts; it has not been run on a real host.
