# Phase 4 report: Pipeline and timeline

Date: 2026-12-25. Requirement IDs: PIPE-01 to PIPE-07, ACT-01 to ACT-03, notes and contact logs.

## Done

### Pipeline (PIPE)
- PIPE-01 to PIPE-06 were built in Phase 3: seeded default stages, stage create/rename/reorder/disable (with lead move and target check) and delete of empty stages, fixed categories (OPEN, WON, LOST), append-only stage history (`lead_stage_history`), configurable lost reason enforced by the API, and reopen of WON/LOST limited to Manager or Admin with a reason.
- PIPE-06 audit: a reopen now writes an audit event `LEAD_REOPENED` with the from stage, the to stage and the reason.
- PIPE-07: web Kanban board in `web/src/features/leads/LeadBoard.tsx`, opened from the Leads page by the `View: Board | List` toggle. Active stages are shown as columns with lead counts and cards (name, agent). Each card has a native "Move to" select menu, so moves work with the keyboard and do not need drag and drop. Moving to a Lost stage that requires a reason asks for the lost reason and note. Reopening a closed lead asks for a reason. A concurrent edit shows a "changed since you loaded it" notice on the card with a reload button.

### Timeline (ACT)
- ACT-01: the lead timeline records creation, assignment, contact logs (call, WhatsApp, meeting, email), notes, note corrections, stage changes, reopen, archive and restore, with actor, time, summary and details. Follow-up and visit entries arrive with Phase 5.
- ACT-02: timeline entries are append-only. "Correct note" on the web lead detail calls `POST /leads/{id}/notes` with `correctsActivityId`; the API adds a `NOTE_CORRECTED` entry and keeps the earlier note. Mobile shows the timeline read-only.
- ACT-03: the audit log now also records `LEAD_ASSIGNED` (with from and to user ids), `LEAD_REOPENED`, stage changes (`STAGE_CREATED`, `STAGE_UPDATED`, `STAGE_DELETED`, `STAGES_REORDERED`) and configuration list changes (`SOURCES_*`, `LOST_REASONS_*`, `TAGS_*`, `PROPERTY_TYPES_*` with `_CREATED`, `_UPDATED`, `_DELETED`). Audit details contain ids and names only, not contact data.

## Tests
- Backend `./mvnw verify` (Spotless, Error-Prone, `-Werror`, all tests): 96 tests, 0 failures. `LeadHttpTest` checks `LEAD_ASSIGNED` and `LEAD_REOPENED` audit rows and the existing immutability, lost reason and stage disable checks cover PIPE tests.
- Web: `lint`, `typecheck`, `test` (9 files, 33 tests, including board move, lost reason prompt and 412 card notice) and `build` pass.

## Not done / known risks
- E2E journey 3 (timeline) was not run or added in this pass; it needs the full stack running (Phase 5 exit criterion).
- Mobile analysis and tests were not run: Flutter is not installed on this machine.
- Timeline entries for follow-ups and visits depend on Phase 5.
