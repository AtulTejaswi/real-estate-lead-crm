# Server hardening checklist (staging and production)

Status: written 26 Dec 2026 for Phase 10. Local checks are done by `infra/scripts/security-check.sh`; the items below need a real server, a human operator and (for TLS and network) a hosting provider.

## 1. Already true in the local stack (verified by `infra/scripts/security-check.sh`)

- Security headers on the web edge: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Permissions-Policy`, and a strict `Content-Security-Policy`.
- `/actuator/*` returns 404 through the edge; health is internal only.
- Only the web edge publishes a port, and only on `127.0.0.1` (local). db, storage, clamav and api are on the private network.
- api runs as uid 10001 and web as uid 101 (not root).
- Compose images use fixed version tags (`postgres:18`, `chrislusf/seaweedfs:4.59`, `clamav/clamav:1.5.5`).
- `.env` files are ignored by git; `.env.example` has fake placeholder values only.
- API logs checked for tokens, password fields and email addresses: clean in local verification.
- Login throttling at the edge: repeated bad logins get 429 (`--rate-limit` probe).

## 2. TLS at the edge (staging and production)

The local nginx config is HTTP only. For a real host, add to the nginx edge:
- `listen 443 ssl http2;` with a certificate from Let's Encrypt or the hosting provider.
- `listen 80;` that redirects every request to HTTPS (`return 301 https://$host$request_uri;`).
- `Strict-Transport-Security "max-age=31536000; includeSubDomains" always;` (start with a short max-age and raise it after checks).
- `ssl_protocols TLSv1.2 TLSv1.3;` and the Mozilla intermediate cipher list.
- Automatic certificate renewal (certbot timer or managed certificate) and an expiry alert.
- Set `AUTH_COOKIE_SECURE=true` (already the default) and serve only HTTPS.

After this is live, repeat `security-check.sh` against HTTPS and record the header output. Remove the `TLS and HSTS` WARN locally only for staging evidence.

## 3. Real server checklist (human)

- [ ] Linux host with automatic security updates enabled (`unattended-upgrades` / equivalent).
- [ ] SSH keys only: disable password sign-in, disable root login, allow only the operator key.
- [ ] Firewall allows only 22 (from known IPs), 80 and 443. Database and storage ports are never public.
- [ ] Full disk encryption for database, file storage and backups (attachment files also use app-level AES-256-GCM with `FILES_ENCRYPTION_KEY`; keep the key in the host secret store).
- [ ] Docker daemon not exposed on TCP; Compose run by a non-root deploy user in the `docker` group.
- [ ] Images pulled by digest or fixed tag, rebuilt and redeployed each release; old images pruned.
- [ ] Timezone and clock sync enabled (UTC) for logs and the retention job.
- [ ] Daily backups copied offsite and encrypted; restore drill done on staging and timed.
- [ ] Reverse proxy/TLS renewal logs checked; certificate expires in more than 30 days.
- [ ] Server timezone and NTP used; `RETENTION_CRON` runs in UTC.
- [ ] Real secrets generated (not the `.env.example` values), stored in the hosting secret store, rotated per `docs/runbooks/key-rotation.md`.
- [ ] Trivy/OSV scans and SBOM run in CI for the release tag; container image scan on the built API and web images. Ready in CI: pushing a `v*` tag runs the `security` job (source scans and source SBOM) and the `release` job (builds both images, scans them with Trivy, uploads image SBOMs as `release-sbom-<tag>`). Tick this box after the first real release-tag run.
- [ ] Production profile active (`SPRING_PROFILES_ACTIVE=prod`) with JSON logs shipped to the log service; local DEBUG profile never used.
- [ ] Seed/bootstrap code refused in production; only fictional data in development and staging.
- [ ] Rate limits reviewed for the real IP setup (single client IP vs behind a load balancer; `X-Forwarded-For` trusted only from the proxy). All nginx configs trust loopback/private proxy hops, resolve the real client IP, overwrite `X-Forwarded-For` with `$remote_addr`, and preserve `X-Forwarded-Proto`; keep the web port loopback-only and Caddy's forwarding headers intact.

## 4. Mobile app (needs a device and signing keys)

- [x] Tokens cleared on sign-out (server refresh token revoked, secure storage deleted).
- [x] Android backup and device transfer disabled; screenshots and recent-apps preview blocked (`FLAG_SECURE`).
- [x] Release builds never use the debug key; `android/key.properties` is required for signing. Release API URL must be HTTPS.
- [ ] Signed release builds, obfuscation, no secrets in the package, checked on a real build and device.
- [ ] TalkBack and VoiceOver check on a real device.

## 5. Accessibility, performance and penetration test (outside tester or human)

- [ ] Independent penetration test before the first paying customer; fix and retest all critical/high findings.
- [ ] Accessibility audit of web against WCAG 2.2 AA (keyboard, contrast, screen reader) and mobile equivalent.
- [ ] Load/performance run on staging against targets; record results.
- [ ] Soak run (24-72 hours) to check memory and connection leaks.

## 6. Local security check

```bash
bash infra/scripts/security-check.sh             # headers, ports, non-root, pinned images, logs, git
bash infra/scripts/security-check.sh --rate-limit # also probes login throttling (pauses local logins ~1 min)
```

Exit code 0 means no failures. WARN lines are expected locally for TLS/HSTS and for the skipped throttling probe.
