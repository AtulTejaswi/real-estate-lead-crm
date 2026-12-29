# Security checklist and standards mapping

Status: Phase 0 baseline (all items open). Targets from plan 8.1: OWASP ASVS 5.0 Level 2, MASVS, OWASP API Security Top 10 (2023), OWASP Top 10:2025.
This is a working checklist with planned evidence. **It is not a compliance claim.** Each item is ticked only when the named test or evidence exists and passes in CI.
ASVS chapter numbers below follow the ASVS 5.0 structure as understood at Phase 0; confirm exact chapter/requirement numbering against the official ASVS 5.0 text in Phase 1 and link each L2 requirement ID.

## 1. Plan section 8.1 checklist

| # | Control | Phase | Planned evidence | Status |
|---|---|---|---|---|
| S-01 | Threat model (STRIDE) before code, updated each phase | 0 | `docs/security/threat-model.md`; review note each phase | Draft done (Phase 0); updated for Phase 2 S7 (section 7) |
| S-02 | Server-side validation; parameterised queries only | 2-3 | Bean validation + unit tests; sort/filter allow-list; SAST | Open |
| S-03 | Object-level and tenant checks on every endpoint | 2+ | Authorisation matrix test, tenant isolation suite, route coverage CI check | Phase 2: matrix, isolation and route-coverage tests pass for 23 implemented routes; 3 planned session routes pending (section 7) |
| S-04 | TLS only, HSTS, CSP, strict CORS, secure headers | 1-2, 10 | Nginx config tests, ZAP baseline, header test | Partial (Phase 10): local edge headers and CSP verified by `security-check.sh`; 29 Dec 2026 ZAP baseline and fixes recorded in section 10 (COEP added; asset headers inherit the server headers). TLS and HSTS need staging (`docs/runbooks/server-hardening.md`) |
| S-05 | Rate and request-size limits at Nginx and application | 2, 10 | Nginx config, app throttling tests, k6 | Phase 2: Nginx limits and throttling tests done; Phase 10: local `security-check.sh --rate-limit` probe returns 429; bounded k6 script added, run on staging pending (section 7) |
| S-06 | Secrets outside Git; secret scanning; key rotation documented | 1, 10 | gitleaks CI gate (planted-secret test), `.env.example`, rotation runbook (Phase 10) | Partial (Phase 10): env files ignored and placeholders checked by `security-check.sh`, rotation runbook added (`docs/runbooks/key-rotation.md`); production secrets and rotation are human steps |
| S-07 | Encrypted disks and backups | 1, 10 | Compose/backup config, restore drill | Local part done (Phase 10): `backup.sh` (optional AES-256) and `restore-drill.sh` pass plain and encrypted; production disk encryption and offsite copies pending (`docs/runbooks/backup-and-restore.md`) |
| S-08 | Logs exclude passwords, tokens and contact details | 2, 10 | Log redaction allow-list + log-scan test | Local scan done (Phase 10): API logs have no tokens, password fields or emails (`security-check.sh`, `monitor.sh`); staging log shipping pending |
| S-09 | Containers run non-root, pinned images; DB and storage not public | 1, 10 | Dockerfile review, Trivy, Compose network review | Local evidence (Phase 10): api uid 10001, web uid 101, only web port published on loopback, Compose images pinned (`security-check.sh`); CI `release` job scans the built images on the release tag (not run yet, no tag) and host network checks are pending |
| S-10 | Server hardening: SSH keys only, firewall, automatic updates | 1, 10 | Provisioning script + server checklist | Checklist written (`docs/runbooks/server-hardening.md`); needs a real server (human) |
| S-11 | Dependency, container and licence scans; SBOM per release | 1, 10 | CI gates (OSV-Scanner, Trivy, licence check, CycloneDX SBOM) | CI gates exist (`docs/runbooks/ci-and-branch-protection.md`); the `release` job on `v*` tags builds the api and web images, scans them with Trivy and uploads image SBOMs (`release-sbom-<tag>`), and `security` runs on tags too. Local scans on 29 Dec 2026: OSV and Trivy clean (section 10). Job is ready but has not run on a tag yet |
| S-12 | Signed mobile releases, obfuscation, no secrets in apps | 1, 12 | CI signing config, artifact scan, review | Partial (28 Dec 2026): release signing from ignored `key.properties`, obfuscated signed `.aab`/`.apk` via `mobile/tool/build_android_release.sh`, HTTPS-only network config, no secrets in app source; artifact scan, keystore backup and real-device install still open |
| S-13 | Mobile: clear cached data on logout/revocation; screen privacy in app switcher | 2-5 | Widget/e2e tests + device check | Partial (28 Dec 2026): sign-out calls `/auth/logout` and clears tokens; rejected refresh clears the session and returns to sign-in (`session_test.dart`); app-switcher privacy and revoked-token device checks still open |
| S-14 | Independent penetration test before first paying customer | 10 | External report + retest | Open |

## 2. ASVS 5.0 Level 2 map (working set)

| ASVS area | Controls in this product | Phase | Evidence |
|---|---|---|---|
| Encoding and sanitisation | Output escaping, no raw HTML rendering, CSV formula neutralisation, header injection prevention | 1-7 | Component tests, export tests, ZAP |
| Validation and business logic | DTO validation, field allow-lists, scope/business rules in services, idempotency, concurrency `If-Match`, import validation | 2-7 | Unit + integration + mutation (PIT) |
| Web frontend security | CSP, no tokens in localStorage, CSRF for cookie refresh, secure cookie flags, no third-party scripts | 1-2 | CSP header test, web component tests |
| API and web service | REST conventions, paging limits, no excessive data in responses, method rules, resource-level auth | 2+ | Schemathesis, authz matrix |
| File handling | Type by content, size limit, malware scan, private storage, pre-signed expiry, EXIF strip | 6 | Integration + unit |
| Authentication | Argon2id, NIST 800-63B blocklist, no default password, MFA TOTP for Admin, recovery codes, throttling/lockout, enumeration-safe responses | 2 | Unit + integration + load |
| Session management | 10-min access token with status/version check, rotating refresh with reuse detection, logout all, device list/revoke | 2 | Integration token/session tests |
| Authorisation | Role + scope + tenant; 404 outside scope; RLS second layer; route coverage | 2+ | Matrix + tenant suite + RLS tests |
| Self-contained tokens | Signed JWT (short-lived), token version check, alg allow-list, issuer/audience checks | 2 | Unit + integration |
| OAuth/OIDC | Not used in v1 | — | N/A |
| Cryptography | Argon2id, SHA-256 for random tokens, encrypted TOTP secrets, keys outside DB/repo, no custom crypto | 2 | Code review, key management note |
| Secure communication | TLS, HSTS, secure cookies, certificate renewal | 1, 10 | Config + ZAP |
| Configuration | No debug in prod, error pages without stack trace, default credentials absent, security headers, dependency lock | 1-2 | Config review, startup tests |
| Data protection | PII minimisation, retention jobs, erasure, log redaction, backups encrypted, no PII in URLs | 2-9 | Data inventory tests, retention tests |
| Secure coding and architecture | Modular monolith boundaries (Spring Modulith/ArchUnit), thin controllers, DTOs only, no client-only permission checks | 1-2 | ArchUnit tests, review |
| Security logging and error handling | RFC 9457 Problem Details with `code` + `traceId`, append-only audit, no sensitive data in logs, health endpoints internal | 1-2 | Integration + log-scan test |
| WebRTC | Not used | — | N/A |

## 3. OWASP API Security Top 10 (2023)

| Risk | Control | Evidence | Phase |
|---|---|---|---|
| API1 Broken object level authorisation | Scope + tenant in repository queries; 404 out of scope; matrix test | Authz suite | 2+ |
| API2 Broken authentication | Token rotation, version checks, lockout, MFA, enumeration-safe reset | Integration | 2 |
| API3 Broken object property level authorisation | DTOs, no over-posting, dedicated action DTOs | Unit + integration | 2-3 |
| API4 Unrestricted resource consumption | Paging max 100, body and file size limits, rate limits, job limits (50k rows), timeouts | k6 + config tests | 1-7 |
| API5 Broken function level authorisation | Per-route role checks + CI route coverage | Matrix | 2+ |
| API6 Unrestricted access to sensitive business flows | No bulk messaging/automation in v1; import/export restricted + audited + idempotent | Integration | 7 |
| API7 SSRF | No user-supplied URLs fetched by server; storage keys generated server-side | Review | 6 |
| API8 Security misconfiguration | Headers, CORS, no debug, pinned images, non-root, private DB | ZAP + config review | 1, 10 |
| API9 Improper inventory management | OpenAPI is the inventory; `/actuator` internal only; route-to-matrix CI check | Contract tests | 1-2 |
| API10 Unsafe consumption of third-party APIs | SMTP/push adapters isolated, no third-party analytics SDK; timeouts | Review | 2 |

## 4. OWASP Top 10:2025 (map as understood; confirm final text in Phase 1)

| Risk | Control | Evidence | Phase |
|---|---|---|---|
| Broken access control | Tenant + scope + RLS, 404 outside scope, deny by default | Matrix + tenant suite | 2+ |
| Security misconfiguration | Hardened Nginx, headers, non-root containers, no debug | ZAP + review | 1, 10 |
| Software supply chain failures | Lockfiles, pinned images, OSV, Trivy, SBOM, licence gate | CI | 1 |
| Cryptographic failures | TLS, Argon2id, encrypted secrets, hashed tokens | Review + tests | 2 |
| Injection | Parameterised JPA/native queries, escaped output, CSV formula guard | SAST + tests | 2-7 |
| Insecure design | Phases, threat model, permission matrix, tests before code | This pack | 0+ |
| Authentication failures | See ASVS authentication | Integration | 2 |
| Software and data integrity failures | Append-only audit/history, idempotency, signed builds | Tests | 2-4 |
| Security logging and alerting failures | Audit log, alerts for failures, backup alerts, log retention ≥ 12 months | Ops + tests | 2, 10 |
| Mishandling of exceptional conditions | RFC 9457 errors without stack traces, global handler, no fail-open | Integration (no 500s) | 1-2 |

## 5. Mobile security (MASVS working map)

| Area | Control | Phase | Evidence |
|---|---|---|---|
| Storage | Encrypted local DB, Keychain/Keystore for tokens, clear cache on logout/revocation | 2-5 | Widget/e2e + code review |
| Crypto | Only platform crypto via secure storage; no custom crypto; certificate validation default | 2 | Review |
| Auth | Short-lived access token, refresh rotation, MFA, version gate | 2, 9 | Integration + mobile tests |
| Network | HTTPS only, no cleartext traffic, certificate pinning considered in Phase 10 | 1 | Manifest/Info.plist + ZAP |
| Platform interaction | No exported components with data, no world-readable files, screen privacy overlay | 2, 9 | Manifest review, test |
| Code quality | Obfuscation, release signing, no debuggable release | 1, 12 | Build config |
| Resilience | Root/jailbreak detection is advisory only; no offline editing; server is the authority | 2 | Review |

## 6. CI gates to add in Phase 1

Formatting and lint (Spotless, Error Prone, ESLint, `tsc`, `flutter analyze`), unit + integration (Testcontainers), architecture (Modulith/ArchUnit), mutation (PIT on permission/pipeline/metric code), API contract (openapi diff, Schemathesis), authorisation route coverage, tenant isolation suite, web component + Playwright, mobile widget/golden, accessibility (axe), licence check, gitleaks, OSV-Scanner, Trivy, SBOM, migration test (empty + upgrade), mobile build on macOS runner.

## 7. Phase 2 S7 security gate review (2026-12-24)

This is a working-status update, not a compliance claim. Evidence from the repository at the S7 review:

| Gate item | Evidence | Status |
|---|---|---|
| Full authorisation matrix and route coverage | `AuthorizationMatrixTest`: Spring routes under `/api/v1` match the matrix and OpenAPI; Admin/Manager/Agent plus unauthenticated, malformed, expired, revoked, deactivated, suspended-organisation, MFA-challenge and MFA-restricted identities; 403 bodies carry `code: FORBIDDEN`; self/team/unassigned/no-team/other-team/other-tenant checks | Pass |
| Tenant isolation suite | `TenantIsolationTest`: tenant-scoped lists and audit, cross-tenant target ids return 404 on every target route in both directions, cross-tenant reassignee rejected, login organisation-scoped, raw `crm_app` zero rows in all 8 RLS tables without context (table list read from `pg_class`), append-only audit checked in separate transactions with row count/content unchanged; `RowLevelSecurityTest` retained | Pass |
| Contract validation | `ContractTest` validates real responses for every implemented route against `contracts/openapi.yaml` using `openapi-request-validator-core` 3.0.0 | Pass |
| Playwright journeys 1 and 7 | `web/e2e/journeys.spec.ts` on Compose stack; CI job `e2e` via `infra/scripts/run-e2e.sh`; e2e edge config `infra/nginx/e2e-web.conf` | Local run recorded in `docs/phase-2/PHASE_2_REVIEW_REPORT.md`; CI job added, not yet run on GitHub |
| Web session cutoff on revocation | `AppLayout` validates `/me` with the in-memory token and refreshes when the token is absent; 401 redirects to `/sign-in`; journey 7 checks cutoff with the live access token and with the revoked refresh session; `App.test.tsx` | Pass |
| Threat model update | `docs/security/threat-model.md` section 4, Phase 2 S7 review update | Done |
| Open findings | M-1 refresh/logout CSRF and `SameSite=Strict` enforced and tested (closed); M-2 contract gap for PATCH /teams 400 closed; M-3 three planned session routes implemented; M-4 mobile e2e, k6 and ZAP environment-bound (Flutter/Dart not installed, k6 ran with expected threshold exit code, ZAP baseline timed out) | M-1 closed; M-2 closed; M-3 closed; see `docs/phase-2/PHASE_2_REVIEW_REPORT.md` |

## 8. Phase 10 local hardening review (2026-12-26)

Working-status update, not a compliance claim. Full report and the human/outside-tester list: `docs/phase-10/PHASE_10_REPORT.md`.

| Item | Evidence | Status |
|---|---|---|
| Backup and restore | `infra/scripts/backup.sh`, `infra/scripts/restore-drill.sh`; drill passed plain and encrypted on an isolated stack (35 table rows / attachment entries matched) | Local done; production offsite/encrypted backups pending (human) |
| Monitoring and alerts | `infra/scripts/monitor.sh`; healthy run passed, stopped-API run failed 3 checks and posted one alert, restart posted recovery; `docs/runbooks/monitoring-and-alerts.md` | Local script verified; external uptime monitor, log shipping and on-call pending (human) |
| Edge headers, actuator, ports, non-root, pinned images | `infra/scripts/security-check.sh`: 18 PASS with `--rate-limit` on an isolated stack | Local evidence; TLS/HSTS on a real host pending (human) |
| Log redaction | API log scan for tokens, password fields, emails: clean; Spring Boot default user auto-configuration disabled (no generated security password line) | Local scan passes; log pipeline retention pending |
| Key rotation | `docs/runbooks/key-rotation.md`; MFA encryption key versioning implemented (`V14`, `SecretCipher` current + old key versions, `SecretCipherTest` 4 tests) | Documented and tested; production rotation is a human step |
| Server hardening | `docs/runbooks/server-hardening.md` | Checklist ready; real server provisioning pending (human) |
| Penetration test, accessibility audit | Not started | Outside tester / human |
| Local load and soak | `infra/scripts/run-load-soak.sh` on fresh isolated stack, 28 Dec 2026: PASSED, 0 errors (load 10 workers/20 s, p95 reads 39.7 ms, writes 49.9 ms; soak 5 workers/60 s, p95 reads 21.8 ms, writes 30.2 ms); `docs/phase-11/LOAD_SOAK_REPORT.md` | Local small check done; staging load/soak with 200,000 leads and 24 to 72 hour soak pending (human) |

## 9. Pre-release security pass (29 December 2026)

Working-status update after the owner asked for maximum data protection before Play Store launch. Automated tests and config checks are listed; device and real-host items remain open.

| Control | Change and evidence | Status |
|---|---|---|
| Deny by default | `SecurityConfig` now ends with `.anyRequest().denyAll()` (public, signed-link and error dispatches are explicit); removed unused Swagger/webjars bypass in `JwtAuthenticationFilter`. `AuthorizationMatrixTest` (5 tests) passed | Verified |
| Token validation | `JwtService` validates issuer `crm-api` as well as expiry and HS256 allow-list | Verified by tests |
| Production secrets | New `ProductionSecurityGuard` (`prod` profile only) refuses to start with local/default JWT, signing, MFA or file keys, a non-HTTPS `WEB_BASE_URL` or a stub scanner. `ProductionSecurityGuardTest` 2 tests passed | Verified |
| Attachment data at rest | `FileSystemObjectStorage` encrypts every new object with AES-256-GCM and a random nonce (`FILES_ENCRYPTION_KEY`); legacy plaintext reads are off in staging (`FILES_ALLOW_LEGACY_PLAINTEXT=false`). `FileSystemObjectStorageTest` 3 tests and `ExportImportHttpTest` passed | Verified |
| Document retention | Migration V16; export CSV files deleted and job set `EXPIRED` after 7 days; import source CSV deleted right after success/failure; import error file and row errors deleted after 30 days (`RetentionService`, `ImportService`). `ExportImportHttpTest` 5 tests including cleanup passed; `FlywayMigrationTest` (16 migrations) and `PrivacySettingsHttpTest` (4 tests) passed | Verified |
| Access logs | Nginx configs use `crm_safe` log format with `$uri` only (no query); Caddy example deletes `signature`, `expires`, `org` from `request>uri`. Added COOP, CORP, COEP and `X-Permitted-Cross-Domain-Policies` headers. `nginx -t` passed for all four configs | Verified; host Caddy check pending |
| Mobile data protection | Sign-out revokes the refresh token and deletes both tokens from secure storage (top bar and Profile); release builds reject non-HTTPS `API_BASE_URL`; Android backup/device transfer disabled, `FLAG_SECURE` set, network security config allows cleartext only in debug; release signing uses `android/key.properties` and never the debug key. Files changed; Flutter/Android SDK is not installed on this PC, so these changes are not compiled or device-tested | Code only; needs build and device check |
| Store privacy pages | Public `/privacy-policy` page added and linked from sign-in, Help and account deletion; route test passes (web suite 45 tests); `docs/security/data-storage.md` records where each data type lives | Verified |
| Remaining external items | Independent penetration test, real-device checks with signed builds, Play Console Data Safety submission, TLS/HSTS on a real host, offsite encrypted backups and disk encryption on the server | Open (owner/host) |

## 10. Local automated security scans (29 December 2026)

Working-status update, not a compliance claim. Full report and raw outputs: `docs/security/scans/2026-12-29/REPORT.md`.

| Scan | Result | Follow-up |
|---|---|---|
| OSV-Scanner 2.8.1 on all lockfiles | No issues found (backend `pom.xml`, mobile `pubspec.lock`, web `package-lock.json`) | None |
| Trivy 0.77.0 filesystem (vuln, secret, misconfig; CRITICAL/HIGH gate) | 0 findings; exit 0 | None |
| Trivy 0.77.0 images api and web (vuln, secret; CRITICAL/HIGH gate) | 0 findings (api: Ubuntu 24.04 + `app.jar`; web: Alpine 3.24.2); exit 0 | Rerun on release tags in CI |
| OWASP ZAP 2.17.1 baseline on a fresh stack | Before fix: 0 FAIL, 6 WARN, 62 PASS. After fix: 0 FAIL, 3 WARN (all informational), 65 PASS | Fixed missing headers on `/assets/` by removing the location-level `add_header` so server headers inherit; added COEP `require-corp` in all four edge configs; SPA shell now `no-cache`; remaining informational alerts accepted (cached public static files, modern SPA, React Router URL in bundled comment) |
| `security-check.sh` on the fresh stack | 24 PASS, 0 FAIL, 2 warnings (rate-limit probe skipped; TLS/HSTS needs staging); follow-up run with `--rate-limit` on fresh `crm-scan-rl` stack: 25 PASS, 0 FAIL, 1 warning (TLS/HSTS needs staging), login throttling returned 429 (`security-check-rate-limit.txt`) | Staging TLS/HSTS checks on the host |

Not covered: authenticated ZAP or API fuzzing, TLS/HSTS on a real host, mobile build artifacts (no Flutter/Android SDK on this PC), and lower-severity Trivy findings (gate is CRITICAL/HIGH).

## 11. CRM security parity (2026-12-29)

The benchmark review in `docs/security/crm-security-parity.md` compares the app
with Salesforce, HubSpot, Zoho CRM, Pipedrive and Dynamics 365 controls.

Changes from that review:

- Server-side idle session expiry: `AuthService.refreshToken` rejects and
  revokes a refresh session when `last_used_at` is older than
  `crm.auth.refresh-idle-timeout-minutes` (default 15; env
  `AUTH_REFRESH_IDLE_TIMEOUT_MINUTES`; 0 disables). Access tokens still expire
  after 10 minutes.
- Web Security page (`/security`): active session list with device, user agent,
  IP, last used and expiry time; revoke another device; sign out all devices.
- Web idle lock: `AppLayout` signs out after 15 minutes without activity.
- Mobile Devices and sessions screen (`/sessions`): same list, revoke one
  device and sign out all devices.
- Mobile background lock: `CrmApp` clears the session when the app resumes
  after 15 minutes in the background.
- Tests: backend `SecurityS6HttpTest.idleRefreshSessionExpiresAndCannotRefresh`;
  web `SecurityPage.test.tsx` and idle test in `App.test.tsx`; mobile
  `session_test.dart` idle helper test and `sessions_screen_test.dart`.

Still open: SSO/SAML, IP allowlist, enforced MFA for all users, login history
and new-device alerts, step-up approval for exports, biometric mobile app lock,
and real-host TLS/HSTS and external penetration test.
