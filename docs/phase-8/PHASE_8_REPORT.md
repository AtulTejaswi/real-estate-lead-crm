# Phase 8 report: Dashboard and reports

Date: 2026-12-26. Requirement IDs: REP-01 to REP-10.

Status: backend and web done and verified locally. Charts are shown as tables only (no chart library). Playwright journey for reports is not added. Mobile has no report screens.

## Done

### Database (migration 12)
- `V12__reports.sql` adds `lead.imported_at timestamptz NULL` and the partial index `lead_organization_imported_idx (organization_id, imported_at) WHERE imported_at IS NOT NULL`, so REP-02 can show imported leads separately. Schema phase is now `8`. No new tables were added; row-level security still covers 27 tables.
- `ImportService` sets `imported_at = now()` when it inserts an imported lead.

### Backend
- `report/ReportController` + `report/ReportService`: six JWT-protected read routes under `/api/v1/reports` (`SecurityConfig` requires authentication). All figures use the viewer's scope, the organisation timezone (fallback UTC) and exclude archived and merged leads.
- Scope rules: Admin sees all; Manager sees team leads plus unassigned leads, and tasks and visits also by assignee or agent id in the team (same rule as `FollowUpService`/`VisitService`); Agent sees own leads, tasks (assignee or lead owner) and visits (agent or lead owner).
- Period: `from` defaults to the first day of the current month, `to` defaults to today, both local dates in the organisation timezone. `from` after `to` or an unreadable date gives 400 `VALIDATION_FAILED`.
- Routes and definitions:
  - `GET /reports/dashboard` (REP-01..REP-09): active leads (OPEN stages now); new leads created in period with imported count; due today (OPEN tasks due within today in the organisation timezone); overdue (OPEN tasks with `due_at` before now); site visits scheduled in the period split into `completed`, `noShow`, `cancelled`, `rescheduled`, `scheduled`; conversions (WON with `converted_at` in period) and lost (LOST with `lost_at` in period); conversion rate (leads created in period that are now WON / new leads, null when there are no new leads); first response time (median minutes from creation to first `CONTACT_LOGGED` activity for leads created in period, null when none); follow-up discipline (on-time / due for tasks due in period with status COMPLETED or OPEN, on-time means COMPLETED with `completed_at <= due_at`, null when no tasks).
  - `GET /reports/by-source` (REP-10): per source new leads, conversions, lost and conversion rate (conversions / new leads, capped at 1.0, null when no new leads); sources with no activity in the period are hidden.
  - `GET /reports/by-stage` (REP-10): active stages in position order with current lead count.
  - `GET /reports/trend` (REP-10): one point per month in the period with new leads, conversions, lost and conversion rate (capped at 1.0).
  - `GET /reports/conversion` (REP-10): one cohort per month in the period: leads created in that month and how many are now WON.
  - `GET /reports/agents` (REP-10): per user active leads, new leads, follow-ups completed in period, follow-up discipline, visits completed in period, conversions and first response median. Admin sees all users, Manager sees team members and self (or self only when no team); Agent gets 403.

### Tests
- `report/ReportHttpTest` (Testcontainers, 4 tests) with hand-calculated fixtures (period 2026-12-01 to 2026-12-25, `Asia/Kolkata`): Admin dashboard figures; Manager and Agent scope; stage, source, trend and conversion reports; per-user agent report within scope.
- Gates updated: `AuthorizationMatrixTest` (6 report routes), `ContractTest` (6 report responses incl. Agent 403 on `/reports/agents`), `FlywayMigrationTest` (12 migrations, version 12, schema phase 8).

### Web
- `web/src/api/reports.ts`: typed client for the six report routes with optional `from`/`to`.
- `web/src/features/reports/ReportsPage.tsx` replaces the dummy placeholder in `ShellPages.tsx`: period filter, dashboard figures with drill-down links to `/leads`, `/follow-ups` and `/visits`, and tables for leads by stage, leads by source, monthly trend, conversion cohorts and agent performance (table alternative instead of charts). Agent users see "Agent performance is available to Admins and Managers."
- Tests: `web/src/features/reports/ReportsPage.test.tsx` (2 tests: figures, tables and applied period; Agent restricted message).

## Commands and results
- Backend `./mvnw -B -ntp verify` (Spotless check, Error Prone with `-Werror`, tests, jar): 123 tests, 0 failures, 0 errors, 0 skipped, BUILD SUCCESS.
- Web: `npm run format:check`, `npm run lint`, `npm run typecheck`, `npm test` (40 tests in 12 files) and `npm run build` all pass.

## Not done / known risks
- No graphical charts: each report is a table (the table alternative that REP-10 requires); a chart library was not added.
- Drill-down links open the Leads, Follow-ups and Visits pages, but the pages do not consume report filters from the URL (for example period dates), so the user must apply matching filters in the list to see the same count. Stage, source, trend, conversion and agent rows are their own lists and match the API figures.
- Query plans for the report queries were not measured; the queries rely on existing tenant and date indexes plus the new `lead_organization_imported_idx`.
- Playwright journey for reports is not added or run. Mobile has no report screens.
- Reopened leads: conversions and lost count leads by `converted_at` / `lost_at` in the period that are currently WON / LOST, which matches REP-06 wording for the usual flow; a lead moved out and back again is counted by its latest move timestamp.
