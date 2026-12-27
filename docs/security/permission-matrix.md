# Permission matrix

Status: Phase 0 draft for approval. Source: `docs/MASTER_PLAN.md` section 3 and section 6. This file is the seed of the authorisation matrix test (plan 6: CI fails if a new route has no entry).

## 1. Roles and scope rules

| Role | Scope of leads, tasks, visits, files, saved views | Notes |
|---|---|---|
| **ADMIN** | All records in own organisation | MFA required (AUTH-07). Cannot deactivate the last active Admin. Only role that reads the audit log, manages users, stages, sources and settings |
| **MANAGER** | Records assigned to members of the Manager's own team **plus** unassigned records (D5, P0-A3) | May be granted `lead.export` within scope (P0-A4). No access to leads of other teams |
| **AGENT** | Records assigned to self | Create leads = yes, assigned to self (D6, P0-A3). Export = no. Assign/reassign = no. Archive/restore = no. Delete = no. Audit log = no |
| **PLATFORM_OPERATOR** | No lead data through normal screens (PLAT-01) | Separate table, role and API surface. Support access only with `support_access_grant`: recorded consent, expiry, audit event |

Binding rules:
1. A record outside the caller's scope returns **404**, never 403, so existence is not revealed.
2. A denied action on an in-scope record returns **403** with Problem Details code `FORBIDDEN` and no object data.
3. Permissions are named and mapped to roles through `role_permission`. Checks are done in the service layer; RLS (`app.organization_id`) is the second layer and does not replace scope checks.
4. Team membership check and assignment check are done in the same query as the tenant filter.
5. Platform Operator can create and suspend organisations, but cannot read their leads. Suspension ends sessions at the next request.
6. Every route in the OpenAPI spec below must appear in section 3 with a role/scope result. The test generator builds the cases from this table.

## 2. Permission codes (seed)

| Code | Meaning | ADMIN | MANAGER | AGENT |
|---|---|---|---|---|
| `lead.read` | View leads in scope | yes | yes | yes |
| `lead.create` | Create lead | yes | yes | yes (D6) |
| `lead.update` | Edit lead in scope | yes | yes | own only |
| `lead.assign` | Assign / reassign lead | yes | within team | no |
| `lead.archive` | Archive / restore | yes | in scope | no |
| `lead.delete` | Permanent delete, with reason, audited | yes | no | no |
| `lead.merge` | Merge confirmed duplicates | yes | in scope | no |
| `lead.bulk` | Bulk assign / stage / tag | yes | in scope, within assign rights | no |
| `lead.import` | CSV import | yes | no | no |
| `lead.export` | CSV export | yes | if granted (default yes, P0-A4), in scope | no |
| `lead.contact` | Log a call / message / meeting outcome | yes | in scope | own |
| `lead.consent` | Change consent / do-not-contact | yes | in scope | own |
| `lead.reopen` | Reopen WON or LOST lead | yes | in scope | no |
| `lead.stage.move` | Move lead to an OPEN stage | yes | in scope | own |
| `task.read`, `task.manage` | Follow-ups | yes | in scope | own |
| `visit.read`, `visit.manage` | Site visits | yes | in scope | own |
| `property.read` | View properties | yes | yes | yes |
| `property.write` | Create / edit / delete properties, link to leads | yes | yes | no |
| `attachment.read`, `attachment.write` | Files on records in scope | yes | in scope | own leads only (read/write) |
| `config.read` | Read stages, sources, reasons, tags, property types | yes | yes | yes |
| `config.write` | Manage stages, sources, reasons, tags, property types | yes | no | no |
| `settings.read` | Read settings | yes | no | no |
| `settings.write` | Change settings (profile, logo, timezone, currency, retention, round-robin) | yes | no | no |
| `user.read` | View users, teams | yes | own team only | no |
| `user.manage` | Invite, edit, activate, deactivate, reset link, bulk reassign | yes | no | no |
| `team.manage` | CRUD teams | yes | no | no |
| `report.read` | Dashboard and reports in scope | all | team | own |
| `audit.read` | Audit log | yes | no | no |
| `privacy.manage` | Privacy requests | yes | no | no |
| `saved_view.manage` | Own saved views | yes | yes | yes |
| `notification.read` | Own notifications | yes | yes | yes |
| `platform.manage` | Create / suspend organisations (separate surface) | — | — | — |

## 3. Endpoint authorisation matrix (API `/api/v1`, unless noted)

Key: **A** = Admin (all in org), **M** = Manager (team + unassigned), **G** = Agent (own), **S** = self only, **P** = public (rate limited), **O** = platform operator, **X** = denied. Scope is checked in SQL. Out-of-scope ID → 404.

### Auth and session
| Method and path | A | M | G | Notes |
|---|---|---|---|---|
| `POST /auth/login` | P | P | P | Body: organisation slug, email, password. Same response for unknown slug, email or wrong password. Throttled by account and IP |
| `POST /auth/mfa/verify` | P | P | P | MFA challenge token, TOTP or recovery code. Rate limited |
| `POST /auth/refresh` | P | P | P | Refresh cookie + CSRF header; rotation; reuse revokes family |
| `POST /auth/password/forgot` | P | P | P | Always 202, identical body |
| `POST /auth/password/reset` | P | P | P | Single-use token, password policy AUTH-05 |
| `POST /auth/invitations/accept` | P | P | P | Single-use, expiring |
| `POST /auth/logout` | S | S | S | Revokes current session |
| `POST /auth/logout-all` | S | S | S | Revokes all sessions, bumps `token_version` |
| `GET /me` | S | S | S | |
| `PATCH /me` | S | S | S | Name, phone |
| `POST /me/password` | S | S | S | Requires current password |
| `POST /me/mfa` | S | S | S | Enrol / confirm TOTP; recovery codes returned once |
| `GET /me/sessions` | S | S | S | |
| `DELETE /me/sessions/{id}` | S | S | S | Own session only, else 404 |
| `GET /app-config` | P | P | P | Version gate and support contact only; no PII |

### Users and teams
| Method and path | A | M | G | Notes |
|---|---|---|---|---|
| `GET /users` | ✓ | ✓ (own team) | X | Manager sees team members' summary only |
| `POST /users` | ✓ | X | X | Invite; audited |
| `GET /users/{id}` | ✓ | ✓ (own team) | S (self) | |
| `PATCH /users/{id}` | ✓ | X | X | Role, team, name; last-Admin rule |
| `POST /users/{id}/activate` | ✓ | X | X | |
| `POST /users/{id}/deactivate` | ✓ | X | X | Requires reassignment target for open leads/tasks (AUTH-09); last Admin denied |
| `POST /users/{id}/reset-link` | ✓ | X | X | Admin-issued one-time link (AUTH-04) |
| `GET /teams` | ✓ | ✓ | X | |
| `POST /teams`, `PATCH /teams/{id}`, `DELETE /teams/{id}` | ✓ | X | X | Delete only when empty |

### Leads
| Method and path | A | M | G | Notes |
|---|---|---|---|---|
| `GET /leads` | ✓ | ✓ | ✓ | Scope applied to search, filter, sort and counts |
| `POST /leads` | ✓ | ✓ | ✓ | Idempotency-Key required. Agent's new lead assigned to self |
| `GET /leads/{id}` | ✓ | ✓ | ✓ | Out of scope → 404 |
| `PATCH /leads/{id}` | ✓ | ✓ | ✓ | If-Match required; 412 on mismatch; agent edits own only |
| `POST /leads/{id}/archive` | ✓ | ✓ | X | |
| `POST /leads/{id}/restore` | ✓ | ✓ | X | |
| `DELETE /leads/{id}` | ✓ | X | X | Body reason required; audited; personal data erased |
| `POST /leads/duplicate-check` | ✓ | ✓ | ✓ | Returns only that a duplicate exists; details only for in-scope leads (LEAD-05) |
| `POST /leads/bulk` | ✓ | ✓ | X | Each record checked; assign requires `lead.assign` |
| `POST /leads/{id}/merge` | ✓ | ✓ | X | Survivor and source field choices; history kept |
| `POST /leads/{id}/assign` | ✓ | ✓ | X | Manager target must be in team or unassigned |
| `POST /leads/{id}/stage` | ✓ | ✓ | ✓ | WON/LOST reopen requires Manager/Admin + reason (PIPE-06) |
| `POST /leads/{id}/notes` | ✓ | ✓ | ✓ | Correction keeps earlier version |
| `POST /leads/{id}/contacts` | ✓ | ✓ | ✓ | Call / WhatsApp / meeting / email outcome |
| `GET /leads/{id}/activities` | ✓ | ✓ | ✓ | Cursor paged |

### Follow-ups, visits, properties, files
| Method and path | A | M | G | Notes |
|---|---|---|---|---|
| `GET /follow-ups`, `POST /follow-ups` | ✓ | ✓ | ✓ | Assignee must be in caller's assignable set |
| `GET /follow-ups/{id}`, `PATCH /follow-ups/{id}` | ✓ | ✓ | ✓ | |
| `POST /follow-ups/{id}/reschedule`, `/complete`, `/cancel` | ✓ | ✓ | ✓ | In scope |
| `GET /site-visits`, `POST /site-visits` | ✓ | ✓ | ✓ | Agent schedules for self or own lead; overlap warning |
| `GET /site-visits/{id}`, `PATCH /site-visits/{id}` | ✓ | ✓ | ✓ | |
| `POST /site-visits/{id}/outcome` | ✓ | ✓ | ✓ | |
| `GET /properties`, `GET /properties/{id}` | ✓ | ✓ | ✓ | Read all roles |
| `POST /properties`, `PATCH /properties/{id}`, `DELETE /properties/{id}` | ✓ | ✓ | X | Delete = archive (archived_at) |
| `PUT /leads/{id}/properties` | ✓ | ✓ | X | Lead must be in scope |
| `POST /attachments` | ✓ | ✓ | ✓ | Parent must be in scope; type by content, size limit, scan |
| `GET /attachments/{id}/download-url` | ✓ | ✓ | ✓ | Parent scope; scan CLEAN; link ≤ 15 min |
| `DELETE /attachments/{id}` | ✓ | ✓ | ✓ | Parent scope (agent: own leads) |

### Configuration, import/export, reports, other
| Method and path | A | M | G | Notes |
|---|---|---|---|---|
| `GET /stages`, `/sources`, `/lost-reasons`, `/tags`, `/property-types` | ✓ | ✓ | ✓ | Read all roles |
| `POST/PATCH/DELETE` on those collections | ✓ | X | X | Disabling a stage with leads requires target stage (PIPE-02) |
| `PUT /stages/order` | ✓ | X | X | |
| `GET /settings` | ✓ | X | X | |
| `PATCH /settings` | ✓ | X | X | Audited |
| `POST /imports`, `/{id}/mapping`, `/{id}/validate`, `/{id}/commit`, `GET /imports/{id}` | ✓ | X | X | |
| `POST /exports`, `GET /exports/{id}` | ✓ | ✓ if `lead.export` | X | Filters and scope applied on the server |
| `GET /reports/dashboard`, `/by-source`, `/by-stage`, `/trend`, `/conversion`, `/agents` | ✓ | ✓ (team) | ✓ (own) | No cross-scope counts |
| `GET /notifications`, mark read | S | S | S | |
| `GET /saved-views`, `POST /saved-views`, `PATCH /saved-views/{id}`, `DELETE /saved-views/{id}` | S | S | S | Own views only; shared views not in v1 |
| `GET /audit-events` | ✓ | X | X | |
| `GET /privacy-requests`, `POST /privacy-requests`, `GET/PATCH /privacy-requests/{id}` | ✓ | X | X | |
| `GET /actuator/health/*` | internal | internal | internal | Not exposed by Nginx; network restricted |

### Platform operator (separate surface, Phase 3, PLAT-01; not part of Phase 2)
| Method and path | Role | Notes |
|---|---|---|
| `POST /platform/v1/auth/login`, MFA endpoints | O | MFA required |
| `POST /platform/v1/organizations`, `GET /organizations`, `POST /organizations/{id}/suspend`, `/resume` | O | Audited. No lead PII in any response |
| `POST /platform/v1/support-grants` | O, with written consent recorded | Time-limited, audited; every data view while active is logged |

## 4. Test plan and Phase 2 S7 status

Parameterised suite builds, for every implemented route: {Admin, Manager, Agent} x {own record, teammate record, other-team record, unassigned record, other-tenant record} plus unauthenticated, expired token, revoked token, wrong-role, deactivated user, suspended organisation and MFA-restricted token. Expected results come from section 3. The route-coverage test compares Spring request mappings with this matrix and with `contracts/openapi.yaml`.

Implemented in Phase 2 S7 (2026-12-24):

- `backend/src/test/java/com/example/crm/identity/AuthorizationMatrixTest.java`: route coverage against Spring mappings and OpenAPI; Admin/Manager/Agent matrix; unauthenticated, malformed, expired, revoked, deactivated-user, suspended-organisation and MFA-restricted identities; self/team/other-team/other-tenant checks.
- `backend/src/test/java/com/example/crm/tenant/TenantIsolationTest.java`: list and audit tenant scope, cross-tenant ids return 404 on every target route, cross-tenant reassignee rejected, login organisation scope, raw `crm_app` queries see zero rows without context, append-only audit.
- `backend/src/test/java/com/example/crm/identity/ContractTest.java`: validates real responses for every implemented route against `contracts/openapi.yaml` with Atlassian `openapi-request-validator-core`.
- `web/e2e/journeys.spec.ts`: Playwright journeys 1 to 10 (including properties CRUD and attachment upload/download/delete in journey 5) on the Compose stack, run by the CI `e2e` job through `infra/scripts/run-e2e.sh`.

Scope note: 23 of the 26 planned Phase 2 routes are implemented and covered. `PATCH /me`, `GET /me/sessions` and `DELETE /me/sessions/{id}` are in the contract and section 3 but are not implemented in Phase 2. The route-coverage test fails when a Spring route lacks a matrix entry or an OpenAPI operation; it does not fail for contract operations that are not implemented yet. Phase 3+ contract paths are outside the Phase 2 gate. The gap is recorded in `docs/phase-2/PHASE_2_REVIEW_REPORT.md`.
