# Phase 11: Staging, UAT and beta

Status: ready for a human with hosting access. The code-side staging configuration is written; the deployment, UAT and beta steps need real accounts, devices and people.

## What is ready in the repository

- `infra/compose/docker-compose.staging.yml`: staging Compose override (production logging profile, HTTPS cookie flag, required real secrets, staging edge).
- `infra/nginx/staging-web.conf`: staging edge with HSTS and the same security headers and limits as local.
- `infra/tls/Caddyfile.example`: host-level TLS terminator with automatic certificates.
- `infra/scripts/staging-check.sh`: post-deploy HTTPS/header/actuator/certificate check.
- `infra/loadtest/read-load.js`: bounded read load test for staging.
- `infra/loadtest/load-soak.mjs`, `infra/scripts/run-load-soak.sh` and `docs/phase-11/LOAD_SOAK_REPORT.md`: small local load and soak check on a fresh isolated stack (passed 28 Dec 2026, 0 errors). The staging run with 200,000 leads and a 24 to 72 hour soak is still open.
- `docs/runbooks/staging-server-setup.md`: short copy-paste command list for host hardening, Caddy TLS, `.env.staging` and the first Admin bootstrap, with the list of details to collect from the owner.
- `docs/runbooks/staging-deploy.md`: step-by-step deploy, check, UAT and beta runbook.
- `docs/runbooks/performance-and-soak-test.md`: performance and soak procedure.

## Checklist

### Staging
- [ ] Provision the host and DNS (`docs/runbooks/server-hardening.md`).
- [ ] Install the TLS terminator and confirm HTTPS with an automatic certificate.
- [ ] Create `.env.staging` with real secrets and start the stack with the staging override.
- [ ] Bootstrap the first Admin; sign in and enrol MFA.
- [ ] `bash infra/scripts/staging-check.sh https://<staging-host>` passes with 0 FAIL.
- [ ] Backup, restore drill and monitor pass on staging; record restore time.
- [ ] Schedule offsite encrypted backups and an external uptime monitor.

### UAT
- [ ] Create fictional pilot data (sources, stages, sample leads, a property).
- [ ] Agents and managers complete the UAT script in `staging-deploy.md` section 6.
- [ ] Issues logged with severity and owner; all S1/S2 fixed and retested.
- [ ] Accessibility check (keyboard, contrast, screen reader) recorded.
- [ ] Privacy notice, DPA and sub-processor list sent for lawyer review.

### Beta
- [ ] Android closed test and iOS TestFlight builds from signed pipelines.
- [ ] Pilot business uses the system for two weeks with fictional or consented data.
- [ ] Two weeks with no S1/S2 incidents.
- [ ] Crash-free sessions 99.5% or higher.
- [ ] Restore drill passed on staging during the beta window.

## Exit rule

All boxes above are ticked and the Phase 11 report records dates, people and evidence. Then Phase 12 release work can start.

## What cannot be done from the development machine

Hosting, DNS, TLS, store accounts, real devices, real pilot users, lawyer review, penetration test and accessibility audit.
