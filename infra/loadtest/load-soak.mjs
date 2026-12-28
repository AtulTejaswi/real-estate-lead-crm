// Small local load and soak check for the main API endpoints (no npm dependencies).
// Run through infra/scripts/run-load-soak.sh, which starts a fresh isolated Compose stack and
// bootstraps the first Admin. The script signs in, enrols MFA for that Admin, then drives:
//   - a load phase: 10 concurrent users for 20 seconds
//   - a soak phase: 5 concurrent users for 60 seconds
// It prints and optionally writes a JSON result (RESULT_FILE), and exits 1 when the thresholds
// fail or any request returns an unexpected status.
//
// Thresholds (master plan section 9): p95 reads < 500 ms, p95 writes < 800 ms, error rate < 0.1%.
// This is a small local check on a laptop, not the staging load/soak against 200,000 leads.

import { createHmac, randomUUID } from 'node:crypto';
import { writeFileSync } from 'node:fs';

const BASE_URL = process.env.BASE_URL || 'http://127.0.0.1:18095';
const API = `${BASE_URL}/api/v1`;
const ORG_SLUG = process.env.ORG_SLUG || 'load-realty';
const ADMIN_EMAIL = process.env.ADMIN_EMAIL || 'admin@load.test';
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || 'Load-Admin-Passphrase-2026!';

const LOAD_CONCURRENCY = Number(process.env.LOAD_CONCURRENCY || 10);
const LOAD_SECONDS = Number(process.env.LOAD_SECONDS || 20);
const SOAK_CONCURRENCY = Number(process.env.SOAK_CONCURRENCY || 5);
const SOAK_SECONDS = Number(process.env.SOAK_SECONDS || 60);
const WARMUP_SECONDS = Number(process.env.WARMUP_SECONDS || 2);
const THINK_MS = Number(process.env.THINK_MS || 100);
const SEED_LEADS = Number(process.env.SEED_LEADS || 25);

const READ_P95_LIMIT_MS = Number(process.env.READ_P95_LIMIT_MS || 500);
const WRITE_P95_LIMIT_MS = Number(process.env.WRITE_P95_LIMIT_MS || 800);
const ERROR_RATE_LIMIT = Number(process.env.ERROR_RATE_LIMIT || 0.001);
const RESULT_FILE = process.env.RESULT_FILE || '';

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function call(method, path, { token, body, headers = {} } = {}) {
  const requestHeaders = { ...headers };
  if (token) {
    requestHeaders.Authorization = `Bearer ${token}`;
  }
  if (body !== undefined) {
    requestHeaders['Content-Type'] = 'application/json';
  }
  const response = await fetch(`${API}${path}`, {
    method,
    headers: requestHeaders,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    // non-JSON error body; keep text
  }
  return { status: response.status, body: json, text };
}

// RFC 6238 TOTP (HMAC-SHA1, 30 s step, 6 digits), same as web/e2e/totp.ts.
const BASE32_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

function decodeBase32(secret) {
  const clean = secret.toUpperCase().replace(/[\s=]/g, '');
  let bits = 0;
  let value = 0;
  const bytes = [];
  for (const char of clean) {
    const index = BASE32_ALPHABET.indexOf(char);
    if (index < 0) {
      continue;
    }
    value = (value << 5) | index;
    bits += 5;
    if (bits >= 8) {
      bytes.push((value >>> (bits - 8)) & 0xff);
      bits -= 8;
    }
  }
  return Buffer.from(bytes);
}

function totp(secret, now = Date.now()) {
  const key = decodeBase32(secret);
  const counter = Math.floor(now / 1000 / 30);
  const buffer = Buffer.alloc(8);
  buffer.writeUInt32BE(Math.floor(counter / 2 ** 32), 0);
  buffer.writeUInt32BE(counter >>> 0, 4);
  const hmac = createHmac('sha1', key).update(buffer).digest();
  const offset = hmac[hmac.length - 1] & 0x0f;
  const binary =
    ((hmac[offset] & 0x7f) << 24) |
    (hmac[offset + 1] << 16) |
    (hmac[offset + 2] << 8) |
    hmac[offset + 3];
  return (binary % 1_000_000).toString().padStart(6, '0');
}

async function signInFreshAdmin() {
  const login = await call('POST', '/auth/login', {
    headers: { 'X-Client-Type': 'mobile' },
    body: { organizationSlug: ORG_SLUG, email: ADMIN_EMAIL, password: ADMIN_PASSWORD },
  });
  if (login.status !== 200) {
    throw new Error(`Admin sign-in failed: HTTP ${login.status} ${login.text}`);
  }
  if (login.body?.mfaToken) {
    throw new Error(
      'This Admin already has MFA enrolled. The check expects a fresh stack with a newly bootstrapped Admin.',
    );
  }
  if (!login.body?.accessToken || !login.body?.refreshToken) {
    throw new Error(`Unexpected login response: ${login.text}`);
  }
  const restrictedToken = login.body.accessToken;
  const begin = await call('POST', '/me/mfa', {
    token: restrictedToken,
    body: { action: 'begin', currentPassword: ADMIN_PASSWORD },
  });
  if (begin.status !== 200 || !begin.body?.secret) {
    throw new Error(`MFA enrolment begin failed: HTTP ${begin.status} ${begin.text}`);
  }
  const confirm = await call('POST', '/me/mfa', {
    token: restrictedToken,
    body: {
      action: 'confirm',
      currentPassword: ADMIN_PASSWORD,
      code: totp(begin.body.secret),
    },
  });
  if (confirm.status !== 200) {
    throw new Error(`MFA enrolment confirm failed: HTTP ${confirm.status} ${confirm.text}`);
  }
  const refreshed = await call('POST', '/auth/refresh', {
    headers: { 'X-Client-Type': 'mobile' },
    body: { refreshToken: login.body.refreshToken },
  });
  if (refreshed.status !== 200 || !refreshed.body?.accessToken) {
    throw new Error(`Token refresh after MFA enrolment failed: HTTP ${refreshed.status} ${refreshed.text}`);
  }
  return refreshed.body.accessToken;
}

let phoneCounter = Number(String(Date.now()).slice(-8));

function nextPhone() {
  phoneCounter = (phoneCounter + 1) % 100000000;
  return `98${String(phoneCounter).padStart(8, '0')}`;
}

function percentile(sorted, fraction) {
  if (sorted.length === 0) {
    return null;
  }
  const rank = Math.ceil(fraction * sorted.length);
  return Number(sorted[Math.min(sorted.length - 1, Math.max(0, rank - 1))].toFixed(1));
}

function summarizePhase(phaseName, samples, durationMs) {
  const errors = samples.filter((sample) => !sample.ok);
  const byOperation = new Map();
  for (const sample of samples) {
    if (!byOperation.has(sample.op)) {
      byOperation.set(sample.op, { count: 0, errors: 0, kind: sample.kind, durations: [] });
    }
    const entry = byOperation.get(sample.op);
    entry.count += 1;
    if (!sample.ok) {
      entry.errors += 1;
    }
    entry.durations.push(sample.ms);
  }
  const operations = [...byOperation.entries()].map(([op, entry]) => {
    const sorted = [...entry.durations].sort((a, b) => a - b);
    return {
      op,
      kind: entry.kind,
      count: entry.count,
      errors: entry.errors,
      p50Ms: percentile(sorted, 0.5),
      p95Ms: percentile(sorted, 0.95),
      p99Ms: percentile(sorted, 0.99),
      maxMs: Number(sorted[sorted.length - 1].toFixed(1)),
    };
  });
  const kindStats = {};
  for (const kind of ['read', 'write']) {
    const durations = samples
      .filter((sample) => sample.kind === kind)
      .map((sample) => sample.ms)
      .sort((a, b) => a - b);
    kindStats[kind] = {
      count: durations.length,
      p50Ms: percentile(durations, 0.5),
      p95Ms: percentile(durations, 0.95),
      p99Ms: percentile(durations, 0.99),
      maxMs: durations.length ? Number(durations[durations.length - 1].toFixed(1)) : null,
    };
  }
  const errorRate = samples.length ? errors.length / samples.length : 0;
  const statusCounts = {};
  for (const sample of samples) {
    const key = sample.status === 0 ? 'network-error' : String(sample.status);
    statusCounts[key] = (statusCounts[key] || 0) + 1;
  }
  const passed =
    errorRate <= ERROR_RATE_LIMIT &&
    kindStats.read.p95Ms !== null &&
    kindStats.read.p95Ms <= READ_P95_LIMIT_MS &&
    kindStats.write.p95Ms !== null &&
    kindStats.write.p95Ms <= WRITE_P95_LIMIT_MS;
  return {
    phase: phaseName,
    durationSeconds: Number((durationMs / 1000).toFixed(2)),
    concurrency: null,
    totalRequests: samples.length,
    requestsPerSecond: Number((samples.length / (durationMs / 1000)).toFixed(2)),
    errorCount: errors.length,
    errorRate: Number(errorRate.toFixed(5)),
    statusCounts,
    kindStats,
    operations: operations.sort((a, b) => a.op.localeCompare(b.op)),
    passed,
  };
}

async function main() {
  const token = await signInFreshAdmin();
  const me = await call('GET', '/me', { token });
  if (me.status !== 200) {
    throw new Error(`GET /me failed after sign-in: HTTP ${me.status} ${me.text}`);
  }
  const sources = await call('GET', '/sources', { token });
  if (sources.status !== 200 || !Array.isArray(sources.body) || sources.body.length === 0) {
    throw new Error(`GET /sources failed or returned no sources: HTTP ${sources.status} ${sources.text}`);
  }
  const sourceId = sources.body[0].id;

  let leadId = null;
  for (let i = 0; i < SEED_LEADS; i += 1) {
    const created = await call('POST', '/leads', {
      token,
      headers: { 'Idempotency-Key': `load-seed-${randomUUID()}` },
      body: { name: `Seed Lead ${i + 1}`, phone: nextPhone(), sourceId },
    });
    if (created.status !== 201) {
      throw new Error(`Seed lead failed: HTTP ${created.status} ${created.text}`);
    }
    if (!leadId) {
      leadId = created.body.id;
    }
  }

  const operations = [
    { name: 'GET /me', method: 'GET', path: () => '/me', kind: 'read', weight: 1 },
    { name: 'GET /leads?page=0&size=20', method: 'GET', path: () => '/leads?page=0&size=20', kind: 'read', weight: 3 },
    { name: 'GET /leads?q=Seed', method: 'GET', path: () => '/leads?q=Seed', kind: 'read', weight: 2 },
    { name: 'GET /leads/{id}', method: 'GET', path: () => `/leads/${leadId}`, kind: 'read', weight: 2 },
    { name: 'GET /reports/dashboard', method: 'GET', path: () => '/reports/dashboard', kind: 'read', weight: 2 },
    { name: 'GET /reports/by-stage', method: 'GET', path: () => '/reports/by-stage', kind: 'read', weight: 1 },
    { name: 'GET /follow-ups', method: 'GET', path: () => '/follow-ups', kind: 'read', weight: 1 },
    { name: 'GET /properties', method: 'GET', path: () => '/properties', kind: 'read', weight: 1 },
    { name: 'GET /stages', method: 'GET', path: () => '/stages', kind: 'read', weight: 1 },
    {
      name: 'POST /leads',
      method: 'POST',
      kind: 'write',
      weight: 2,
      path: () => '/leads',
      headers: () => ({ 'Idempotency-Key': `load-${randomUUID()}` }),
      body: () => ({ name: `Load Lead ${Date.now()}`, phone: nextPhone(), sourceId }),
    },
  ];
  const totalWeight = operations.reduce((sum, op) => sum + op.weight, 0);

  function pickOperation() {
    let ticket = Math.random() * totalWeight;
    for (const op of operations) {
      ticket -= op.weight;
      if (ticket <= 0) {
        return op;
      }
    }
    return operations[operations.length - 1];
  }

  async function runWorkers(samples, concurrency, seconds, thinkMs) {
    const deadline = Date.now() + seconds * 1000;
    const workers = [];
    for (let i = 0; i < concurrency; i += 1) {
      workers.push(
        (async () => {
          while (Date.now() < deadline) {
            const op = pickOperation();
            const started = performance.now();
            let status = 0;
            let error = null;
            try {
              const response = await call(op.method, op.path(), {
                token,
                headers: op.headers ? op.headers() : {},
                body: op.body ? op.body() : undefined,
              });
              status = response.status;
            } catch (e) {
              error = String(e);
            }
            const ms = performance.now() - started;
            const expected = op.kind === 'write' ? 201 : 200;
            samples.push({
              op: op.name,
              kind: op.kind,
              status,
              ms,
              ok: status === expected && !error,
              error,
            });
            if (thinkMs > 0) {
              await sleep(thinkMs);
            }
          }
        })(),
      );
    }
    await Promise.all(workers);
  }

  async function runPhase(phaseName, concurrency, seconds) {
    if (WARMUP_SECONDS > 0) {
      await runWorkers([], Math.min(2, concurrency), WARMUP_SECONDS, THINK_MS);
    }
    const samples = [];
    const started = Date.now();
    await runWorkers(samples, concurrency, seconds, THINK_MS);
    const durationMs = Date.now() - started;
    const summary = summarizePhase(phaseName, samples, durationMs);
    summary.concurrency = concurrency;
    return summary;
  }

  const phases = [
    await runPhase('load', LOAD_CONCURRENCY, LOAD_SECONDS),
    await runPhase('soak', SOAK_CONCURRENCY, SOAK_SECONDS),
  ];
  const passed = phases.every((phase) => phase.passed);
  const result = {
    generatedAt: new Date().toISOString(),
    baseUrl: BASE_URL,
    node: process.version,
    platform: process.platform,
    parameters: {
      loadConcurrency: LOAD_CONCURRENCY,
      loadSeconds: LOAD_SECONDS,
      soakConcurrency: SOAK_CONCURRENCY,
      soakSeconds: SOAK_SECONDS,
      warmupSeconds: WARMUP_SECONDS,
      thinkMs: THINK_MS,
      seedLeads: SEED_LEADS,
    },
    thresholds: {
      readP95Ms: READ_P95_LIMIT_MS,
      writeP95Ms: WRITE_P95_LIMIT_MS,
      errorRate: ERROR_RATE_LIMIT,
    },
    phases,
    passed,
  };

  console.log('\n=== Load and soak check ===');
  console.log(`Base URL: ${BASE_URL}`);
  for (const phase of phases) {
    console.log(
      `\n[${phase.phase}] ${phase.totalRequests} requests in ${phase.durationSeconds}s (${phase.requestsPerSecond} req/s), ` +
        `concurrency ${phase.concurrency}, errors ${phase.errorCount} (${(phase.errorRate * 100).toFixed(3)}%)`,
    );
    console.log(
      `  read  p50=${phase.kindStats.read.p50Ms}ms p95=${phase.kindStats.read.p95Ms}ms p99=${phase.kindStats.read.p99Ms}ms max=${phase.kindStats.read.maxMs}ms`,
    );
    console.log(
      `  write p50=${phase.kindStats.write.p50Ms}ms p95=${phase.kindStats.write.p95Ms}ms p99=${phase.kindStats.write.p99Ms}ms max=${phase.kindStats.write.maxMs}ms`,
    );
    console.log('  statuses: ' + JSON.stringify(phase.statusCounts));
    console.log('  operation                          count  errors  p50ms  p95ms  p99ms');
    for (const op of phase.operations) {
      console.log(
        `  ${op.op.padEnd(32)} ${String(op.count).padStart(6)}  ${String(op.errors).padStart(6)}  ` +
          `${String(op.p50Ms).padStart(5)}  ${String(op.p95Ms).padStart(5)}  ${String(op.p99Ms).padStart(5)}`,
      );
    }
    console.log(`  phase result: ${phase.passed ? 'PASS' : 'FAIL'}`);
  }
  console.log(
    `\nThresholds: read p95 <= ${READ_P95_LIMIT_MS} ms, write p95 <= ${WRITE_P95_LIMIT_MS} ms, error rate <= ${ERROR_RATE_LIMIT * 100}%`,
  );
  console.log(`Overall: ${passed ? 'PASSED' : 'FAILED'}`);

  if (RESULT_FILE) {
    writeFileSync(RESULT_FILE, JSON.stringify(result, null, 2) + '\n');
    console.log(`Result written to ${RESULT_FILE}`);
  }
  process.exitCode = passed ? 0 : 1;
}

main().catch((error) => {
  console.error(`Load/soak check failed: ${error.message}`);
  process.exitCode = 1;
});
