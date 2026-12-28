# Phase 10 hardening report (started)

Date: 26 December 2026
Scope of this slice: monitoring, backup, restore and security checklist items that can be built and tested on this machine. Nothing was deployed to a real server, and no external test was booked.

## 1. What was added locally

### Scripts

| Script | What it does | Verified |
|--------|--------------|----------|
| `infra/scripts/backup.sh` | Dumps PostgreSQL (`pg_dump -Fc`), archives the `files-data` and `storage-data` volumes, writes a manifest and SHA256 checksums, optional AES-256 encryption with `BACKUP_PASSPHRASE`. Output goes to `backups/<timestamp>/` (ignored by git). | Plain and encrypted backup ran on an isolated stack. |
| `infra/scripts/restore-drill.sh` | Starts a separate `crm-restore-drill` project on port 18090 with fresh volumes, restores the database and attachment volume, waits for API health, calls `app-config` through the edge, compares row counts of every public table with the source, then removes the drill stack. | Plain drill: PASSED, 35 tables matched, attachment entries matched. Encrypted drill with passphrase: PASSED. Encrypted backup without passphrase: refused as expected. |
| `infra/scripts/monitor.sh` | One-shot or `--watch` health checks: web edge, API+database through the edge, db/clamav/api container health, all five services running, free disk, backup age, token scan in API logs. Optional `ALERT_WEBHOOK_URL` sends `{"text": "..."}` on first failure and on recovery. | Passed on healthy stack. With the API stopped it reported 3 failures and posted one alert; after restart it posted one recovery message and passed. |
| `infra/scripts/security-check.sh` | Local security evidence: five security headers at the edge, actuator 404 at the edge, no published ports for db/storage/clamav/api, web bound to loopback, non-root api (uid 10001) and web (uid 101), pinned Compose images, `.env` not tracked and example values fake, API log scan for tokens/password fields/emails, optional `--rate-limit` login throttle probe. | Passed with `--rate-limit` on an isolated stack. WARN lines are expected for TLS/HSTS and the skipped throttle probe when `--rate-limit` is not used. |

### Runbooks

- `docs/runbooks/backup-and-restore.md`: backup contents, commands, drill steps, manual restore, production gaps.
- `docs/runbooks/monitoring-and-alerts.md`: checks, thresholds, webhook setup, what to do for each failing check, production gaps.
- `docs/runbooks/server-hardening.md`: TLS/HSTS at the edge, real server checklist, mobile and external checks.
- `docs/runbooks/key-rotation.md`: what each secret protects, local practice rotation, production procedure, known follow-ups.

### Repository changes

- `.gitignore` ignores `backups/`.
- `docs/security/security-checklist.md` sections 1 and 8 updated with the Phase 10 local evidence and remaining gaps.
- `README.md` status, local hardening commands and remaining-work list updated.

### Code follow-ups done (26 Dec 2026)

- **MFA encryption key rotation (LEAD/security):** `V14__mfa_key_version.sql` adds `mfa_credential.key_version` (schema phase 10). `SecretCipher` now accepts a current key version and optional old keys (`version:base64`, comma separated), encrypts with the current key and decrypts rows with the version stored on the row. `MfaService` stores and reads the version. `application.yml`, Compose and `.env.example` carry the new variables; `docs/runbooks/key-rotation.md` has the rotation steps. `SecretCipherTest` has 4 tests (encrypt/decrypt, tamper/wrong key, rotation with an old key, bad configuration).
- **Default Spring user disabled:** `spring.autoconfigure.exclude` removes `UserDetailsServiceAutoConfiguration`, so startup no longer prints a generated security password. Authentication is JWT-only.
- **Staging configuration:** `infra/compose/docker-compose.staging.yml` (production logging profile, HTTPS cookies, required real secrets, staging edge), `infra/nginx/staging-web.conf` (HSTS plus the same headers and limits as local), `infra/tls/Caddyfile.example` (host TLS with automatic certificates and HTTP to HTTPS redirect).
- **Checks and plans:** `infra/scripts/staging-check.sh` (HTTPS health, API through the edge, actuator 404, security headers, no version banner, HTTP to HTTPS redirect, certificate expiry), `infra/loadtest/read-load.js` (bounded read-load k6 script for staging), `docs/runbooks/staging-deploy.md`, `docs/runbooks/performance-and-soak-test.md`, `docs/phase-11/PHASE_11_PLAN.md`, `docs/phase-12/RELEASE_CHECKLIST.md`, `docs/phase-13/LAUNCH_PLAN.md`.

Verification for these follow-ups: backend compile and Spotless passed; `SecretCipherTest` 4 tests, `FlywayMigrationTest` (14 migrations, schema phase 10) and `MfaHttpTest` 2 tests passed with Docker. `staging-web.conf` passed `nginx -t` and the staging Compose override passed `docker compose config`. `staging-check.sh` syntax passed; it has not been run against a real HTTPS host and `read-load.js` has not been run yet.

## 2. Test conditions

- Tested on an isolated Compose project `crm-hardening` (port 18085), built from the current images, with a bootstrapped Admin and a probe attachment file. The project and its volumes were removed after the checks.
- The old development stack `crm-local` was not changed. Its API container was already restarting before this work (it uses an older schema state and has no `files-data` volume). `monitor.sh` and `security-check.sh` fail on that stale stack, correctly.
- No application code and no database migrations changed in this slice.

## 3. What needs a human or outside tester

These cannot be finished from this machine or by code alone:

| Area | Item | Who | Blocking for release |
|------|------|-----|----------------------|
| Security | Independent penetration test before the first paying customer, fixes and retest with zero open S1/S2 and no critical/high findings | Outside tester (budget, scope, report) | Yes |
| TLS / hosting | Deploy staging on a real server, add HTTPS, HSTS, certificate renewal, automatic security updates, SSH keys-only, firewall, real secret store (`server-hardening.md`) | Human with hosting access | Yes |
| Backups | Encrypted disks, scheduled offsite encrypted backups, restore drill on staging with time recorded | Human with hosting access | Yes |
| Monitoring | External uptime monitor, log shipping with 12-month retention, alerts for TLS expiry, API errors, lockouts, disk/CPU; on-call owner | Human with hosting and chat access | Yes |
| Supply chain | Trivy/OSV/SBOM and image scan on the release tag; review any new findings (CI `release` job is ready; first real tag run pending) | Human pushes the release tag and reviews findings | Yes before release tag |
| Secrets | Generate real production secrets, rotate them, store offline | Human (key versioning is now implemented) | Yes |
| Mobile | Build, sign and test the app on real Android and iOS devices (including logout cache clear, app-switcher privacy, TalkBack/VoiceOver) | Human with Flutter/Dart, device and store accounts | Yes |
| Accessibility | WCAG 2.2 AA audit of web and equivalent mobile check with screen readers | Outside tester or trained human | Recommended before beta |
| Performance | Load test and soak test on staging against targets (200,000 leads, 100 concurrent users, 24 to 72 hour soak). Small local check passed 28 Dec 2026 on a fresh stack: 0 errors, p95 reads 39.7 ms, p95 writes 49.9 ms at peak (`docs/phase-11/LOAD_SOAK_REPORT.md`) | Human with a staging stack and k6 | Recommended before beta |
| Legal / privacy | Lawyer review of privacy notice, DPA, sub-processor list, breach runbook, consent per lead source | Lawyer | Yes (Phase 9 exit rule) |
| Product decisions | Product name, domain, app identifiers (D2), store accounts, reviewer demo account | Owner | Yes before store release |

## 4. Commands and results (26 Dec 2026)

Run on isolated project `crm-hardening`, port 18085, `BACKUP_DIR=/tmp/crm-hardening-backups`:

```
bash infra/scripts/backup.sh
  OK: database dump (168740 bytes), files-data (10240 bytes), storage-data (51200 bytes)
bash infra/scripts/monitor.sh
  all 9 checks passed (exit 0)
WEB_PORT=18085 bash infra/scripts/security-check.sh
  17 PASS, 0 FAIL, 2 WARN (throttling skipped, TLS local only)
bash infra/scripts/security-check.sh --rate-limit
  18 PASS, 0 FAIL, 1 WARN; login throttling returned 429
bash infra/scripts/restore-drill.sh
  PASSED: checksums, 35 table counts, 2 attachment entries, API healthy, edge app-config
BACKUP_PASSPHRASE=... bash infra/scripts/backup.sh + restore-drill.sh
  PASSED
encrypted backup without passphrase
  FAIL: db.dump is encrypted. Set BACKUP_PASSPHRASE. (exit 1)
monitor with API stopped + ALERT_WEBHOOK_URL
  3 FAIL, alert posted; after restart: all passed, recovery alert posted
```

## 5. Next steps in Phase 10

1. Book the penetration test and fix its findings.
2. Deploy staging with the staging override and host TLS (`docs/runbooks/staging-deploy.md`).
3. Run `infra/scripts/staging-check.sh` against the staging HTTPS URL, then the restore drill and `infra/loadtest/read-load.js` / soak runs on staging (`docs/runbooks/performance-and-soak-test.md`).
4. Run the full hardening checklist (`docs/runbooks/server-hardening.md`), push the release tag so CI runs the image scan and SBOM, then the mobile device checks, the accessibility audit and the lawyer review.

## 6. Full local test pass (26 Dec 2026)

| Area | Command | Result |
|------|---------|--------|
| Backend | `./mvnw -B -ntp verify` (Docker available for Testcontainers) | BUILD SUCCESS: 130 tests, 0 failures, 0 errors, 0 skipped. Includes the 14-migration Flyway check and the 50,000-row import test. |
| Web | `npm run lint`, `npm run typecheck`, `npm test`, `npm run build` | Passed: lint clean, types clean, 44 tests in 13 files, production build OK. `npm run format:check` still reports pre-existing CRLF files in this Windows checkout; CI runs on LF. |
| Mobile | `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test` | Passed: format clean after formatting `lib` and `test`, analyze no issues, 22 tests passed. |
| E2E | `CLAMAV_NO_FRESHCLAMD=true bash infra/scripts/run-e2e.sh` | 9 of 9 Playwright journeys passed on a fresh Compose stack (2.5 minutes of test time), stack removed after. |

Mobile fixes in this pass:

- Follow-up and visit dialogs keep their text controllers in the screen State and dispose them with the screen. Disposing right after `showDialog` returned caused `TextEditingController was used after being disposed` while the exit animation still built.
- The help widget test scrolls to `Request account deletion` before it taps the button.
- The follow-up widget test now asserts the complete call for the overdue task that is shown after switching to the Overdue view.

E2E and Windows fixes in this pass:

- `.gitattributes` forces LF for `*.sh` and `infra/**`. The Windows checkout had CRLF in `infra/postgres/init/01-roles.sh`, so the database role setup failed in fresh containers and the API could not start.
- `CLAMAV_NO_FRESHCLAMD=true` lets the scanner start with the signatures in the image when the database download is slow.
- `run-e2e.sh` waits up to 15 minutes for the scanner; Playwright timeouts are 180 s per test and 30 s per expect for small machines.

## 7. Additional completion work (27 Dec 2026)

- Round-robin assignment (LEAD-09, P0-A5) implemented: `V15__round_robin_state.sql`, `LeadService.nextRoundRobinAssignee` and a new `LeadHttpTest` case. Targeted gates passed: 19 tests across `LeadHttpTest`, `FlywayMigrationTest`, `RowLevelSecurityTest` and `TenantIsolationTest` (15 migrations, schema phase 10, 29 RLS tables). Full local pass (27 Dec 2026): backend `./mvnw -B -ntp verify` passed (131 tests, 0 failures, 0 skipped); web lint, typecheck, 44 tests and build passed; mobile format check, analyze and 22 tests passed; E2E `CLAMAV_NO_FRESHCLAMD=true bash infra/scripts/run-e2e.sh` passed all 9 journeys on a fresh Compose stack with 15 migrations applied.
- Phase 6 follow-up (27 Dec 2026): mobile properties/attachments screens added; web property detail edit form added; E2E journey 5 (property CRUD and file upload/download/delete) added; nginx forwards `Host` and `X-Forwarded-Host` so signed download URLs keep non-default ports. Verification: web lint, typecheck, 44 tests and build passed; mobile format, analyze and 26 tests passed; E2E passed all 10 journeys on a fresh Compose stack (`10 passed (1.8m)`); `nginx -t` passed on all three configs; backend code was unchanged.
- Phase 6 report written (`docs/phase-6/PHASE_6_REPORT.md`).
- Phase 12 drafts prepared: `docs/phase-12/STORE_LISTING_AND_PRIVACY_ANSWERS.md` (listing text, Data Safety/App Privacy answers, reviewer demo account steps).
- Phase 13 runbook prepared: `docs/phase-13/CUSTOMER_ONBOARDING_AND_EXIT.md` (onboarding, acceptance, customer exit and operations log).
- CI/E2E fixes: journey 2 follow-up date moved 2 days ahead for the UTC/Asia/Kolkata mismatch; Playwright test/expect timeouts raised to 300 s / 60 s; Maven cache populated before the scheduled Trivy scan. The first CI E2E run after the round-robin commit exposed edge 429s on parallel page-load requests (`/sources`, `/lost-reasons`, `/properties`, `/users`); the API zone was raised to 100 r/s burst 200 (local/staging) and 300 r/s burst 600 (E2E), with strict auth limits unchanged. `nginx -t` passed for all three configs.
- Still blocked (needs a human): staging host/DNS/TLS, encrypted offsite backups, external monitoring and log pipeline, penetration test, accessibility audit, load/soak on staging, real mobile devices, store accounts and D2 name, lawyer review, pilot users, release tag and production deploy.
