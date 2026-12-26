# Performance and soak test runbook

Status: written 26 Dec 2026 for Phase 10. Run these checks on staging, never on local development data.

## 1. Read load test

`infra/loadtest/read-load.js` signs in once as an Agent without MFA and reads the leads list, dashboard, by-source, by-stage and `/me` endpoints across VUs.

```bash
K6_BASE_URL=https://crm-staging.example.com \
K6_ORG=staging-realty \
K6_EMAIL=load-agent@example.com \
K6_PASSWORD='<agent password>' \
K6_VUS=10 K6_HOLD=4m \
k6 run infra/loadtest/read-load.js
```

- Thresholds: failed requests under 1%, p95 response under 800 ms (`K6_P95_MS` changes the limit), checks over 99%.
- The access token lasts 10 minutes. Keep a run under 9 minutes, or supply `K6_ACCESS_TOKEN` from a fresh sign-in.
- The edge rate-limits `/api/v1/auth/` to 10 requests a minute per IP. The script signs in once, so this does not affect a single test run. Do not run several k6 jobs from one machine at the same time.
- The script is read-only. It does not create leads, upload files or send messages.

## 2. What to record

| Run | Date | VUs | Duration | p95 | Error rate | Notes |
|-----|------|-----|----------|-----|------------|-------|
| Read load | | | | | | |
| Consultant review | | | | | | |

Keep the k6 summary output with the run date. Compare against the plan targets and record any failed threshold as a defect.

## 3. Soak plan (human, staging)

- Run the read load at a low steady rate (2 to 5 VUs) for 24 to 72 hours on staging.
- Because tokens expire every 10 minutes, split the soak into repeated shorter runs or run a supervised job that signs in a test Agent again after each token expiry from separate client IPs.
- Watch container memory and CPU (`docker stats`), database connections, API log error rate, disk growth and backup success.
- Pass rule: no memory growth trend, no connection leak, no 5xx spike, error rate under 1%.
- Record start/end time, images used (digests), load profile and findings.

## 4. Before production

- Repeat the read load after any performance fix.
- Check the slowest report endpoints after seeding a representative number of leads.
- Never point a load test at production.
