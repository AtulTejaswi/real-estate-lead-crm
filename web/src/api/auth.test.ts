import { afterEach, describe, expect, it, vi } from 'vitest';
import { logout, refresh, setAccessToken } from './auth';

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

describe('web session CSRF', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
    document.cookie = 'csrf_token=; Max-Age=0; path=/';
  });

  it('sends X-CSRF-Token from the csrf cookie on refresh', async () => {
    document.cookie = 'csrf_token=csrf-refresh-1; path=/';
    const fetchSpy = vi
      .spyOn(globalThis, 'fetch')
      .mockResolvedValue(json({ accessToken: 'access-2' }));

    await expect(refresh()).resolves.toEqual({ accessToken: 'access-2' });

    const [input, init] = fetchSpy.mock.calls[0]!;
    const headers = new Headers(init?.headers);
    expect(input).toBe('/api/v1/auth/refresh');
    expect(init?.method).toBe('POST');
    expect(init?.credentials).toBe('include');
    expect(headers.get('X-Client-Type')).toBe('web');
    expect(headers.get('X-CSRF-Token')).toBe('csrf-refresh-1');
  });

  it('sends X-CSRF-Token from the csrf cookie on logout', async () => {
    document.cookie = 'csrf_token=csrf-logout-1; path=/';
    setAccessToken('access-1');
    const fetchSpy = vi
      .spyOn(globalThis, 'fetch')
      .mockResolvedValue(new Response(null, { status: 204 }));

    await logout();

    const [input, init] = fetchSpy.mock.calls[0]!;
    const headers = new Headers(init?.headers);
    expect(input).toBe('/api/v1/auth/logout');
    expect(init?.method).toBe('POST');
    expect(init?.credentials).toBe('include');
    expect(headers.get('X-Client-Type')).toBe('web');
    expect(headers.get('X-CSRF-Token')).toBe('csrf-logout-1');
  });

  it('omits X-CSRF-Token when the csrf cookie is absent', async () => {
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockResolvedValue(json({}, 401));

    await expect(refresh()).resolves.toBeNull();

    const [, init] = fetchSpy.mock.calls[0]!;
    expect(new Headers(init?.headers).get('X-CSRF-Token')).toBeNull();
  });
});
