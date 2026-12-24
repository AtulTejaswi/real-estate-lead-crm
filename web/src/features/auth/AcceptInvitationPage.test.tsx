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

describe('Accept invitation page', () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it('says the invitation link is invalid when the token is missing', async () => {
    renderAt('/accept-invitation');
    expect(await screen.findByText(/This link is no longer valid/)).toBeInTheDocument();
  });

  it('activates the account with a token and valid password', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(new Response(null, { status: 204 }));
    renderAt('/accept-invitation?token=invite-token');

    await user.type(
      await screen.findByLabelText('New password'),
      'another long unique passphrase 77',
    );
    await user.type(screen.getByLabelText('Confirm password'), 'another long unique passphrase 77');
    await user.click(screen.getByRole('button', { name: 'Activate account' }));

    expect(await screen.findByText(/Account activated/)).toBeInTheDocument();
  });

  it('shows the weak password message from the API', async () => {
    const user = userEvent.setup();
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(new Response(null, { status: 422 }));
    renderAt('/accept-invitation?token=invite-token');

    await user.type(await screen.findByLabelText('New password'), 'shortpassword');
    await user.type(screen.getByLabelText('Confirm password'), 'shortpassword');
    await user.click(screen.getByRole('button', { name: 'Activate account' }));

    expect(await screen.findByText(/too weak or too common/)).toBeInTheDocument();
  });
});
