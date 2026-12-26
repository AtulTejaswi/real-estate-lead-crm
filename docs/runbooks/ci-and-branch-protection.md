# CI and branch protection

Phase 1 deliverable: repository, branch protection and CI for all three apps, scanners, licence check and SBOM. This runbook lists the jobs, the required branch-protection settings, and how to run each gate locally.

## 1. CI workflow (`.github/workflows/ci.yml`)

Triggers: pull requests to any branch, pushes to `main`, and release tags `v*`. On a release tag only `security` and `release` run; the other jobs skip tags because the tagged commit already passed them on `main`. Permissions: `contents: read` only. Concurrency cancels older runs on the same ref.

| Job | Runner | What it runs | Gate |
|---|---|---|---|
| `backend` | ubuntu-latest, Temurin 25 | `cd backend && ./mvnw -B -ntp verify` (Spotless check, Error Prone with `-Werror`, tests, jar). Docker is available on the runner, so `FlywayMigrationTest` and `RowLevelSecurityTest` run against PostgreSQL 18 with the real database logins | Fails on any format, compiler, test, migration or RLS error |
| `web` | ubuntu-latest, Node 26.15.1 | `npm ci`, then `format:check`, `lint`, `typecheck`, `test`, `build` | Fails on any error |
| `mobile` | ubuntu-latest, Flutter 3.50.4 | `flutter pub get`, `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test` | Fails on any error or analyzer finding |
| `generated` | ubuntu-latest, Python 3.12, Java 25, Node 26, Flutter 3.50.4 | `python design/generate_tokens.py --check`; `python infra/scripts/validate_openapi.py`; regenerate web client (`npm run generate:api`) and Dart client (`mobile/tool/generate_api.sh`), then `git diff --exit-code` on generated folders | Fails if tokens, OpenAPI or a generated client is out of date or invalid |
| `security` | ubuntu-latest, Temurin 25, Node 26 | Runs on every trigger, including release tags. gitleaks 8.30.1 (planted-secret test + repository history), `python infra/scripts/check-licences.py`, OSV-Scanner 2.8.1 (all lockfiles), `./mvnw dependency:resolve` in `backend` to fill the local Maven cache (Trivy reads it instead of fetching POMs from Maven Central, which rate-limits shared runner IPs), Trivy 0.77.0 (vuln/secret/misconfig, fails on CRITICAL/HIGH), CycloneDX source SBOM uploaded as artifact `sbom-cyclonedx` | Fails on a leaked secret, a planted secret that gitleaks misses, forbidden/unclear licence, or a CRITICAL/HIGH finding |
| `release` | ubuntu-latest, Docker, Trivy 0.77.0 | Runs only on `v*` tags. Builds the `api` and `web` images from the tag, scans both images with Trivy (`vuln,secret`, fails on CRITICAL/HIGH), writes image IDs and image CycloneDX SBOMs, and uploads them as artifact `release-sbom-<tag>` | Fails on a CRITICAL/HIGH finding in either image; the SBOMs and image IDs are the supply-chain evidence for the release |

Pinned scanner versions: gitleaks 8.30.1 (MIT), OSV-Scanner 2.8.1 (Apache-2.0), Trivy 0.77.0 (Apache-2.0). Each download in the security and release jobs is checked with a pinned SHA-256 hash before use. Bump version and hash together in the workflow when updating. Each job has a timeout (10 to 45 minutes).

## 2. Branch protection for `main` (GitHub, owner action after pushing the repo)

The repository is published as a private GitHub repository: https://github.com/AtulTejaswi/real-estate-lead-crm (branch `main`).

Branch protection for `main` is **not enabled yet**. GitHub returned HTTP 403 on 22 Dec 2026: "Upgrade to GitHub Pro or make this repository public to enable this feature." The GitHub Free plan does not offer branch protection on private repositories. Choose one of these before the team grows: upgrade the account to GitHub Pro, move the repository to an organisation plan that includes protection, or make the repository public. Then:

1. Settings → Branches → add a branch protection rule (or ruleset) for `main`.
2. Require a pull request before merging; require at least 1 approval; dismiss stale approvals on new commits.
3. Require status checks to pass: select `backend`, `web`, `mobile`, `generated`, `security` (they appear after the first run), and require branches to be up to date.
4. Require conversation resolution before merging.
5. Block force pushes and deletions of `main`.
6. Do not allow bypassing the above settings for administrators in production; allow it only for the owner while the team has one developer.
7. (Recommended) Require linear history and signed commits.

No secrets are stored in the repository or in the workflow. Deployment secrets (Phase 10) go in GitHub Environments with required reviewers.

## 3. Run the gates locally

Prerequisites match `README.md` (Java 25, Node 26.15.1, Flutter 3.50.4, Python 3.12 with PyYAML, Docker).

```bash
# Backend (format check + Error Prone + tests + jar; migration test needs Docker)
cd backend && ./mvnw -B -ntp verify          # Windows: mvnw.cmd -B -ntp verify

# Web
cd web && npm ci && npm run format:check && npm run lint && npm run typecheck && npm test && npm run build

# Mobile
cd mobile && flutter pub get && dart format --output=none --set-exit-if-changed lib test && flutter analyze && flutter test

# Contracts, tokens, generated clients
python design/generate_tokens.py --check
python infra/scripts/validate_openapi.py
(cd web && npm run generate:api) && git diff --exit-code -- web/src/api/generated
bash mobile/tool/generate_api.sh && git diff --exit-code -- mobile/packages/crm_api
```

### Secret scan and the planted-secret test

Install gitleaks 8.30.1 (release binary) and run:

```bash
bash infra/scripts/check-planted-secret.sh
```

The script generates a fake GitHub token at run time in a temporary folder and fails if gitleaks does not detect it. It then scans the repository git history (ignored folders such as `node_modules` are skipped) and fails if any secret is found. Set `GITLEAKS_BIN` to use a binary outside `PATH`.

### Licence check

```bash
python infra/scripts/check-licences.py
```

Needs `web/node_modules` (`npm ci` first). Allowed: MIT, Apache-2.0, BSD, ISC, PostgreSQL and similar. Review list (reported, must be in `docs/requirements/dependency-register.md`): MPL, LGPL, EPL, CC-BY. Fails on AGPL/GPL/SSPL/BUSL/Commons Clause/UNLICENSED and on unknown or missing licences.

### OSV-Scanner, Trivy and SBOM (Linux or macOS; use the same versions as CI)

```bash
curl -sSfL -o /tmp/osv-scanner https://github.com/google/osv-scanner/releases/download/v2.8.1/osv-scanner_linux_amd64
chmod +x /tmp/osv-scanner && /tmp/osv-scanner scan source --recursive . --format table

curl -sSfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /tmp/trivy-bin v0.77.0
/tmp/trivy-bin/trivy fs --exit-code 1 --severity CRITICAL,HIGH --scanners vuln,secret,misconfig --skip-dirs web/node_modules --skip-dirs '**/.dart_tool' .
/tmp/trivy-bin/trivy fs --format cyclonedx --output sbom.cdx.json --scanners license --skip-dirs web/node_modules --skip-dirs '**/.dart_tool' .
```

### Release tag image scan and SBOM (same steps as the `release` job)

```bash
TAG="v1.0.0"   # the release tag
docker build --pull -t "crm-release-api:${TAG}" backend
docker build --pull -t "crm-release-web:${TAG}" web
/tmp/trivy-bin/trivy image --exit-code 1 --severity CRITICAL,HIGH --scanners vuln,secret "crm-release-api:${TAG}"
/tmp/trivy-bin/trivy image --exit-code 1 --severity CRITICAL,HIGH --scanners vuln,secret "crm-release-web:${TAG}"
/tmp/trivy-bin/trivy image --format cyclonedx --output api.cdx.json "crm-release-api:${TAG}"
/tmp/trivy-bin/trivy image --format cyclonedx --output web.cdx.json "crm-release-web:${TAG}"
```

## 4. Status and limits

- The workflow ran on GitHub for the first time on 22 Dec 2026 (commit `1af420c`). Four jobs passed; `security` failed at the Trivy step: Trivy tried to fetch Maven POMs from Maven Central and got HTTP 429 from the shared runner IP. Fixed in commit `5f2ad3a`: the `security` job now sets up Temurin 25 and runs `./mvnw -B -ntp dependency:resolve` in `backend` before Trivy, so Trivy reads the local Maven cache. The full run on `5f2ad3a` passed all five jobs (`backend`, `web`, `mobile`, `generated`, `security`; run 51148203847). Before that, local verification (22 Dec 2026) covered backend, web and mobile checks, tokens/OpenAPI checks, client regeneration idempotence, the licence script, the secret-scan script (including the planted-secret test), OSV-Scanner, Trivy fs (vuln/secret/misconfig) and CycloneDX SBOM generation. Fixed after local scans: README gitleaks false positive (reworded), dev-only npm advisories (overrides for cross-spawn 7.1.1, js-yaml 4.3.2, semver 7.8.6), Trivy DS-0002 on `web/Dockerfile` (`USER 101`). See `docs/phase-1/PHASE_1_REPORT.md`.
- On 23 Dec 2026 Docker Desktop was started and the stack was verified end to end: `docker compose --env-file .env -f infra/compose/docker-compose.yml config`, image builds for web and api, `up -d`, health checks, Flyway `V1__baseline.sql` applied at API startup, `nginx -t`, edge HTTP checks (SPA, security headers, `/actuator` blocked, `/api` proxy with Problem Details, 429 rate limit) and `FlywayMigrationTest` (1 run, 0 skipped; full backend `verify`: 11 tests, 0 skipped). Compose needs `--env-file .env` from the repo root. Details and fixes: `docs/phase-1/PHASE_1_REPORT.md` section 7.
- The `security` job runs `osv-scanner scan source --recursive . --format table`, `trivy fs --exit-code 1 --severity CRITICAL,HIGH --scanners vuln,secret,misconfig ...` and `trivy fs --format cyclonedx --output sbom.cdx.json --scanners license ...`; these exact commands were run locally on Windows with the pinned versions (the SBOM is written to the path given by `--output`).
- Phase 2 slice S0 (23 Dec 2026) added migrations V2 to V5, the database logins (`crm_owner` migration/owner login, `crm_app` runtime login, `crm_platform` reserved for Phase 3, PLAT-01) and the row-level security harness. `./mvnw -B -ntp verify` passed locally with 20 tests, 0 skipped, including `FlywayMigrationTest` (1) and `RowLevelSecurityTest` (9) on Testcontainers PostgreSQL 18. Details: `docs/phase-2/PHASE_2_PROGRESS.md`.
- Phase 2 slice S1 (23 Dec 2026) added the first-admin command, audit writer, password policy/hasher and UUIDv7 helper with `spring-security-crypto` and `bcprov-jdk18on`. Local `./mvnw -B -ntp verify`: 48 tests, 0 skipped; the built jar was run against a throwaway PostgreSQL 18 container (first run exit 0, second run exit 1). Details: `docs/phase-2/PHASE_2_PROGRESS.md` section 5.
- iOS and Android release builds need macOS/Xcode and the Android SDK; they belong to the release phases (Phase 10/12). CI in Phase 1 runs analyzer and widget tests only.
- Release-tag supply chain (26 Dec 2026): the `release` job was added to `.github/workflows/ci.yml` for `v*` tags. It builds the `api` and `web` images, scans both images with Trivy 0.77.0 (fails on CRITICAL/HIGH), and uploads image CycloneDX SBOMs plus image IDs as `release-sbom-<tag>`. The `security` job now also runs on tags, so gitleaks, the licence check, OSV-Scanner, Trivy fs and the source SBOM run on the tag too. The workflow YAML and its shell steps were checked locally; the job itself has not run on a tag yet (no release tag exists).
- Update this file and the workflow together when a gate is added or a scanner version changes.
