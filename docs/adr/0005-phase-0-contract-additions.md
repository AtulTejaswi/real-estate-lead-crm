# 0005 Phase 0 additions to API, data model and login scope

Status: Accepted (owner approved 22 Dec 2026)
Date: 2026-12-22

## Context
While drafting the API contract, ERD and permission matrix in Phase 0, some plan requirements needed a concrete choice where the plan was silent or where the listed endpoints did not cover the requirement.

## Decisions
1. **Login scope (P0-A1)**: sign-in uses `organisationSlug + email + password`; email is unique per organisation (`UNIQUE(organization_id, lower(email))`), not globally. Fits both SaaS and installed deployments; one person can hold accounts in two businesses. Generic error for any failure.
2. **Saved views (X4)**: add `POST /saved-views`, `PATCH /saved-views/{id}`, `DELETE /saved-views/{id}` because LEAD-10 requires users to persist views; plan section 6 lists only `GET /saved-views`.
3. **Property types API (SET-03)**: add CRUD `/property-types` (plan 4.8 lists property types as configuration; section 6 lists only stages, sources, lost reasons, tags).
4. **Extra tables (X6)**: `mfa_recovery_code`, `background_job`, `support_access_grant`, `app_version_policy`, `round_robin_state`, `platform_operator`. The plan names these needs but not the tables.
5. **Platform operator separation (P0-A6)**: separate tables and API surface `/platform/v1`; no lead endpoints for operators; support access requires a recorded consent grant with expiry and audit.
6. **App-store account deletion (STORE-01)**: `POST /me/deletion-request` creates an ERASURE privacy request for the caller's own account, plus a public web link (Phase 9) as stores require.
7. **Notification mark-read**: add `POST /notifications/{id}/read`.
8. **Requirement IDs**: add REP-01..10, SET-01..08, PLAT-01, STORE-01 for plan sections 4.7, 4.8, 3 and 13.3 (no IDs exist in the plan).
9. **Defaults recorded** for D5, D6 and D7 as recommended by the plan (Manager sees unassigned; agents create leads, auto-assigned to self, no export; 36-month retention configurable). These are not changes to the plan.

## Consequences
- Positive: every plan requirement has a contract, table and permission entry; authorisation matrix can be generated in Phase 2.
- Negative: small scope growth in Phase 2 (platform operator surface) and Phase 9 (account deletion request).
- Approved 22 December 2026: this ADR is Accepted and the additions are recorded in the revision note at the top of `docs/MASTER_PLAN.md` and in `CHANGELOG.md`.
