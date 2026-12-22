import { http, HttpResponse } from 'msw';
import { setupServer } from 'msw/node';
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest';
import { ApiError, configureApiClient, getAppConfig, type ProblemDetails } from './client';

const BASE = 'http://localhost:5173/api/v1';
const server = setupServer();

beforeAll(() => {
  configureApiClient(BASE);
  server.listen();
});
afterEach(() => server.resetHandlers());
afterAll(() => server.close());

describe('generated API client', () => {
  it('calls the typed app-config endpoint', async () => {
    server.use(
      http.get(`${BASE}/app-config`, () =>
        HttpResponse.json({
          platform: 'WEB',
          minimumSupportedVersion: '0.1.0',
          latestVersion: '0.1.0',
          updateRequired: false,
          updateMessage: null,
          supportContact: null,
          helpUrl: null,
        }),
      ),
    );

    const result = await getAppConfig({ query: { platform: 'WEB', version: '0.1.0' } });

    expect(result.error).toBeUndefined();
    expect(result.data?.platform).toBe('WEB');
    expect(result.data?.updateRequired).toBe(false);
  });

  it('returns RFC 9457 Problem Details on an error response', async () => {
    server.use(
      http.get(
        `${BASE}/app-config`,
        () =>
          new HttpResponse(
            JSON.stringify({
              type: 'about:blank',
              title: 'Not Found',
              status: 404,
              code: 'NOT_FOUND',
              traceId: 'trace-12345',
              instance: '/api/v1/app-config',
            }),
            {
              status: 404,
              headers: { 'Content-Type': 'application/problem+json' },
            },
          ),
      ),
    );

    const result = await getAppConfig({ query: { platform: 'WEB' } });

    expect(result.data).toBeUndefined();
    expect(result.response?.status).toBe(404);
    expect(result.error).toMatchObject({ code: 'NOT_FOUND', traceId: 'trace-12345' });
  });

  it('wraps Problem Details in ApiError', () => {
    const problem: ProblemDetails = {
      type: 'about:blank',
      title: 'Conflict',
      status: 409,
      code: 'RECORD_CHANGED',
      traceId: 'trace-12345',
      instance: '/api/v1/leads/1',
    };

    const error = new ApiError(problem, 409);

    expect(error).toBeInstanceOf(Error);
    expect(error.name).toBe('ApiError');
    expect(error.message).toBe('Conflict');
    expect(error.status).toBe(409);
    expect(error.problem.code).toBe('RECORD_CHANGED');
  });
});
