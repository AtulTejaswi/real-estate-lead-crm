import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { setAccessToken } from '../../api/auth';
import { AppProviders, createQueryClient } from '../../app/AppProviders';
import { routes } from '../../app/routes';

function renderAt(path: string) {
  const router = createMemoryRouter(routes, { initialEntries: [path] });
  return render(
    <AppProviders client={createQueryClient()}>
      <RouterProvider router={router} />
    </AppProviders>,
  );
}

function urlOf(input: RequestInfo | URL): string {
  if (typeof input === 'string') return input;
  if (input instanceof URL) return input.href;
  return input.url;
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

const SESSIONS = [
  {
    id: 'session-1',
    deviceName: 'Office laptop',
    userAgent: 'Chrome on Windows',
    ip: '10.0.0.5',
    createdAt: '2026-12-29T09:00:00Z',
    lastUsedAt: '2026-12-29T09:30:00Z',
    expiresAt: '2027-01-28T09:00:00Z',
    current: true,
  },
  {
    id: 'session-2',
    deviceName: 'Old phone',
    userAgent: 'CRM Mobile',
    ip: '10.0.0.8',
    createdAt: '2026-12-20T09:00:00Z',
    lastUsedAt: '2026-12-28T09:00:00Z',
    expiresAt: '2027-01-19T09:00:00Z',
    current: false,
  },
];

describe('Security page', () => {
  afterEach(() => {
    setAccessToken(null);
    vi.restoreAllMocks();
  });

  it('lists sessions and signs out one device', async () => {
    setAccessToken('test-token');
    const calls: string[] = [];
    vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      calls.push(`${init?.method ?? 'GET'} ${url}`);
      if (url === '/api/v1/me') {
        return Promise.resolve(json({ id: 'user-1', name: 'Asha Rao', role: 'ADMIN' }));
      }
      if (url === '/api/v1/me/sessions' && (init?.method ?? 'GET') === 'GET') {
        return Promise.resolve(json(SESSIONS));
      }
      if (url === '/api/v1/me/sessions/session-2' && init?.method === 'DELETE') {
        return Promise.resolve(new Response(null, { status: 204 }));
      }
      return Promise.resolve(json({}));
    });

    const user = userEvent.setup();
    renderAt('/security');

    expect(await screen.findByRole('heading', { level: 1, name: 'Security' })).toBeInTheDocument();
    expect(await screen.findByText('Office laptop')).toBeInTheDocument();
    expect(screen.getByText('Old phone')).toBeInTheDocument();
    expect(screen.getByText('This device')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: 'Sign out all devices' })).toBeEnabled();

    await user.click(screen.getByRole('button', { name: 'Sign out Old phone' }));

    await waitFor(() => expect(screen.queryByText('Old phone')).not.toBeInTheDocument());
    expect(calls).toContain('DELETE /api/v1/me/sessions/session-2');
  });

  it('signs out all devices and returns to sign in', async () => {
    setAccessToken('test-token');
    const calls: string[] = [];
    vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      calls.push(`${init?.method ?? 'GET'} ${url}`);
      if (url === '/api/v1/me') {
        return Promise.resolve(json({ id: 'user-1', name: 'Asha Rao', role: 'ADMIN' }));
      }
      if (url === '/api/v1/me/sessions') {
        return Promise.resolve(json(SESSIONS));
      }
      if (url === '/api/v1/auth/logout-all' && init?.method === 'POST') {
        return Promise.resolve(new Response(null, { status: 204 }));
      }
      return Promise.resolve(json({}));
    });

    const user = userEvent.setup();
    renderAt('/security');

    expect(await screen.findByText('Office laptop')).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: 'Sign out all devices' }));

    expect(await screen.findByRole('heading', { level: 1, name: 'Sign in' })).toBeInTheDocument();
    expect(calls).toContain('POST /api/v1/auth/logout-all');
  });
});
