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

function urlOf(input: RequestInfo | URL): string {
  if (typeof input === 'string') return input;
  if (input instanceof URL) return input.href;
  return input.url;
}

function bodyOf(body: BodyInit | null | undefined): string {
  return typeof body === 'string' ? body : '';
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

describe('MFA pages', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    sessionStorage.clear();
    setAccessToken(null);
  });

  it('routes to the MFA challenge after sign-in when MFA is required', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockImplementation(() =>
      Promise.resolve(
        json({
          mfaRequired: true,
          mfaToken: 'challenge-token',
          expiresAt: '2026-12-24T00:05:00Z',
        }),
      ),
    );
    renderAt('/sign-in');

    await user.type(await screen.findByLabelText('Organisation'), 'acme-realty');
    await user.type(screen.getByLabelText('Email'), 'admin@acme.test');
    await user.type(screen.getByLabelText('Password'), 'secret passphrase');
    await user.click(screen.getByRole('button', { name: 'Sign in' }));

    expect(
      await screen.findByRole('heading', { name: 'Two-factor verification' }),
    ).toBeInTheDocument();
  });

  it('verifies a TOTP code and goes to the home page', async () => {
    const user = userEvent.setup();
    sessionStorage.setItem('mfaToken', 'tok-1');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation(() =>
      Promise.resolve(
        json({
          mfaRequired: false,
          accessToken: 'access-1',
          tokenType: 'Bearer',
          expiresIn: 600,
          user: { mfaRequired: false, mfaEnabled: true },
        }),
      ),
    );
    renderAt('/mfa');

    await user.type(await screen.findByLabelText('Authentication code'), '123456');
    await user.click(screen.getByRole('button', { name: 'Verify' }));

    expect(await screen.findByRole('heading', { name: 'Home' })).toBeInTheDocument();
    const call = fetchSpy.mock.calls.find(([input]) => urlOf(input) === '/api/v1/auth/mfa/verify');
    expect(call).toBeDefined();
    expect(JSON.parse(bodyOf(call?.[1]?.body))).toEqual({ mfaToken: 'tok-1', code: '123456' });
  });

  it('sends a recovery code when that mode is selected', async () => {
    const user = userEvent.setup();
    sessionStorage.setItem('mfaToken', 'tok-2');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation(() =>
      Promise.resolve(
        json({
          mfaRequired: false,
          accessToken: 'access-2',
          tokenType: 'Bearer',
          expiresIn: 600,
          user: { mfaRequired: false, mfaEnabled: true },
        }),
      ),
    );
    renderAt('/mfa');

    await user.click(await screen.findByRole('button', { name: 'Use a recovery code' }));
    await user.type(screen.getByLabelText('Recovery code'), 'ABCDE12345');
    await user.click(screen.getByRole('button', { name: 'Verify' }));

    expect(await screen.findByRole('heading', { name: 'Home' })).toBeInTheDocument();
    const call = fetchSpy.mock.calls.find(([input]) => urlOf(input) === '/api/v1/auth/mfa/verify');
    expect(JSON.parse(bodyOf(call?.[1]?.body))).toEqual({
      mfaToken: 'tok-2',
      recoveryCode: 'ABCDE12345',
    });
  });

  it('enrols MFA, shows recovery codes once and refreshes the session', async () => {
    const user = userEvent.setup();
    setAccessToken('restricted-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      if (url === '/api/v1/me/mfa') {
        const body = JSON.parse(bodyOf(init?.body)) as { action?: string };
        if (body.action === 'begin') {
          return Promise.resolve(
            json({
              status: 'PENDING',
              otpAuthUri: 'otpauth://totp/Acme%20Realty:admin@acme.test?secret=JBSWY3DPEHPK3PXP',
              secret: 'JBSWY3DPEHPK3PXP',
            }),
          );
        }
        return Promise.resolve(
          json({ status: 'ACTIVE', recoveryCodes: ['AAAA111111', 'BBBB222222'] }),
        );
      }
      if (url === '/api/v1/auth/refresh') {
        return Promise.resolve(json({ accessToken: 'full-token', mfaRequired: false }));
      }
      return Promise.resolve(json({}));
    });
    renderAt('/mfa-enrol');

    await user.type(await screen.findByLabelText('Current password'), 'secret passphrase');
    await user.click(screen.getByRole('button', { name: 'Start setup' }));
    expect(await screen.findByDisplayValue('JBSWY3DPEHPK3PXP')).toBeInTheDocument();

    await user.type(screen.getByLabelText('Verification code'), '123456');
    await user.click(screen.getByRole('button', { name: 'Confirm' }));
    expect(await screen.findByText('AAAA111111')).toBeInTheDocument();
    expect(screen.getByText('BBBB222222')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Continue to CRM' }));
    expect(await screen.findByRole('heading', { name: 'Home' })).toBeInTheDocument();
    const calls = fetchSpy.mock.calls.map(([input, init]) => ({
      url: urlOf(input),
      method: init?.method ?? 'GET',
    }));
    expect(calls).toContainEqual({ url: '/api/v1/me/mfa', method: 'POST' });
    expect(calls).toContainEqual({ url: '/api/v1/auth/refresh', method: 'POST' });
  });
});
