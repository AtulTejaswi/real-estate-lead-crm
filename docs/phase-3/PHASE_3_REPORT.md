# Phase 3 report: Leads

Date: 2026-12-25. Requirement IDs: LEAD-01 to LEAD-05, LEAD-09, LEAD-11, LEAD-12; sources and configuration lists; web and mobile lead screens.

## Done

### Backend
- `V8__lead_phase3_completion.sql`: configuration list tables (`lost_reason`, `tag`, `property_type`), `requires_lost_reason` on stages, append-only `lead_activity`, `lead_stage_history`, `lead_assignment_history`, durable `idempotency_record`, search indexes, `lead_number_seq`, row-level security and least-privilege grants. Drops the unique email index so duplicate phone or email is a warning (LEAD-05).
- `pipeline/ConfigService` and `pipeline/ConfigController`: stages (list, create, update, disable with moved leads, delete empty stage, reorder) and CRUD for sources, lost reasons, tags and property types. Reads for all roles; writes for Admin only.
- Lead actions: assign/unassign with scope checks (LEAD-09), stage change with lost reason and reopen rules, notes (append-only), contact logging (LEAD-11) and cursor-paged timeline.
- Lead lifecycle: archive/restore (Admin or Manager in scope), permanent delete (Admin only, audited, personal data erased), optimistic concurrency (`If-Match`) on every mutation, durable idempotency on create, duplicate warning with out-of-scope hiding, untouched-days filter, tag names in responses.
- AUTH-09: deactivating a user now reassigns open leads through `JdbcWorkReassignmentPort` and records history and timeline.
- Bootstrap seeds default stages (PIPE-01) and standard sources, lost reasons and property types.
- Tests: `LeadHttpTest` (validation, phone normalisation, idempotency, duplicate scope, scope, concurrency, lifecycle, timeline, delete audit). `AuthorizationMatrixTest` covers all new routes; `ContractTest` validates new responses against OpenAPI; `TenantIsolationTest` covers the new RLS tables; `FlywayMigrationTest` covers all 8 migrations.

### Web
- `web/src/api/leads.ts`: typed client for leads, duplicate check, stages, sources, lost reasons, tags and contacts.
- `LeadsPage`: search, stage/priority/archived filters, pagination, add-lead form with inline duplicate warning and "Save anyway".
- `LeadDetailPage`: edit form, stage change, assignment, archive/restore, delete, call/WhatsApp links with do-not-contact guard, contact log, notes and timeline.
- Tests in `LeadsPages.test.tsx`.

### Mobile
- Leads list screen (`/leads`), add/edit form (`/leads/new`, `/leads/:id/edit`) and detail screen (`/leads/:id`) with timeline, call/WhatsApp prompts that log an outcome only after confirmation, and do-not-contact guard.
- Dio provider adds the stored access token to requests.
- Widget tests in `mobile/test/leads/leads_screens_test.dart`.

## Not done / known risks
- Search performance with 200,000 rows was not measured (no k6 load test in this pass).
- Mobile code could not be analysed or tested locally: Flutter is not installed on this machine. Run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze` and `flutter test`.
- Configuration list screens on web and mobile (settings UI) are not built; the API is ready.
- LEAD-06 to LEAD-08, LEAD-10, LEAD-13 (import, export, bulk, saved views, merge) are Phase 7, not Phase 3.
