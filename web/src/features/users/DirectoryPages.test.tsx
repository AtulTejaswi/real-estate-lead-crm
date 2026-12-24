import { render, screen, waitFor, within } from '@testing-library/react';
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

function bodyOf(body: BodyInit | null | undefined): string {
  return typeof body === 'string' ? body : '';
}

const team = { id: 'team-1', name: 'Sales', memberCount: 2, active: true };
const sampleUser = {
  id: 'user-1',
  email: 'agent@acme.test',
  name: 'Ravi Kumar',
  phone: null,
  role: 'AGENT',
  teamId: 'team-1',
  teamName: 'Sales',
  status: 'ACTIVE',
  mfaEnabled: false,
  lastLoginAt: null,
  activationLink: null,
  createdAt: '2026-12-24T00:00:00Z',
  updatedAt: '2026-12-24T00:00:00Z',
  version: 0,
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

describe('Users and teams pages', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
  });

  it('lists users and sends an invitation', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url.startsWith('/api/v1/teams') && method === 'GET') return Promise.resolve(json([team]));
      if (url.startsWith('/api/v1/users') && method === 'POST') {
        return Promise.resolve(
          json(
            {
              ...sampleUser,
              id: 'user-2',
              name: 'New Person',
              email: 'new@acme.test',
              status: 'INVITED',
              activationLink: 'http://localhost:5173/accept-invitation?token=abc',
              version: 0,
            },
            201,
          ),
        );
      }
      return Promise.resolve(
        json({
          items: [sampleUser],
          page: { page: 0, size: 20, totalElements: 1, totalPages: 1 },
        }),
      );
    });
    renderAt('/users');

    expect(await screen.findByText('Ravi Kumar')).toBeInTheDocument();
    expect(screen.getByText('agent@acme.test')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Invite user' }));
    const form = screen.getByRole('form', { name: 'Invite user' });
    await user.type(within(form).getByLabelText('Name'), 'New Person');
    await user.type(within(form).getByLabelText('Email'), 'new@acme.test');
    await user.selectOptions(within(form).getByLabelText('Team'), 'team-1');
    await user.click(within(form).getByRole('button', { name: 'Send invitation' }));

    expect(await screen.findByText(/accept-invitation\?token=abc/)).toBeInTheDocument();
    const inviteCall = fetchSpy.mock.calls.find(
      ([input, init]) => urlOf(input) === '/api/v1/users' && init?.method === 'POST',
    );
    expect(inviteCall).toBeDefined();
    expect(JSON.parse(bodyOf(inviteCall?.[1]?.body))).toEqual({
      name: 'New Person',
      email: 'new@acme.test',
      role: 'AGENT',
      teamId: 'team-1',
    });
  });

  it('deactivates a user with a reassignment choice', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const admin = {
      ...sampleUser,
      id: 'user-2',
      name: 'Second Person',
      email: 'second@acme.test',
      role: 'ADMIN',
    };
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url.startsWith('/api/v1/teams') && method === 'GET') return Promise.resolve(json([team]));
      if (url === '/api/v1/users/user-1/deactivate' && method === 'POST') {
        return Promise.resolve(json({ ...sampleUser, status: 'DEACTIVATED', version: 1 }));
      }
      return Promise.resolve(
        json({
          items: [sampleUser, admin],
          page: { page: 0, size: 20, totalElements: 2, totalPages: 1 },
        }),
      );
    });
    renderAt('/users');

    expect(await screen.findByText('Ravi Kumar')).toBeInTheDocument();
    const firstDeactivate = screen.getAllByRole('button', { name: 'Deactivate' })[0];
    expect(firstDeactivate).toBeDefined();
    if (!firstDeactivate) return;
    await user.click(firstDeactivate);
    const form = screen.getByRole('form', { name: 'Deactivate user' });
    await user.selectOptions(within(form).getByLabelText('Reassign open work to'), 'user-2');
    await user.click(within(form).getByRole('button', { name: 'Confirm deactivate' }));

    await waitFor(() => {
      expect(
        fetchSpy.mock.calls.some(([input]) => urlOf(input) === '/api/v1/users/user-1/deactivate'),
      ).toBe(true);
    });
    const call = fetchSpy.mock.calls.find(
      ([input]) => urlOf(input) === '/api/v1/users/user-1/deactivate',
    );
    expect(call?.[1]?.method).toBe('POST');
    expect((call?.[1]?.headers as Record<string, string>)['If-Match']).toBe('"0"');
    expect(JSON.parse(bodyOf(call?.[1]?.body))).toEqual({ reassignToUserId: 'user-2' });
    expect(screen.queryByRole('form', { name: 'Deactivate user' })).not.toBeInTheDocument();
  });

  it('creates, renames and deletes a team', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((_input, init) => {
      const method = init?.method ?? 'GET';
      if (method === 'GET') return Promise.resolve(json([team]));
      if (method === 'POST') return Promise.resolve(json(team, 201));
      if (method === 'PATCH') return Promise.resolve(json({ ...team, name: 'Field' }));
      if (method === 'DELETE') return Promise.resolve(new Response(null, { status: 204 }));
      return Promise.resolve(json({}));
    });
    renderAt('/teams');

    expect(await screen.findByDisplayValue('Sales')).toBeInTheDocument();
    const createForm = screen.getByRole('form', { name: 'Create team' });
    await user.type(within(createForm).getByLabelText('Team name'), 'Field');
    await user.click(within(createForm).getByRole('button', { name: 'Create team' }));

    const renameInput = await screen.findByLabelText('Team name Sales');
    await user.clear(renameInput);
    await user.type(renameInput, 'Field');
    await user.click(screen.getByRole('button', { name: 'Rename' }));
    await user.click(screen.getByRole('button', { name: 'Delete' }));

    const calls = fetchSpy.mock.calls.map(([input, init]) => ({
      url: urlOf(input),
      method: init?.method ?? 'GET',
    }));
    expect(calls).toContainEqual({ url: '/api/v1/teams', method: 'POST' });
    expect(calls).toContainEqual({ url: '/api/v1/teams/team-1', method: 'PATCH' });
    expect(calls).toContainEqual({ url: '/api/v1/teams/team-1', method: 'DELETE' });
  });
});
