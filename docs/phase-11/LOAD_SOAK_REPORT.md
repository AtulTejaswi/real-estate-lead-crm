# Local load and soak check report

Date: 28 December 2026. Scope: a small local check of the main API endpoints on a fresh Compose
stack. Raw result: `docs/phase-11/load-soak-local-2026-12-28.json`.

This run was repeated after integrating with remote `main` (`a5de34b`, 15 migrations). The numbers
below are from that second run; the first run on 28 December also passed (1,622 + 2,554 requests,
0 errors, p95 reads 29 ms and writes 44 ms at peak).

This is a **small local check only**. It is not the staging load/soak run against 200,000 leads.

## 1. What was added

| File | Purpose |
|------|---------|
| `infra/loadtest/load-soak.mjs` | Node.js driver (no npm packages). Signs in as the freshly bootstrapped Admin, enrols MFA, seeds 25 leads, then runs a load phase and a soak phase against the main API endpoints. Prints a summary, writes JSON when `RESULT_FILE` is set, exits 1 on a threshold or status error. |
| `infra/scripts/run-load-soak.sh` | Starts an isolated Compose project `crm-loadtest` on port 18095 with `infra/nginx/loadtest-web.conf`, waits for health, bootstraps the first Admin, runs the driver, samples API container memory, and removes the stack and its volumes on exit. It never touches `crm-local`. |
| `infra/nginx/loadtest-web.conf` | Edge config for the load-test stack only. Same pages, proxy and headers as local, with much higher rate limits (600 logins/min, 500 r/s API) so the check measures API and database speed, not the local edge limits. Never use it for local development, E2E or staging. |

## 2. Run conditions

- Fresh isolated Compose project `crm-loadtest`, port 18095, built from repository commit
  `a5de34b` (remote `main`) plus the local load/soak files (15 migrations).
- Host: Windows machine, Docker Desktop 28.5.1, Docker Compose v2.40.3, Node.js v25.2.1.
- API container: non-root, Java 25, profile `local` (same as the local stack), database empty
  except the seeded default sources and stages, then 25 seeded leads.
- Driver parameters: warm-up 2 s, think time 100 ms per request loop, seed 25 leads.
  - Load phase: 10 concurrent workers for 20 s.
  - Soak phase: 5 concurrent workers for 60 s.
- The stack and its volumes were removed after the run; `docker ps` and `docker network ls`
  showed no `crm-loadtest` containers or networks left.

Endpoints exercised (all through the nginx edge, authenticated as Admin):

| Operation | Kind | Weight in mix |
|-----------|------|---------------|
| `GET /api/v1/me` | read | 1 |
| `GET /api/v1/leads?page=0&size=20` | read | 3 |
| `GET /api/v1/leads?q=Seed` | read | 2 |
| `GET /api/v1/leads/{id}` | read | 2 |
| `GET /api/v1/reports/dashboard` | read | 2 |
| `GET /api/v1/reports/by-stage` | read | 1 |
| `GET /api/v1/follow-ups` | read | 1 |
| `GET /api/v1/properties` | read | 1 |
| `GET /api/v1/stages` | read | 1 |
| `POST /api/v1/leads` (unique `Idempotency-Key`) | write | 2 |

## 3. Results

Command:

```bash
RESULT_FILE=docs/phase-11/load-soak-local-2026-12-28.json bash infra/scripts/run-load-soak.sh
```

Exit code: 0. Overall result: **PASSED**.

Thresholds (Master Plan section 9): read p95 <= 500 ms, write p95 <= 800 ms, error rate <= 0.1%.

### Load phase (10 concurrent workers, 20.04 s)

- 1,627 requests, 81.18 requests/second, 0 errors (0.000%).
- Statuses: 1,412 x 200, 215 x 201.
- Reads: p50 11.4 ms, p95 39.7 ms, p99 57.6 ms, max 82.6 ms.
- Writes: p50 17.8 ms, p95 49.9 ms, p99 81.4 ms, max 87.0 ms.
- Phase result: PASS.

### Soak phase (5 concurrent workers, 60.11 s)

- 2,470 requests, 41.09 requests/second, 0 errors (0.000%).
- Statuses: 2,159 x 200, 311 x 201.
- Reads: p50 10.7 ms, p95 21.8 ms, p99 34.5 ms, max 70.8 ms.
- Writes: p50 15.1 ms, p95 30.2 ms, p99 57.4 ms, max 65.8 ms.
- Phase result: PASS.

### Per-operation latency (milliseconds)

| Operation | Load count | Load p50 | Load p95 | Load p99 | Soak count | Soak p50 | Soak p95 | Soak p99 |
|-----------|-----------:|---------:|---------:|---------:|-----------:|---------:|---------:|---------:|
| GET /me | 95 | 10.3 | 34.7 | 48.9 | 144 | 9.8 | 20.1 | 26.7 |
| GET /leads?page=0&size=20 | 294 | 10.9 | 40.1 | 51.9 | 447 | 10.8 | 22.5 | 38.3 |
| GET /leads?q=Seed | 175 | 11.7 | 42.7 | 50.5 | 284 | 11.7 | 22.4 | 31.8 |
| GET /leads/{id} | 199 | 10.2 | 32.1 | 45.0 | 342 | 9.7 | 18.3 | 24.6 |
| GET /reports/dashboard | 206 | 14.8 | 60.0 | 74.9 | 312 | 12.7 | 29.4 | 38.4 |
| GET /reports/by-stage | 90 | 10.6 | 29.0 | 37.8 | 171 | 9.7 | 21.1 | 40.5 |
| GET /follow-ups | 118 | 10.3 | 38.0 | 44.4 | 145 | 9.6 | 18.0 | 26.2 |
| GET /properties | 130 | 10.0 | 35.4 | 55.1 | 151 | 9.0 | 15.9 | 23.1 |
| GET /stages | 105 | 10.1 | 33.2 | 43.7 | 163 | 9.8 | 20.1 | 42.8 |
| POST /leads | 215 | 17.8 | 49.9 | 81.4 | 311 | 15.1 | 30.2 | 57.4 |

No errors were recorded: no 4xx, no 5xx, no network errors, no 429 rate-limit responses.

### API container memory

Sampled with `docker stats --no-stream` about every 5 to 7 seconds during the run:

- First sample: 466.0 MiB.
- Peak sample: 570.8 MiB.
- Last sample: 556.5 MiB (limit 15.26 GiB).
- Memory rose about 105 MiB while the test created 526 new leads (215 in load + 311 in soak),
  then eased to about 556 MiB at the end. A 60-second phase cannot prove there is no slow
  memory leak; that needs the 24 to 72 hour soak on staging.

## 4. What this shows and what it does not show

Shows, on this machine and a fresh small database:

- Main read and write endpoints answer correctly at 10 concurrent users under the 100 ms
  range locally (p95 reads 39.7 ms, writes 49.9 ms at the highest phase).
- No unexpected status codes or errors during 80 seconds and 4,097 requests.
- The edge config with high limits is required for this check; with the normal local edge limits
  (10 logins/min, 20 r/s API burst 40) the traffic mix would hit 429 from nginx, not from the API.

Does not show:

- Performance at the 100 concurrent-user target or with 200,000 leads, or on the suggested
  4 vCPU/8 GB server. That must run on staging against a realistic dataset and is still a Phase 11
  item (`docs/runbooks/staging-deploy.md` section 7).
- Load through the real local edge rate limits (tested separately by `security-check.sh --rate-limit`).
- Multi-user permission mix, file upload/scan, CSV import/export jobs or reports under large data.
- A long memory/connection leak check. The 60-second soak is a short run, not a 24 to 72 hour soak.
- Mobile clients or the web browser; this drives the API through the web edge with an Admin token.

## 5. Repeat it

```bash
# Fresh stack, load 10 workers/20 s, soak 5 workers/60 s
bash infra/scripts/run-load-soak.sh

# Save JSON and change sizes
RESULT_FILE=docs/phase-11/load-soak-local-<date>.json \
  LOAD_CONCURRENCY=10 LOAD_SECONDS=20 SOAK_CONCURRENCY=5 SOAK_SECONDS=60 \
  bash infra/scripts/run-load-soak.sh
```

On staging, use the same script parameters as a starting point against the staging URL (not the
Compose bound script), with a realistic dataset and the 24 to 72 hour soak window.
