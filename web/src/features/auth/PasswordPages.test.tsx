import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { afterEach, describe, expect, it, vi } from 'vitest';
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

describe('Forgot and reset password pages', () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it('shows the same message after a forgot-password request', async () => {
    const user = userEvent.setup();
    const fetchSpy = vi
      .spyOn(globalThis, 'fetch')
      .mockResolvedValue(new Response(null, { status: 202 }));
    renderAt('/forgot-password');

    await user.type(await screen.findByLabelText('Organisation'), 'acme-realty');
    await user.type(screen.getByLabelText('Email'), 'agent@acme.test');
    await user.click(screen.getByRole('button', { name: 'Send reset link' }));

    expect(
      await screen.findByText('If an account exists, we sent instructions.'),
    ).toBeInTheDocument();
    expect(fetchSpy).toHaveBeenCalledWith(
      '/api/v1/auth/password/forgot',
      expect.objectContaining({
        method: 'POST',
        body: JSON.stringify({ organizationSlug: 'acme-realty', email: 'agent@acme.test' }),
      }),
    );
  });

  it('says the reset link is invalid when the token is missing', async () => {
    renderAt('/reset-password');

    expect(await screen.findByText(/This link is no longer valid/)).toBeInTheDocument();
  });

  it('resets the password with a valid token and password', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(new Response(null, { status: 204 }));
    renderAt('/reset-password?token=abc123');

    await user.type(
      await screen.findByLabelText('New password'),
      'another long unique passphrase 77',
    );
    await user.type(screen.getByLabelText('Confirm password'), 'another long unique passphrase 77');
    await user.click(screen.getByRole('button', { name: 'Set password' }));

    expect(await screen.findByText(/Password updated/)).toBeInTheDocument();
  });

  it('rejects a weak password response from the API', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(new Response(null, { status: 422 }));
    renderAt('/reset-password?token=abc123');

    await user.type(await screen.findByLabelText('New password'), 'passwordpassword');
    await user.type(screen.getByLabelText('Confirm password'), 'passwordpassword');
    await user.click(screen.getByRole('button', { name: 'Set password' }));

    expect(await screen.findByText(/too weak or too common/)).toBeInTheDocument();
  });
});
