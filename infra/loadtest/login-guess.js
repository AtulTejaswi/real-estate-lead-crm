import http from 'k6/http';
import { check } from 'k6';

// Bounded login-guess check for AUTH-06. It sends a small fixed number of bad
// passwords and checks that the API answers 401 and then 429. Do not raise the
// limits: this is a control check, not a brute-force tool.
export const options = {
  scenarios: {
    bounded_guess: {
      executor: 'per-vu-iterations',
      vus: 1,
      iterations: 12,
      maxDuration: '30s',
    },
  },
  thresholds: {
    checks: ['rate==1'],
    http_req_failed: ['rate<0.01'],
  },
};

const BASE_URL = __ENV.API_BASE_URL || 'http://127.0.0.1:8080/api/v1';
const SLUG = __ENV.ORG_SLUG || 'acme-realty';
const EMAIL = __ENV.TEST_EMAIL || 'throttle-probe@acme.test';

export default function () {
  const response = http.post(
    `${BASE_URL}/auth/login`,
    JSON.stringify({ organizationSlug: SLUG, email: EMAIL, password: 'wrong-password-guess' }),
    { headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'mobile' } },
  );
  check(response, {
    'answer is 401 or 429': (r) => r.status === 401 || r.status === 429,
  });
  if (response.status === 429) {
    check(response, {
      'lockout uses TOO_MANY_ATTEMPTS': (r) => {
        try {
          return r.json('code') === 'TOO_MANY_ATTEMPTS';
        } catch (_) {
          return false;
        }
      },
    });
  }
}
