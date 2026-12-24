# Threat model (STRIDE)

Status: Phase 0 draft for approval. Required before code (plan 8.1). Review and update in every phase.

## 1. Scope and method

- System: multi-tenant real-estate lead CRM. Web console, Flutter apps, Spring Boot API, PostgreSQL, SeaweedFS (S3 API), Nginx, SMTP/push adapters (optional), platform operator surface.
- Method: asset and trust-boundary inventory, STRIDE per boundary, risks scored Low/Medium/High/Critical, each threat mapped to a control and to the test that proves it.
- Targets: OWASP ASVS 5.0 Level 2, MASVS, OWASP API Security Top 10 (2023), OWASP Top 10:2025. Not a compliance claim (see checklist).

## 2. Assets (what an attacker wants)

| ID | Asset | Why it matters |
|---|---|---|
| AS-1 | Lead PII: name, phone, email, location, budget, notes, consent | Customer data; DPDP obligations; a leak between businesses is the worst failure |
| AS-2 | User credentials, password hashes, TOTP secrets, recovery codes | Account takeover exposes all data of a business |
| AS-3 | Access tokens, refresh tokens, sessions | Session hijack |
| AS-4 | Attachments and exports (CSV) | Documents, customer lists |
| AS-5 | Audit log and stage history | Integrity of evidence; tampering hides abuse |
| AS-6 | Tenant boundary and scope rules | Cross-tenant or cross-team leakage |
| AS-7 | Platform operator access | Break-glass path into all tenants |
| AS-8 | Backups, encryption keys, secrets | Full compromise if leaked |
| AS-9 | Availability of API and database | Loss of selling and lead-response ability |

## 3. Trust boundaries

1. Internet / mobile networks -> Nginx (TLS termination).
2. Nginx -> Spring Boot API (only app port; actuator internal only).
3. API -> PostgreSQL (separate roles: app role with RLS, migration role, retention role; app role has no UPDATE/DELETE on append-only tables).
4. API -> SeaweedFS (private; pre-signed, short-lived URLs).
5. API -> ClamAV (separate container/network).
6. Platform operator -> normal API (separate auth, separate tables, support grant required).
7. CI/CD and developers -> production (secrets, deploy approval).
8. API -> SMTP / push adapter (no PII beyond required message content).
9. App-switcher, shared devices, device loss -> mobile local cache.
10. Logging pipeline -> logs and metrics store.

## 4. Threat register

Each row: ID, STRIDE category, threat, score, control, verification.

### Boundary 1-2: external to API (web and mobile)

| ID | Cat | Threat | Score | Control | Verification |
|---|---|---|---|---|---|
| T-01 | S | Attacker signs in with stolen or guessed password; credential stuffing | High | Argon2id; NIST 800-63B blocklist; per-account + per-IP throttling and lockout with exponential backoff and cap; MFA for Admin (AUTH-05/06/07) | Load test of guesses, unit blocklist, integration lockout |
| T-02 | S | Token stolen from browser (XSS) or mobile device | High | Web: access token in memory only, refresh in HttpOnly+Secure+SameSite=Strict cookie with CSRF header; strict CSP; mobile: Keychain/Keystore; short access token 10 min; token version check | CSP tests, ZAP, mobile storage review |
| T-03 | S | Refresh token reuse after theft | High | Rotation each use; reuse revokes whole family; hashed storage | Integration test token reuse |
| T-04 | T | Request tampering of role, tenant id, or lead fields in body | Medium | DTOs only; server derives tenant from token, never body; server-side validation; ignore unknown fields; bean validation | API contract tests, integration |
| T-05 | R | Repudiation of a stage change, deletion or export | Medium | `audit_event` with actor, IP, traceId; append-only; audit for exports/imports/deletes/settings | Immutability test, audit coverage test |
| T-06 | I | Error messages, login, password reset or duplicate check reveal existence or other-tenant data | High | Generic messages; identical forgot-password response; out-of-scope = 404; duplicate check only says "exists"; RFC 9457 without stack traces | Authorisation matrix, tenant suite, timing tests |
| T-07 | D | Login or API flooding | Medium | Nginx rate limits + app throttling; request size limits; paging max 100 | k6, config review |
| T-08 | E | Broken object-level authorisation (IDOR): change lead id in URL | Critical | Scope check in service query; RLS second layer | Authorisation + tenant tests |
| T-09 | E | Mass assignment / field escalation (e.g. agent sets assigned_user_id, stage category, version) | High | DTO allow-lists; dedicated action endpoints (`/assign`, `/stage`) with own permission check | Unit + integration + mutation tests |
| T-10 | E | SQL injection in search/filter/sort | High | Parameterised queries; allow-list of sort/filter fields; no string concatenation | SAST, integration with injection payloads |
| T-11 | E | CSV formula injection in export | High | Prefix `= + - @ TAB CR` with `'`; tests with formula payloads | Unit + integration (LEAD-07) |
| T-12 | E | Malicious CSV import (encoding, huge cells, zip-bomb-like values) | Medium | Row/cell limits, encoding detection, per-row errors, background job, no partial corruption | Integration 50k/broken encodings |

### Boundary 3 and 4: database, storage, files

| ID | Cat | Threat | Score | Control | Verification |
|---|---|---|---|---|---|
| T-13 | I | Cross-tenant read via forgotten `WHERE organization_id` in a new query | Critical | Service-level tenant scope + PostgreSQL RLS with non-bypass app role; composite FKs; dedicated isolation suite | RLS tests, tenant suite on search/export/reports/files/jobs |
| T-14 | T | Cross-tenant pointer through FK (lead pointing to other org's stage/source/agent) | High | Composite FK `(organization_id, x_id)` | Migration test, integration |
| T-15 | T | Concurrent edit silently overwrites another user's change | Medium | `version` + `If-Match`; 412; "record changed" screen | Concurrency test |
| T-16 | T | Duplicate submission on poor network creates two leads/tasks/imports | Medium | `Idempotency-Key` + stored response; unique `(organization_id, key, endpoint)` | Retry tests (LEAD create, import commit) |
| T-17 | E | Malware uploaded as attachment; wrong content type | High | Content-type sniffing by bytes, size limit, ClamAV scan, quarantine until CLEAN, no download while PENDING/INFECTED | Integration: wrong type, oversize, EICAR test string |
| T-18 | I | File exposed through guessable URL or long-lived link | High | Private bucket; keys random; pre-signed URLs ≤ 15 min; permission check at issue time; no direct storage access | Expired-link test, cross-tenant file test, config review |
| T-19 | I | EXIF/GPS metadata leaks customer home location | Medium | Strip metadata on images before storage | Unit test with EXIF fixture |
| T-20 | T | Audit or timeline history edited or deleted | High | Append-only tables; app role lacks UPDATE/DELETE; retention uses separate role | DB privilege test, integration |
| T-21 | I | Database or storage exposed publicly | Critical | Containers on internal network, no host port publish; firewall; strong random passwords | Compose/network review, port scan in Phase 10 |
| T-22 | T | Lost data after failure; corrupted backup | High | WAL archiving, daily encrypted off-site backups, keys stored apart, monthly restore drill | Restore drill (Phase 10) |

### Boundary 6: platform operator and support access

| ID | Cat | Threat | Score | Control | Verification |
|---|---|---|---|---|---|
| T-23 | E | Platform operator reads customer lead data without consent | Critical | Separate operator table/surface; no lead endpoints for operator role; support grant with recorded consent and expiry; audit every access; RLS does not use operator org | Authz test: operator token on every tenant endpoint = 404/403 |
| T-24 | S | Operator account compromise | High | MFA mandatory; least privilege; alerts on operator access | Phase 2 review, monitoring |
| T-25 | T | Suspended business keeps working | Medium | Org status checked on each request (with user status and token version) | Integration: suspend ends next request |

### Boundary 9: mobile and device

| ID | Cat | Threat | Score | Control | Verification |
|---|---|---|---|---|---|
| T-26 | I | Lead data remains on lost or shared device or in app switcher | High | Encrypted local DB; clear cached data on logout/revocation; screen privacy overlay in app switcher; no offline editing (A6) | Mobile widget/e2e, code review |
| T-27 | S | Secrets or admin keys embedded in app binary | High | Only API base URL and public config in app; signed release; obfuscation; no secrets in repo | Secret scan of build artifacts |
| T-28 | T | Wrong device clock breaks due dates or token logic | Medium | Server time is authority for tokens and deadlines; show client clock warning | Mobile unit test, integration |
| T-29 | D | Stale app version with security fix not applied | Medium | Minimum-supported-version gate via `/app-config` (SET-07) | Integration, mobile widget |
| T-30 | E | Notification preview shows phone number on lock screen | Medium | Notification text hides phone numbers (TASK-05) | Widget test |

### Boundaries 5, 7, 8, 10: integrations, supply chain, logs

| ID | Cat | Threat | Score | Control | Verification |
|---|---|---|---|---|---|
| T-31 | I | PII or secrets in logs and error reports | High | Structured logs with field allow-list/redaction (passwords, tokens, phone, email); no request-body logging; traceId only | Log scanning test with synthetic PII |
| T-32 | E | Vulnerable or wrongly licensed dependency, or compromised package | High | Pinned versions, lockfiles, OSV-Scanner, Trivy, licence policy (no AGPL), SBOM per release, Dependabot-style updates | CI gates |
| T-33 | S | Secret committed to Git | High | `.env` ignored, `.env.example` only, gitleaks in CI, key rotation runbook | CI planted-secret test (Phase 1 gate) |
| T-34 | E | Compromised CI or deploy credentials | High | Least-privilege tokens, protected branch, environment approval for production, pinned images | CI config review |
| T-35 | E | Tenant data mixed in email or notification provider | Medium | Email adapter sends only to user's own address; no lead PII in notifications except safe fields; SMTP optional | Integration, adapter review |
| T-36 | S | Admin or internal abuse of export | Medium | Export permission, scope filter server side, audit every export, expiring link | Authz, audit tests |
| T-37 | I | Imported file kept longer than needed | Medium | Row errors removed after 30 days; export files 7 days; retention job | Retention job test |
| T-38 | T | HTMl/XSS from lead notes rendered in web console | High | React escaping; no `dangerouslySetInnerHTML`; CSP; notes as plain text | ZAP, component tests |
| T-39 | R | Privacy request not fulfilled within legal timeline | Medium | `privacy_request` workflow, due date, erasure across files and history, audit | Phase 9 tests |
| T-40 | E | Session survives deactivation or role downgrade | High | Status, token version, org status and role loaded/checked on each request; refresh revokes on change | Integration (deactivate, downgrade), e2e journey 7 |

### Phase 2 S7 review update (2026-12-24)

S7 evidence: `AuthorizationMatrixTest` and `TenantIsolationTest` cover tenant isolation (T-06, T-08, T-13) for every implemented Phase 2 route; `ContractTest` validates responses against the contract (T-04, error-shape parts of T-06); Playwright journey 7 verifies T-40 for the web console (a deactivated Agent loses the session on the next protected navigation with the live access token, and a direct protected-route visit returns to sign in because the refresh session is revoked); `SecurityS6HttpTest` and `AuthThrottleTest` cover lockout and deactivated sessions; `RowLevelSecurityTest` covers RLS and append-only audit (T-05). S7 fixes: RFC 9457 Problem Details on filter-produced 401/403 responses, logout/logout-all 204 responses, logout no longer fails with a duplicate session insert, and team-name validation returns 400 as the contract expects for POST /teams. The duplicate `TenantFilter` was removed; `JwtAuthenticationFilter` is the single authentication filter and is not auto-registered a second time by the servlet container.

Open items from the S7 review:

- **M-1 (Medium, closed):** refresh cookie is now `HttpOnly; Secure; SameSite=Strict`; the readable CSRF cookie uses path `/`; `AuthController` requires and validates `X-CSRF-Token` on web refresh, logout and logout-all, including cookie-based requests; the web client sends `X-CSRF-Token` from the response header with cookie fallback. Evidence: `WebSessionCsrfTest` (2 tests), `ContractTest` CSRF 401 cases, Playwright journeys 1 and 7.
- **M-2 (Low, open):** `PATCH /teams/{id}` does not declare a 400 response in the frozen Phase 2 contract although invalid team names return 400 (POST /teams does declare 400). Align in the next contract revision (Phase 2 does not change the contract).
- **M-3 (Scope gap, open):** `PATCH /me`, `GET /me/sessions` and `DELETE /me/sessions/{id}` are planned Phase 2 routes but are not implemented; the route-coverage test covers the 23 implemented routes. Owner decision is needed before Phase 2 exit.
- **M-4 (Verification gap, environment-bound):** journey 7 was run on web (Playwright) and backend session revocation; no mobile device/emulator e2e ran because Flutter/Dart SDK is not installed on this host. The bounded k6 login-guess script (`infra/loadtest/login-guess.js`) ran and its checks passed, but its `http_req_failed` threshold exits with code 99 because it intentionally receives 401/429. The ZAP baseline timed out after 5 minutes and could not finish.

## 5. Assumptions and residual risks

- Single VPS is a single point of failure; stated honestly in customer terms (plan 10.3). Mitigation: tested restore drill, off-site backups.
- ClamAV is GPLv2 and runs as a separate service; distribution model needs legal review before shipping containers to customers (recorded in data inventory and Phase 0 report).
- No offline editing in v1 reduces conflict and data-leak risk.
- Threat model is reviewed and updated in every phase; penetration test before the first paying customer (Phase 10).

## 6. Verification map (summary)

| Control family | Test/evidence | Phase |
|---|---|---|
| Tenant isolation + RLS | Dedicated tenant suite, RLS tests, authz matrix | 2 (extended every phase) |
| Auth (lockout, reuse, MFA, enumeration) | Integration + load | 2 |
| Object-level authorisation | Parameterised matrix, CI route coverage | 2+ |
| Input validation, injection, XSS | Unit, integration, SAST, ZAP | 2-10 |
| File upload and download | Integration + config review | 6 |
| Export/import safety | Unit + integration | 7 |
| Log redaction | Log scan test | 2 |
| Secrets and supply chain | CI gates (gitleaks, OSV, Trivy, licence, SBOM) | 1 |
| Mobile storage and screen privacy | Widget/e2e + manual device check | 2-5 |
| Backup and restore | Scripted drill | 10 |
| Penetration test | External report, fixes closed | 10 |
