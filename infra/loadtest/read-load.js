import http from 'k6/http';
import { check, sleep } from 'k6';

// Bounded read-load check for staging (Phase 10). It signs in once as an Agent without MFA
// (in setup) and reads the main list and report endpoints. The access token lasts 10 minutes,
// so keep the run under 9 minutes or supply K6_ACCESS_TOKEN from a fresh sign-in.
//
// Usage:
//   K6_BASE_URL=https://staging.example.com K6_ORG=staging-realty \
//   K6_EMAIL=load-agent@example.com K6_PASSWORD='...' \
//   k6 run infra/loadtest/read-load.js
//
// Tunables: K6_VUS (default 10), K6_HOLD (default 4m), K6_P95_MS (default 800).
const BASE_URL = (__ENV.K6_BASE_URL || 'https://staging.example.com').replace(/\/$/, '');
const ORG = __ENV.K6_ORG || '';
const EMAIL = __ENV.K6_EMAIL || '';
const PASSWORD = __ENV.K6_PASSWORD || '';
const VUS = Number(__ENV.K6_VUS || 10);
const HOLD = __ENV.K6_HOLD || '4m';
const P95_MS = Number(__ENV.K6_P95_MS || 800);

export const options = {
  scenarios: {
    reads: {
      executor: 'ramping-vus',
      startVUs: 1,
      stages: [
        { duration: '30s', target: VUS },
        { duration: HOLD, target: VUS },
        { duration: '30s', target: 0 },
      ],
      gracefulRampDown: '15s',
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.01'],
    http_req_duration: [`p(95)<${P95_MS}`],
    checks: ['rate>0.99'],
  },
};

export function setup() {
  if (__ENV.K6_ACCESS_TOKEN) {
    return { token: __ENV.K6_ACCESS_TOKEN };
  }
  if (!ORG || !EMAIL || !PASSWORD) {
    throw new Error('Set K6_ORG, K6_EMAIL and K6_PASSWORD (or K6_ACCESS_TOKEN).');
  }
  const response = http.post(
    `${BASE_URL}/api/v1/auth/login`,
    JSON.stringify({ organizationSlug: ORG, email: EMAIL, password: PASSWORD }),
    { headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'web' } },
  );
  check(response, { 'setup login is 200': (r) => r.status === 200 });
  const body = response.json();
  if (!body.accessToken) {
    throw new Error(
      `Login did not return an access token (status ${response.status}). Use an Agent without MFA.`,
    );
  }
  return { token: body.accessToken };
}

export default function (data) {
  const params = {
    headers: { Authorization: `Bearer ${data.token}`, Accept: 'application/json' },
    tags: { name: 'read' },
  };
  const paths = [
    '/api/v1/leads?size=20',
    '/api/v1/reports/dashboard',
    '/api/v1/reports/by-source',
    '/api/v1/reports/by-stage',
    '/api/v1/me',
  ];
  const path = paths[__ITER % paths.length];
  const response = http.get(`${BASE_URL}${path}`, params);
  check(response, {
    'status is 200': (r) => r.status === 200,
  });
  if (response.status === 401) {
    // The token expired during a long run. Fail clearly instead of hiding it.
    throw new Error('Access token expired; sign in again with a fresh token or shorten the run.');
  }
  sleep(0.5);
}
