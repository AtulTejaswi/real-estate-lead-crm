# Phase 5 report: Follow-ups and site visits

Date: 2026-12-25. Requirement IDs: TASK-01 to TASK-05, VISIT-01 to VISIT-02, timeline entries in ACT-01, Home screen (plan 7.3).

## Done

### Database (migration 9)
- `V9__follow_ups_and_visits.sql` adds `follow_up_task`, `site_visit` and `notification` with composite tenant-safe foreign keys, row-level security policies, least-privilege grants and indexes (`follow_up_task(organization_id, assignee_id, due_at) WHERE status = 'OPEN'`, visit agent/time and notification user/dedupe keys). Schema phase is now `5`. Row-level security now covers 21 tables.

### Backend
- `task/FollowUpService` + `FollowUpController`: `GET, POST /follow-ups`, `GET, PATCH /follow-ups/{id}`, `POST /follow-ups/{id}/reschedule`, `/complete`, `/cancel`.
  - TASK-01: create with due time, assignee, type and notes. A past due time returns 422 `PAST_DUE_CONFIRMATION_REQUIRED` unless `confirmPastDue=true`. Create accepts an `Idempotency-Key` and stores the id in `idempotency_record`.
  - TASK-02: `view=overdue|today|upcoming|all` uses midnight boundaries in the organisation timezone (from `organization.timezone`, default `Asia/Kolkata`). Overdue is due before local midnight today; today is from local midnight to the next local midnight; upcoming is from the next local midnight. Views default to open tasks.
  - TASK-03: reschedule (open tasks only), complete with outcome and optional note, cancel with a required reason. Completed and cancelled rows stay as history; timeline entries `FOLLOW_UP_CREATED`, `FOLLOW_UP_RESCHEDULED`, `FOLLOW_UP_COMPLETED` and `FOLLOW_UP_CANCELLED` are written to `lead_activity`.
  - TASK-04: complete accepts `scheduleNext` and returns `{task, nextTask}`. The lead's `next_follow_up_at` is kept equal to the earliest open task due time, and is cleared when no open task remains (the Leads API `hasNextFollowUp=false` and Home screen surface leads without a next action).
  - Scope: Admin all; Manager own team (and own tasks); Agent tasks assigned to them or on leads assigned to them. Other records return 404. All edits use `If-Match`; stale versions return 412 `RECORD_CHANGED`.
- `visit/VisitService` + `VisitController`: `GET, POST /site-visits`, `GET, PATCH /site-visits/{id}`, `POST /site-visits/{id}/outcome`.
  - VISIT-01: schedule with lead, optional property, time, location, notes and agent. Another visit for the same agent within a one-hour slot returns 422 `AGENT_TIME_OVERLAP` unless `confirmOverlap=true`. Create is idempotent and writes `VISIT_SCHEDULED` to the timeline.
  - VISIT-02: outcomes `COMPLETED`, `NO_SHOW`, `CANCELLED`, `RESCHEDULED` with feedback. `RESCHEDULED` needs `rescheduledAt` and moves the visit time; later final outcomes are still allowed. Final outcomes return 409 `VISIT_FINALISED` when recorded again. Every outcome writes `VISIT_OUTCOME` with the outcome, feedback and reschedule time, and the status is stored for reports (Phase 8). Property linking stores the optional property id; the properties table and its foreign key arrive in Phase 6.
  - Scope follows lead/agent rules; edits use `If-Match`.
- `notification/NotificationService` + `NotificationController`: `GET /notifications` (own notifications, `unreadOnly`, paging) and `POST /notifications/{id}/read`. TASK-05: in-app reminders are generated when a user reads notifications: `FOLLOW_UP_DUE` for tasks due today, `FOLLOW_UP_OVERDUE` for tasks due before local midnight, and `VISIT_REMINDER` for visits in the next 24 hours. Each reminder is deduplicated per user, entity, type and organisation-local day, so re-reads and restarts do not duplicate rows. Text uses only the lead name and task type and phone-like sequences are masked with `[number hidden]`.

### Web
- `web/src/api/scheduling.ts`: typed API client for follow-ups, site visits and notifications with stable error codes.
- `HomePage` (`/home`): overdue, due today, upcoming visits and leads without a next action, plus unread notifications with "Mark read".
- `FollowUpsPage` (`/follow-ups`): Overdue/Today/Upcoming/All views, schedule form with confirm-past-due, and complete (with "Schedule the next follow-up"), reschedule and cancel actions.
- `VisitsPage` (`/visits`): schedule form with an overlap warning and "Schedule anyway", visit list and outcome form (including reschedule time). Agents cannot call `GET /users`, so the page loads the signed-in user from `/me` and preselects that agent; Admin and Manager keep the user list.
- Tests: `web/src/features/followups/FollowUpsPages.test.tsx` covers Home reminders and mark-read, follow-up view switching and completion with a next follow-up, and visit overlap confirmation with outcome recording.

### E2E journeys (Playwright)
- `web/e2e/journeys.spec.ts` now runs journeys 1, 2, 3, 4 and 7 in serial order. Journey 1 also invites a Manager.
- Journey 2: the agent adds a lead, sees the duplicate warning for the same phone, saves anyway, and schedules a follow-up that appears in the Upcoming view.
- Journey 3: the agent completes the follow-up with a next follow-up, schedules a site visit (agent preselected), records the COMPLETED outcome with feedback, moves the lead to Converted, and checks FOLLOW_UP_CREATED, FOLLOW_UP_COMPLETED, VISIT_SCHEDULED, VISIT_OUTCOME and STAGE_CHANGED in the timeline.
- Journey 4: the agent marks a lead Lost with the required lost reason; a Manager signs in, reopens it to Interested with a reason, and REOPENED appears in the timeline.
- Runner: `bash infra/scripts/run-e2e.sh` on a fresh `crm-e2e` Compose stack: 5 passed (16.0 s), exit 0.

### Mobile (written, not run locally because Flutter is not installed)
- `mobile/lib/features/home/home_screen.dart`: Home counts (overdue, today, visits, leads without a next action), lists, unread notifications with mark-read, and a link to site visits.
- `mobile/lib/features/followups/followups_screen.dart`: Overdue/Today/Upcoming tabs, schedule, complete (with optional next follow-up), reschedule and cancel.
- `mobile/lib/features/visits/visits_screen.dart` and route `/visits`: schedule a visit and record outcomes with feedback/reschedule time.
- `mobile/lib/features/followups/reminder_text.dart` and `local_reminder_scheduler.dart`: phone masking, permission-denied handling (no throw, no schedule), and rescheduling stored reminders after a reboot (past reminders skipped). A production local-notification plugin adapter still needs to be added behind `LocalNotificationGateway`.
- Tests: `mobile/test/followups/reminders_test.dart` and `followups_screens_test.dart`; `app_shell_test.dart` updated for the new Home and Follow-ups screens.

### Gates updated
- `AuthorizationMatrixTest`: 14 new routes added with Admin/Manager/Agent expectations.
- `ContractTest`: follow-up, visit and notification responses validated against `contracts/openapi.yaml`.
- `RowLevelSecurityTest`, `TenantIsolationTest` and `FlywayMigrationTest`: new tables, policy count 21, migration count 9 and schema phase 5.
- New `FollowUpHttpTest`, `VisitHttpTest` and `NotificationReminderTest`.

## Commands and results
- Backend `./mvnw verify` (Spotless, Error Prone with `-Werror`, 103 tests): 103 tests, 0 failures, 0 errors, 0 skipped, build success. This includes `FollowUpHttpTest` (3), `VisitHttpTest` (2), `NotificationReminderTest` (2), `AuthorizationMatrixTest` (5), `ContractTest` (1), `RowLevelSecurityTest` (9), `TenantIsolationTest` (5) and `FlywayMigrationTest` (1).
- Web: `npm run lint`, `npm run typecheck`, `npm test` (10 files, 36 tests), `npm run build` and `npm run format:check` all pass.
- E2E: `bash infra/scripts/run-e2e.sh` on a fresh `crm-e2e` Compose stack: 5 passed (16.0 s), exit 0 (journeys 1, 2, 3, 4 and 7).
- Mobile: not run (`flutter` is not installed).

## Not done / known risks
- Mobile `flutter analyze`, `flutter test` and `dart format` were not run: Flutter is not installed on this machine. The widget and unit tests are written but unverified.
- On-device local notifications (plugin wiring, device reboot, OS permission dialog) were not tested on a device. The scheduler logic and its reboot/permission-denied behaviour are covered by pure Dart tests only.
- E2E journeys 5, 6 and 8 belong to later phases and are not in this pass.
- Site visit property linking is stored as an id only; the `properties` table and foreign key come in Phase 6.
- Visit overlap uses a fixed one-hour slot per visit; configurable visit duration is not in the contract.
