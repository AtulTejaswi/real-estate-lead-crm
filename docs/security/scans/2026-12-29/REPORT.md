# Local automated security scans - 29 December 2026

Status: local scan evidence. This is not a compliance claim. The staging and production hosts
and their TLS setup are not covered by these scans.

## 1. Scope

- Source: working tree for commit `e6b52f2` on `main` (29 December 2026 security changes), with the nginx header simplification applied after review.
- Built images from the working tree: `crm-scan-api:2026-12-29`
  (`sha256:5aec73dd0491da58debe030ef92b267d0b4ff3d4d4ac445bd398e6f890b79479`) and
  `crm-scan-web:2026-12-29` (`sha256:5df94a97852c499de7a667206a7a1675b743addb20334a5bc28596d5ee148135`).
- Fresh isolated Compose project `crm-scan` on `127.0.0.1:18096` with new volumes and the
  `e2e-web.conf` edge config. The local `crm-local` stack was not changed. The `crm-scan`
  stack and its volumes were removed after the scans.
- Follow-up edge check (29 December 2026, after the idle-session and session-management
  changes): fresh isolated Compose project `crm-scan-rl` on `127.0.0.1:18097`, built from
  the current working tree with new volumes, run with `--rate-limit`. The local `crm-local`
  stack was not changed. The `crm-scan-rl` stack and its volumes were removed after the run.

## 2. Tools

| Tool | Version | Image digest |
|---|---|---|
| Trivy | 0.77.0 | `aquasec/trivy@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36` |
| OSV-Scanner | 2.8.1 | `ghcr.io/google/osv-scanner@sha256:d643fe87a1690564aad3675d994a2b602b03ac8284f54ee832b2222d0c0c2612` |
| OWASP ZAP (baseline) | 2.17.1 | `ghcr.io/zaproxy/zaproxy@sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c` |

The vulnerability databases were downloaded during the scan on 29 December 2026.

## 3. Commands

Run from the repository root with Docker:

```bash
# Dependency scan on all lockfiles
docker run --rm -v "$PWD:/repo" -w /repo ghcr.io/google/osv-scanner:v2.8.1 \
  scan source --recursive . --format table

# Filesystem scan (CRITICAL/HIGH gate, same flags as CI)
docker run --rm -v "$PWD:/repo" -v "$HOME/.m2:/root/.m2:ro" \
  -v trivy-cache:/root/.cache/trivy -w /repo aquasec/trivy:0.77.0 \
  fs --no-progress --timeout 15m --exit-code 1 --severity CRITICAL,HIGH \
  --scanners vuln,secret,misconfig --skip-dirs web/node_modules \
  --skip-dirs '**/.dart_tool' .

# Image scans (CRITICAL/HIGH gate, same flags as CI release job)
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  -v trivy-cache:/root/.cache/trivy aquasec/trivy:0.77.0 \
  image --no-progress --timeout 15m --exit-code 1 --severity CRITICAL,HIGH \
  --scanners vuln,secret crm-scan-api:2026-12-29
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  -v trivy-cache:/root/.cache/trivy aquasec/trivy:0.77.0 \
  image --no-progress --timeout 15m --exit-code 1 --severity CRITICAL,HIGH \
  --scanners vuln,secret crm-scan-web:2026-12-29

# ZAP baseline against the fresh stack (the nginx cleanup changed only mounted configs and
# docs, so the api and web images above still match the scanned source)
docker run --rm --add-host=host.docker.internal:host-gateway \
  -v "$PWD/docs/security/scans/2026-12-29:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
  -t http://host.docker.internal:18096 -m 5 -J zap-baseline.json

# Edge checks against the fresh stack
COMPOSE_PROJECT=crm-scan ENV_FILE=/tmp/crm-scan.env WEB_PORT=18096 \
  bash infra/scripts/security-check.sh

# Follow-up edge check with the login rate-limit probe on a fresh stack
COMPOSE_PROJECT=crm-scan-rl ENV_FILE=/tmp/crm-scan-rl.env WEB_PORT=18097 \
  bash infra/scripts/security-check.sh --rate-limit
```

## 4. Results

### 4.1 OSV-Scanner (dependency scan)

Raw output: `osv-scanner.txt`.

- Scanned 3 lockfiles: `backend/pom.xml` (18 packages), `mobile/pubspec.lock` (101 packages),
  `web/package-lock.json` (342 packages).
- Result: **No issues found**. Exit code 0.

### 4.2 Trivy filesystem scan

Raw output: `trivy-fs.txt`.

- Targets: `backend/pom.xml`, `mobile/pubspec.lock`,
  `mobile/packages/crm_api/pubspec.lock`, `web/package-lock.json`, `backend/Dockerfile`,
  `web/Dockerfile`.
- Result: **0 vulnerabilities, 0 secrets, 0 misconfigurations**. Exit code 0.

### 4.3 Trivy image scans

Raw output: `trivy-image-api.txt`, `trivy-image-web.txt`.

| Image | Base | OS packages | Language artifact | CRITICAL/HIGH findings | Secrets | Exit code |
|---|---|---|---|---|---|---|
| `crm-scan-api:2026-12-29` | Ubuntu 24.04 | 108 | `app/app.jar` | 0 | none | 0 |
| `crm-scan-web:2026-12-29` | Alpine 3.24.2 | 71 | none | 0 | none | 0 |

The gate fails on CRITICAL/HIGH only, so lower severities were not listed.

### 4.4 OWASP ZAP baseline

Raw files:

- Before fix: `zap-baseline-before-fix.json`, `zap-baseline-output-before-fix.txt`.
- After fix: `zap-baseline.json`, `zap-baseline-output.txt`.

Run 1 (before fix): **0 FAIL, 6 WARN, 62 PASS** (exit 2 because warnings were present).

| Rule | Finding | Root cause | Fix |
|---|---|---|---|
| 10021 | `X-Content-Type-Options` missing on `/assets/*.css` and `/assets/*.js` | Nginx `add_header` in a `location` block replaces all server-level `add_header` lines | Remove the location-level `add_header` in `/assets/` so the server-level headers inherit (all four configs) |
| 10063 | `Permissions-Policy` missing on `/assets/*.js` | Same nginx header inheritance rule | Same fix |
| 90004 | `Cross-Origin-Resource-Policy` missing on `/assets/*.css` and `/assets/*.js` | Same nginx header inheritance rule | Same fix |
| 90004 | `Cross-Origin-Embedder-Policy` missing on `/`, `/robots.txt`, `/sitemap.xml` | Header was not set | Add `Cross-Origin-Embedder-Policy "require-corp"` at server level in all four configs |
| 10049 | Storable and Cacheable Content on `/` and CSS | `/` returned a cacheable SPA shell; assets are cached for 1 year | Set `expires -1` on the SPA `location /` (`Cache-Control: no-cache`); hashed assets keep `expires 1y` (see accepted items below) |
| 10027 | Suspicious comment in the JS bundle | ZAP pattern `\bQUERY\b` matched a React Router documentation URL inside a bundled dependency comment; no sensitive data | Accepted false positive; no change |
| 10109 | Modern Web Application | Informational rule for single-page apps | Accepted; no change |

Fixes were verified with:

- `nginx -t` on `local-web.conf`, `staging-web.conf`, `e2e-web.conf` and `loadtest-web.conf`:
  all pass.
- Response header check on the fresh stack: `/` has `Cache-Control: no-cache`; the JS asset
  inherits `X-Content-Type-Options`, `Permissions-Policy`, `Cross-Origin-Embedder-Policy:
  require-corp`, `Cross-Origin-Resource-Policy: same-origin` and `Content-Security-Policy`,
  with one `Cache-Control: max-age=31536000`.
- `infra/scripts/security-check.sh` on the fresh stack: **24 PASS, 0 FAIL**, 2 warnings
  (rate-limit probe skipped; TLS/HSTS needs staging). Raw output:
  `security-check-after-fix.txt`.
- Follow-up `infra/scripts/security-check.sh --rate-limit` on the fresh `crm-scan-rl`
  stack (built from the current working tree): **25 PASS, 0 FAIL, 1 warning**. The login
  throttling probe got HTTP 429 from the edge after repeated bad logins. The only warning
  is TLS/HSTS: the local edge is HTTP only and TLS checks need staging. Raw output:
  `security-check-rate-limit.txt`.

Run 2 (after fix): **0 FAIL, 3 WARN, 65 PASS** (exit 2 because informational warnings were
present). All remaining alerts are informational (risk code 0).

| Rule | Finding | Decision |
|---|---|---|
| 10027 | Suspicious comment in the JS bundle | Accepted false positive (React Router URL in a bundled dependency comment) |
| 10109 | Modern Web Application | Accepted; informational only |
| 10049 | Storable and Cacheable / Storable but Non-Cacheable content on the public SPA shell, `/robots.txt`, `/sitemap.xml`, icons, manifest, CSS and JS | Accepted: these are public static files and contain no user data; hashed assets are cached for 1 year with `expires 1y` and the shell revalidates with `no-cache` |

## 5. Not covered yet

- ZAP baseline is an unauthenticated passive scan of the public web edge (6 URLs). It did not
  sign in, crawl authenticated pages, upload files or call API data routes. Authenticated
  DAST, API fuzzing (Schemathesis) and mobile testing remain open.
- The local stack is plain HTTP. TLS, HSTS, certificate renewal and host firewall checks still
  need the staging host.
- The Trivy image gate covers CRITICAL/HIGH only. Trivy filesystem scan suppresses npm
  development dependencies by default; the OSV lockfile scan includes all packages.
- No mobile build artifacts were scanned because Flutter and the Android SDK are not installed
  on this PC.
- Rerun these scans before release and on schedule. The vulnerability databases change daily.
