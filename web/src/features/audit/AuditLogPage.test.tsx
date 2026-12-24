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

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

function event(id: string, action: string, actorName: string) {
  return {
    id,
    occurredAt: '2026-12-24T10:00:00Z',
    actor: { id: 'actor-1', name: actorName, type: 'USER' },
    action,
    entityType: 'user_account',
    entityId: 'entity-1',
    ip: '10.0.0.5',
    traceId: 'trace-1',
    details: { role: 'AGENT' },
  };
}

describe('Audit log page', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
  });

  it('lists audit events and loads the next page with the cursor', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
      const url = urlOf(input);
      if (url.includes('cursor=cursor-2')) {
        return Promise.resolve(
          json({ items: [event('event-2', 'TEAM_CREATED', 'System')], nextCursor: null }),
        );
      }
      return Promise.resolve(
        json({
          items: [event('event-1', 'USER_DEACTIVATED', 'Asha Rao')],
          nextCursor: 'cursor-2',
        }),
      );
    });
    renderAt('/audit');

    expect(await screen.findByText('USER_DEACTIVATED')).toBeInTheDocument();
    expect(screen.getByText(/Asha Rao/)).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Load more' }));
    expect(await screen.findByText('TEAM_CREATED')).toBeInTheDocument();
    expect(screen.getByText('USER_DEACTIVATED')).toBeInTheDocument();

    const firstCall = fetchSpy.mock.calls.find(([input]) =>
      urlOf(input).startsWith('/api/v1/audit-events'),
    );
    expect(firstCall).toBeDefined();
    if (!firstCall) return;
    const [firstInput, firstInit] = firstCall;
    expect(urlOf(firstInput)).toBe('/api/v1/audit-events?limit=50');
    const firstHeaders = firstInit?.headers as Record<string, string> | undefined;
    expect(firstHeaders?.Authorization).toBe('Bearer admin-token');
  });

  it('applies filters to the query and shows a forbidden message for non-admins', async () => {
    const user = userEvent.setup();
    setAccessToken('manager-token');
    let auditRequests = 0;
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
      if (urlOf(input) === '/api/v1/me') {
        return Promise.resolve(json({ id: 'manager-1' }));
      }
      auditRequests += 1;
      if (auditRequests === 1) {
        return Promise.resolve(json({ detail: 'Only an Admin can read the audit log.' }, 403));
      }
      return Promise.resolve(json({ items: [], nextCursor: null }));
    });
    renderAt('/audit');

    expect(await screen.findByText('Only an Admin can view the audit log.')).toBeInTheDocument();

    await user.type(screen.getByLabelText('Action'), 'USER_UPDATED');
    await user.type(screen.getByLabelText('Entity type'), 'user_account');
    await user.click(screen.getByRole('button', { name: 'Apply filters' }));

    const filterCall = fetchSpy.mock.calls.find(([input]) => urlOf(input).includes('action='));
    expect(filterCall).toBeDefined();
    if (!filterCall) return;
    const calledUrl = urlOf(filterCall[0]);
    expect(calledUrl).toContain('action=USER_UPDATED');
    expect(calledUrl).toContain('entityType=user_account');
  });
});
