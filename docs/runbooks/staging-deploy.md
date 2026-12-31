# Staging deploy and UAT runbook

Status: written 26 Dec 2026 for Phase 10/11. These steps need a real Linux host, a domain name and hosting access. They cannot be done from the development machine. Short copy-paste command list: `docs/runbooks/staging-server-setup.md`.

## 1. Before you start

- [ ] A domain name or subdomain for staging (for example `crm-staging.example.com`).
- [ ] A Linux host (Ubuntu 24.04 LTS or similar) with Docker Engine and Compose v2.
- [ ] DNS `A`/`AAAA` record for the staging host points to the server.
- [ ] Ports 80 and 443 open in the firewall; SSH (22) open only from the operator IP.
- [ ] A place to keep secrets (hosting secret store or an encrypted file outside Git).
- [ ] Full disk encryption on the host (LUKS or provider-encrypted disk) for the database volume.
- [ ] A backup passphrase and an encrypted offsite backup location (never the same disk).

## 2. Host preparation (one time)

Follow `docs/runbooks/server-hardening.md` section 3. Then:

```bash
# TLS terminator with automatic certificates (Caddy example)
sudo apt-get install -y caddy
sudo cp infra/tls/Caddyfile.example /etc/caddy/Caddyfile
sudo nano /etc/caddy/Caddyfile          # put the real staging domain
sudo systemctl enable --now caddy
sudo systemctl reload caddy
```

Caddy listens on 80 and 443, gets a certificate and proxies to `127.0.0.1:8080`. The staging nginx config trusts loopback/private proxy hops and reads `X-Forwarded-For`, while the example Caddyfile overwrites that header with `{remote_host}`; keep the web port bound to loopback so public clients cannot spoof it. Without this, every client shares the proxy IP for rate limits and audit/session records. Keep DNS-only (grey cloud) at Cloudflare so `{remote_host}` is the actual client.

## 3. Configure staging secrets

Copy `.env.example` to `.env.staging` on the server (never commit it) and set:

```dotenv
# Database (use real random values)
POSTGRES_PASSWORD=<random>
CRM_APP_DB_PASSWORD=<random>
CRM_PLATFORM_DB_PASSWORD=<random>

# Account email (SMTP provider). The prod profile refuses to start without MAIL_HOST and MAIL_FROM.
MAIL_HOST=smtp.example.com
MAIL_PORT=587
MAIL_USERNAME=
MAIL_PASSWORD=
MAIL_FROM=no-reply@crm-staging.example.com
MAIL_STARTTLS=true
MAIL_SSL=false

# Auth and file signing (openssl rand -base64 48)
AUTH_JWT_SECRET=<random>
FILES_SIGNING_KEY=<random>
# Refresh sessions idle longer than this must sign in again (minutes; 0 disables).
AUTH_REFRESH_IDLE_TIMEOUT_MINUTES=15
AUTH_COOKIE_SECURE=true

# Attachment encryption at rest: 32 random bytes, base64 (openssl rand -base64 32)
FILES_ENCRYPTION_KEY=<base64 32 bytes>
FILES_ALLOW_LEGACY_PLAINTEXT=false

# MFA secret key: 32 random bytes, base64 (openssl rand -base64 32)
MFA_ENCRYPTION_KEY=<base64 32 bytes>
MFA_ENCRYPTION_KEY_VERSION=1
MFA_ENCRYPTION_OLD_KEYS=

# Public staging URL and support details
STAGING_BASE_URL=https://crm-staging.example.com
APP_HELP_URL=https://crm-staging.example.com/help
APP_SUPPORT_CONTACT=support@example.com
WEB_PORT=8080
```

Check that `.env.staging` is ignored by Git and readable only by the deploy user (`chmod 600 .env.staging`). The API refuses to start with the local example secrets, a missing SMTP host/sender, or a non-HTTPS base URL in the `prod` profile. Keep `FILES_ENCRYPTION_KEY`, the SMTP password and the backup passphrase in the host secret store: without the key the encrypted attachment files cannot be read.

## 4. Start the stack

```bash
docker compose --env-file .env.staging -f infra/compose/docker-compose.yml \
  -f infra/compose/docker-compose.staging.yml up -d --build
```

This uses the `prod` logging profile, the staging edge with HSTS, and requires the real secrets above.

Create the first Admin (one time, from the runbook with the bootstrap profile). See `README.md` / `infra/scripts/run-e2e.sh` for the command shape:

```bash
docker compose --env-file .env.staging -f infra/compose/docker-compose.yml \
  -f infra/compose/docker-compose.staging.yml run --rm --no-deps api \
  --spring.profiles.active=bootstrap \
  --org-name="Staging Realty" --org-slug="staging-realty" \
  --admin-name="Staging Admin" --admin-email="admin@example.com" \
  --password-stdin
```

If the password is piped (not typed at a prompt), add `-T` to `docker compose run` so it does not wait for a terminal.

## 5. Post-deploy checks

```bash
bash infra/scripts/staging-check.sh https://crm-staging.example.com
```

This checks HTTPS health, API through the edge, actuator 404, HSTS and security headers, no version banner, HTTP to HTTPS redirect and certificate expiry.

Then verify email delivery (invite a test user or use Forgot password on a test account and check the inbox), install the sample `infra/systemd/crm-backup.*` and `crm-monitor.*` timers (`docs/runbooks/backup-and-restore.md`), and run:

```bash
# Container health and resource use
docker compose --env-file .env.staging \
  -f infra/compose/docker-compose.yml -f infra/compose/docker-compose.staging.yml ps

# Backup and restore drill against staging (record the restore time)
bash infra/scripts/backup.sh
bash infra/scripts/restore-drill.sh
```

Run the Playwright journeys against staging with a fresh staging database only, not production:

```bash
E2E_BASE_URL=https://crm-staging.example.com bash infra/scripts/run-e2e.sh
```

## 6. UAT and beta

- [ ] Give pilot agents and managers accounts with fictional sample data.
- [ ] Run the UAT script: sign in, add and find a lead, log a contact, schedule a follow-up and visit, import a small CSV, export CSV, use bulk actions, merge a duplicate, check reports, raise and complete a privacy request, check settings and help.
- [ ] Collect issues in one list with severity (S1/S2/S3) and owner.
- [ ] Fix S1/S2 before wider beta; record S3 in the backlog.
- [ ] Invite the pilot business to the Android closed test and iOS TestFlight builds.
- [ ] Keep a two-week pilot log: crashes, S1/S2 incidents, restore drill result, crash-free session rate (target 99.5% or higher).

## 7. What still needs a human

- Server provisioning, DNS, TLS certificate, offsite backup target and uptime monitor.
- Independent penetration test and accessibility audit.
- Mobile release builds and store accounts.
- Real production secrets and rotation record.
