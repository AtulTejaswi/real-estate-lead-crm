import { act, render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { setAccessToken } from '../api/auth';
import { AppProviders, createQueryClient } from './AppProviders';
import { routes } from './routes';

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

function authenticate() {
  setAccessToken('test-token');
  vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
    const url = urlOf(input);
    if (url === '/api/v1/me') {
      return Promise.resolve(json({ id: 'user-1' }));
    }
    if (url.startsWith('/api/v1/leads')) {
      return Promise.resolve(
        json({ items: [], page: { page: 0, size: 20, totalElements: 0, totalPages: 0 } }),
      );
    }
    if (url.startsWith('/api/v1/stages') || url.startsWith('/api/v1/sources')) {
      return Promise.resolve(json([]));
    }
    return Promise.resolve(json({}));
  });
}

describe('App shell', () => {
  afterEach(() => {
    setAccessToken(null);
  });

  it('renders the Home shell with navigation and the DEV banner', async () => {
    authenticate();
    renderAt('/home');

    expect(await screen.findByRole('heading', { level: 1, name: 'Home' })).toBeInTheDocument();
    expect(screen.getByTestId('dev-banner')).toHaveTextContent('DEV');
    expect(screen.getByRole('navigation', { name: 'Main' })).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'Skip to main content' })).toHaveAttribute(
      'href',
      '#main',
    );
  });

  it('redirects the root path to Home', async () => {
    authenticate();
    renderAt('/');

    expect(await screen.findByRole('heading', { level: 1, name: 'Home' })).toBeInTheDocument();
  });

  it('navigates from Home to Leads', async () => {
    authenticate();
    const user = userEvent.setup();
    renderAt('/home');

    await user.click(screen.getByRole('link', { name: 'Leads' }));

    expect(await screen.findByRole('heading', { level: 1, name: 'Leads' })).toBeInTheDocument();
    expect(await screen.findByText(/No leads found/)).toBeInTheDocument();
  });

  it('asks only for email and password on sign in', async () => {
    const user = userEvent.setup();
    renderAt('/sign-in');

    expect(await screen.findByRole('heading', { level: 1, name: 'Sign in' })).toBeInTheDocument();
    expect(screen.queryByLabelText('Organisation')).not.toBeInTheDocument();
    expect(screen.getByLabelText('Email')).toBeEnabled();
    expect(screen.getByLabelText('Password')).toBeEnabled();
    expect(screen.getByRole('button', { name: 'Sign in' })).toBeDisabled();
    await user.type(screen.getByLabelText('Email'), 'owner@acme.test');
    await user.type(screen.getByLabelText('Password'), 'a long passphrase 42');
    expect(screen.getByRole('button', { name: 'Sign in' })).toBeEnabled();
    expect(screen.getByRole('button', { name: 'Show password' })).toBeEnabled();
    expect(screen.getByRole('link', { name: 'Forgot password?' })).toHaveAttribute(
      'href',
      '/forgot-password',
    );
  });

  it('shows a not-found page for an unknown route', async () => {
    authenticate();
    renderAt('/no-such-page');

    expect(
      await screen.findByRole('heading', { level: 1, name: 'Page not found' }),
    ).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'Go to Home' })).toHaveAttribute('href', '/home');
  });

  it('redirects to sign in when the session cannot be refreshed', async () => {
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(json({}, 401));
    renderAt('/home');

    expect(await screen.findByRole('heading', { level: 1, name: 'Sign in' })).toBeInTheDocument();
  });

  it('signs out after 15 minutes without activity', async () => {
    vi.useFakeTimers();
    try {
      authenticate();
      renderAt('/home');
      await act(async () => {
        await vi.advanceTimersByTimeAsync(0);
      });
      expect(screen.getByRole('heading', { level: 1, name: 'Home' })).toBeInTheDocument();

      await act(async () => {
        await vi.advanceTimersByTimeAsync(15 * 60 * 1000 + 30 * 1000);
      });

      expect(screen.getByRole('heading', { level: 1, name: 'Sign in' })).toBeInTheDocument();
    } finally {
      vi.useRealTimers();
    }
  });

  it('redirects to sign in when the access token is revoked', async () => {
    setAccessToken('revoked-token');
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(json({}, 401));
    renderAt('/home');

    expect(await screen.findByRole('heading', { level: 1, name: 'Sign in' })).toBeInTheDocument();
  });
});
