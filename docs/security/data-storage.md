# Data storage and protection plan

Status: 29 December 2026. This page describes where each kind of data lives, how it is protected,
and how long it is kept. Staging and production servers are **not provisioned yet**; until they are,
all data is on the development machine only (`crm-local` Docker volumes).

## 1. Where data is stored

| Data | Where it lives | How it is protected | How long it is kept |
|---|---|---|---|
| Leads, users, properties, tasks, reports, settings, audit trail, privacy requests | PostgreSQL database, private Docker volume `db-data` (server disk) | Server-side authorisation + PostgreSQL row-level security; least-privilege logins (`crm_app` runtime, `crm_owner` migrations); database not reachable from the internet; host full-disk encryption (LUKS or provider-encrypted disk) | Leads: organisation setting, default 36 months after lost/archived; audit: at least 12 months |
| Uploaded attachments (documents, photos, property files, logos) | Private volume `files-data`, path `/data/files/<organisation>/<attachment>` | AES-256-GCM encryption at rest with `FILES_ENCRYPTION_KEY` (separate from the database); virus scan before release; image metadata removed; never under the web root; short-lived signed links (15 minutes, single purpose); `Cache-Control: no-store` | Deleted with the parent lead/property or erasure; removed from disk on delete |
| CSV exports | Same private encrypted volume, key `<organisation>/exports/<job>.csv` | Encrypted at rest; signed link valid 15 minutes; browser gets `Cache-Control: no-store` | File deleted and job marked `EXPIRED` 7 days after it is made (`EXPORT_RETENTION_DAYS`) |
| Import source CSV | Same private encrypted volume, key `<organisation>/imports/<job>/source.csv` | Encrypted at rest; Admin only | Deleted right after the import job completes or fails; a daily job removes leftovers |
| Import error CSV and row errors | Attachment row + private encrypted volume | Admin only | Deleted 30 days after the import (`IMPORT_ERROR_RETENTION_DAYS`) |
| MFA secrets, password hashes, refresh tokens, reset/invite tokens | PostgreSQL | MFA secrets encrypted with AES-GCM (`MFA_ENCRYPTION_KEY`, key versioning supported); passwords are Argon2id hashes; random tokens are stored only as SHA-256 hashes | Rotated/deleted per session and token expiry |
| Logs (API, nginx, Caddy) | Local files / host log output, shipped to the log service on staging | No query strings, so signed link `signature` is never logged; API logs have no tokens or contacts | Security logs at least 12 months; application logs 30 days |
| Backups | Encrypted files under `backups/` and the offsite copy | AES-256 with a passphrase kept outside the server; checksums; restore drill verified | 7 daily + 4 weekly offsite (target) |
| Web dashboard | Browser | Access token in memory only; refresh token in HttpOnly + Secure + SameSite=Strict cookie limited to `/api/v1/auth`; CSRF token bound to the refresh token; strict CSP; no third-party scripts | Refresh session ends after 15 minutes idle or 30 days maximum; access token 10 minutes; web signs out after 15 minutes without activity |
| Mobile app | Phone | Access and refresh tokens in platform secure storage (Android Keystore / iOS Keychain); no local lead database or file cache; Android backup and device transfer disabled; screenshots, screen recording and app-switcher preview blocked (`FLAG_SECURE`); HTTPS only in release (`network_security_config`, `API_BASE_URL` must be `https://`) | Tokens removed on sign-out, revocation, or after 15 minutes in the background |

## 2. Production server plan

- One small Linux host (4 vCPU / 8 GB RAM is enough to start) in the chosen region. For Indian
  customer data, choose an India region (for example AWS `ap-south-1` Mumbai or an Indian VPS
  provider) and record it in the privacy policy and DPA.
- Full-disk encryption on the host. The database and attachment volumes sit on this encrypted disk.
- Firewall: only 22 from the operator IP, 80 and 443. Database, storage, ClamAV and API ports stay
  on the private Docker network; only nginx listens on loopback `127.0.0.1:8080`, and Caddy on the host
  terminates TLS.
- Caddy gets and renews Let's Encrypt certificates; HTTP redirects to HTTPS; HSTS is on.
- Secrets (database passwords, `AUTH_JWT_SECRET`, `FILES_SIGNING_KEY`, `FILES_ENCRYPTION_KEY`,
  `MFA_ENCRYPTION_KEY`, backup passphrase) are random values in a host secret store, never in Git.
  The API refuses to start with local example secrets in the `prod` profile.
- Backups: daily encrypted database dump, attachment volume and manifest, copied offsite with a
  passphrase stored apart from the backup. Run a restore drill on staging and record the time.
- The `storage` (SeaweedFS) service in Compose is not used by the API. It is disabled by default
  behind the opt-in `storage` Compose profile and does not run in local, staging or production stacks.
- Account email (invitation and password reset links) is sent through the SMTP provider configured
  with `MAIL_HOST`, `MAIL_FROM` and `MAIL_USERNAME`/`MAIL_PASSWORD`. Add that provider to the
  sub-processor list; the production profile refuses to start without a mail host and sender address.

## 3. What is not covered yet

- Production data location is not live: it needs a server, domain and disk-encryption setup.
- The database itself relies on full-disk encryption and access controls; individual columns are
  not encrypted in the database because the app filters and searches on them. If the host disk is
  stolen without the encryption key, the database is unreadable.
- Application-level encryption of the database (for example `pgcrypto`) is not used in v1; do not
  add it without a design review because indexes and search would change.
- Offsite backup automation, log shipping and alerting need the staging host.
- An independent penetration test is still needed before the first paying customer.
