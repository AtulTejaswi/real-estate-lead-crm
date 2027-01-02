import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { AppProviders, createQueryClient } from '../../app/AppProviders';
import { routes } from '../../app/routes';
import { setAccessToken } from '../../api/auth';

function renderAt(path: string) {
  const router = createMemoryRouter(routes, { initialEntries: [path] });
  return render(
    <AppProviders client={createQueryClient()}>
      <RouterProvider router={router} />
    </AppProviders>,
  );
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

const me = {
  id: 'u-1',
  email: 'owner@acme.test',
  name: 'Owner',
  role: 'ADMIN',
  mfaEnabled: false,
  mfaRequired: false,
  organization: {
    id: 'o-1',
    name: 'Acme Realty',
    slug: 'acme-realty',
    timezone: 'Asia/Kolkata',
    currency: 'INR',
  },
};

function homeMocks(input: RequestInfo | URL) {
  const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
  if (url.includes('/auth/login')) {
    return json({
      mfaRequired: false,
      accessToken: 'access-1',
      tokenType: 'Bearer',
      expiresIn: 600,
      user: me,
    });
  }
  if (url.endsWith('/api/v1/me')) return json(me);
  if (url.includes('/leads')) return json({ items: [], page: { totalElements: 0 } });
  return json({ items: [], page: { totalElements: 0 } });
}

describe('Sign in page', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
    window.localStorage.clear();
  });

  it('signs in with email and password only and opens Home', async () => {
    const user = userEvent.setup();
    const fetchSpy = vi
      .spyOn(globalThis, 'fetch')
      .mockImplementation((input) => Promise.resolve(homeMocks(input)));
    renderAt('/sign-in');

    await user.type(await screen.findByLabelText('Email'), 'owner@acme.test');
    await user.type(screen.getByLabelText('Password'), 'a long passphrase 42');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));

    expect(await screen.findByRole('heading', { level: 1, name: 'Home' })).toBeInTheDocument();
    const loginCall = fetchSpy.mock.calls.find(([input]) => {
      const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
      return url.includes('/auth/login');
    });
    const rawBody = loginCall?.[1]?.body;
    const body = JSON.parse(typeof rawBody === 'string' ? rawBody : '{}') as Record<string, string>;
    expect(body).toEqual({ email: 'owner@acme.test', password: 'a long passphrase 42' });
    expect(window.localStorage.getItem('crm.lastEmail')).toBe('owner@acme.test');
    expect(window.localStorage.getItem('crm.lastPassword')).toBeNull();
  });

  it('keeps the email and shows a clear message for wrong credentials', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      json({ code: 'INVALID_CREDENTIALS', detail: 'Invalid credentials.' }, 401),
    );
    renderAt('/sign-in');

    await user.type(await screen.findByLabelText('Email'), 'owner@acme.test');
    await user.type(screen.getByLabelText('Password'), 'wrong password');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));

    expect(
      await screen.findByText('Email or password is not correct. Check both and try again.'),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Email')).toHaveValue('owner@acme.test');
  });

  it('shows a workspace chooser after the password matched two workspaces', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
      const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
      if (url.includes('/auth/workspace')) {
        return Promise.resolve(homeMocks('/auth/login'));
      }
      if (url.includes('/auth/login')) {
        return Promise.resolve(
          json({
            workspaceSelectionRequired: true,
            workspaceToken: 'ws-token',
            expiresAt: '2026-12-24T00:05:00Z',
            workspaces: [
              { name: 'Acme Realty', slug: 'acme-realty' },
              { name: 'Beta Homes', slug: 'beta-homes' },
            ],
          }),
        );
      }
      return Promise.resolve(homeMocks(input));
    });
    renderAt('/sign-in');

    await user.type(await screen.findByLabelText('Email'), 'owner@acme.test');
    await user.type(screen.getByLabelText('Password'), 'a long passphrase 42');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));

    expect(await screen.findByRole('heading', { name: 'Which workspace?' })).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: /Beta Homes/ }));
    expect(await screen.findByRole('heading', { level: 1, name: 'Home' })).toBeInTheDocument();
    expect(window.localStorage.getItem('crm.lastWorkspace')).toBe('beta-homes');
  });

  it('shows a network message without clearing the typed email', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockRejectedValue(new TypeError('Failed to fetch'));
    renderAt('/sign-in');

    await user.type(await screen.findByLabelText('Email'), 'owner@acme.test');
    await user.type(screen.getByLabelText('Password'), 'a long passphrase 42');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));

    expect(
      await screen.findByText('No network connection. Check your internet and try again.'),
    ).toBeInTheDocument();
    expect(screen.getByLabelText('Email')).toHaveValue('owner@acme.test');
  });
});
