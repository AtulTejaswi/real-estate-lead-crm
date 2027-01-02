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

  it('offers an Open in app link that keeps the token and the web form', async () => {
    renderAt('/accept-invitation?token=invite-token-123');
    const link = await screen.findByRole('link', { name: 'Open in app' });
    expect(link).toHaveAttribute(
      'href',
      'realestatecrm://app/accept-invitation?token=invite-token-123',
    );
    expect(screen.getByLabelText('New password')).toBeInTheDocument();
  });

  it('does not show an Open in app link when the token is missing', async () => {
    renderAt('/accept-invitation');
    expect(await screen.findByText(/This link is no longer valid/)).toBeInTheDocument();
    expect(screen.queryByRole('link', { name: 'Open in app' })).toBeNull();
  });

  it('activates the account, starts a session and lands on Home', async () => {
    const user = userEvent.setup();
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
      const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
      if (url.includes('/auth/invitations/accept')) {
        return Promise.resolve(
          new Response(
            JSON.stringify({
              mfaRequired: false,
              accessToken: 'invite-session',
              tokenType: 'Bearer',
              expiresIn: 600,
              user: {
                id: 'u-1',
                email: 'agent@acme.test',
                name: 'New Agent',
                role: 'AGENT',
                mfaEnabled: false,
                mfaRequired: false,
              },
            }),
            { status: 200, headers: { 'Content-Type': 'application/json' } },
          ),
        );
      }
      return Promise.resolve(
        new Response(JSON.stringify({ items: [], page: { totalElements: 0 } }), {
          status: 200,
          headers: { 'Content-Type': 'application/json' },
        }),
      );
    });
    renderAt('/accept-invitation?token=invite-token');

    await user.type(
      await screen.findByLabelText('New password'),
      'another long unique passphrase 77',
    );
    await user.type(screen.getByLabelText('Confirm password'), 'another long unique passphrase 77');
    await user.click(screen.getByRole('button', { name: 'Activate account' }));

    expect(await screen.findByRole('heading', { level: 1, name: 'Home' })).toBeInTheDocument();
    const acceptCall = fetchSpy.mock.calls.find(([input]) => {
      const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
      return url.includes('/auth/invitations/accept');
    });
    expect(acceptCall).toBeDefined();
    const headers = new Headers(acceptCall?.[1]?.headers);
    expect(headers.get('X-Client-Type')).toBe('web');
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
