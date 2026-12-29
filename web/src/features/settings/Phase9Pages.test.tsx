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

function json(body: unknown, status = 200, headers: Record<string, string> = {}) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json', ...headers },
  });
}

function bodyJson(init?: RequestInit): Record<string, unknown> {
  const body = init?.body;
  return JSON.parse(typeof body === 'string' ? body : '{}') as Record<string, unknown>;
}

const baseSettings = {
  businessName: 'Acme Realty',
  logoAttachmentId: null,
  timezone: 'Asia/Kolkata',
  currency: 'INR',
  retentionMonths: 36,
  roundRobinScope: 'OFF',
  lostRequiresReason: false,
  supportContact: null,
  helpText: null,
  version: 2,
};

const requestItem = {
  id: 'req-1',
  type: 'ACCESS',
  status: 'RECEIVED',
  subjectName: 'Existing Person',
  subjectPhone: null,
  subjectEmail: null,
  details: null,
  outcome: null,
  handledBy: null,
  dueAt: '2027-01-25T00:00:00Z',
  completedAt: null,
  createdAt: '2026-12-26T00:00:00Z',
  updatedAt: '2026-12-26T00:00:00Z',
  version: 0,
};

function mockAdminApi() {
  let settings = { ...baseSettings };
  const requests: Array<Record<string, unknown>> = [{ ...requestItem }];
  const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
    const url = urlOf(input);
    const method = init?.method ?? 'GET';
    if (url === '/api/v1/me') return Promise.resolve(json({ id: 'admin-1', name: 'Asha Rao' }));
    if (url === '/api/v1/settings' && method === 'GET') {
      return Promise.resolve(json(settings, 200, { ETag: `"${settings.version}"` }));
    }
    if (url === '/api/v1/settings' && method === 'PATCH') {
      const patch = bodyJson(init);
      settings = { ...settings, ...patch, version: settings.version + 1 };
      return Promise.resolve(json(settings, 200, { ETag: `"${settings.version}"` }));
    }
    if (url.startsWith('/api/v1/privacy-requests?')) {
      return Promise.resolve(
        json({
          items: requests,
          page: { page: 0, size: 50, totalElements: requests.length, totalPages: 1 },
        }),
      );
    }
    if (url === '/api/v1/privacy-requests' && method === 'POST') {
      const body = bodyJson(init);
      requests.unshift({
        ...requestItem,
        id: 'req-2',
        type: body.type,
        status: 'RECEIVED',
        subjectName: body.subjectName,
        subjectPhone: body.subjectPhone,
        details: body.details,
        version: 0,
      });
      return Promise.resolve(json(requests[0], 201, { ETag: '"0"' }));
    }
    if (url.startsWith('/api/v1/privacy-requests/') && method === 'PATCH') {
      const id = url.split('/').pop();
      const body = bodyJson(init);
      const index = requests.findIndex((item) => item.id === id);
      const existing = requests[index];
      if (!existing) return Promise.resolve(json({}, 404));
      const updated = {
        ...existing,
        status: body.status,
        outcome: body.outcome,
        handledBy: { id: 'admin-1', name: 'Asha Rao' },
        version: Number(existing.version) + 1,
      };
      requests[index] = updated;
      return Promise.resolve(json(updated));
    }
    return Promise.resolve(json({}));
  });
  return fetchSpy;
}

describe('Phase 9 pages', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
  });

  it('saves settings and creates and updates a privacy request', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const fetchSpy = mockAdminApi();

    renderAt('/settings');
    expect(await screen.findByRole('heading', { level: 1, name: 'Settings' })).toBeInTheDocument();
    const settingsForm = await screen.findByRole('form', { name: 'Organisation settings' });
    expect(within(settingsForm).getByLabelText('Business name')).toHaveValue('Acme Realty');
    expect(within(settingsForm).getByLabelText('Retention months')).toHaveValue(36);

    await user.clear(within(settingsForm).getByLabelText('Retention months'));
    await user.type(within(settingsForm).getByLabelText('Retention months'), '24');
    await user.click(within(settingsForm).getByRole('button', { name: 'Save settings' }));
    expect(await screen.findByText('Settings saved.')).toBeInTheDocument();
    await waitFor(() => {
      const patchCall = fetchSpy.mock.calls.find(
        ([input, init]) => urlOf(input) === '/api/v1/settings' && init?.method === 'PATCH',
      );
      expect(patchCall).toBeDefined();
      const init = patchCall?.[1] as RequestInit;
      expect((init.headers as Record<string, string>)['If-Match']).toBe('"2"');
      expect(bodyJson(init)).toMatchObject({ retentionMonths: 24, currency: 'INR' });
    });

    const requestForm = screen.getByRole('form', { name: 'New privacy request' });
    await user.selectOptions(within(requestForm).getByLabelText('Type'), 'ERASURE');
    await user.type(within(requestForm).getByLabelText('Subject name'), 'New Person');
    await user.type(within(requestForm).getByLabelText('Subject phone'), '9876543210');
    await user.click(within(requestForm).getByRole('button', { name: 'Create privacy request' }));
    expect(await screen.findByText('Privacy request created.')).toBeInTheDocument();

    let table = await screen.findByRole('table', { name: 'Privacy requests' });
    expect(within(table).getByText('New Person')).toBeInTheDocument();
    expect(within(table).getByText('Existing Person')).toBeInTheDocument();

    await user.selectOptions(within(table).getByLabelText('Status for New Person'), 'COMPLETED');
    await user.type(within(table).getByLabelText('Outcome for New Person'), 'Erased');
    const rows = within(table).getAllByRole('row');
    const newPersonRow = rows.find((row) => row.textContent?.includes('New Person'));
    expect(newPersonRow).toBeDefined();
    await user.click(within(newPersonRow as HTMLElement).getByRole('button', { name: 'Update' }));
    expect(await screen.findByText('Privacy request updated.')).toBeInTheDocument();
    await waitFor(() => {
      const patchCall = fetchSpy.mock.calls.find(
        ([input, init]) =>
          urlOf(input) === '/api/v1/privacy-requests/req-2' && init?.method === 'PATCH',
      );
      expect(patchCall).toBeDefined();
      const init = patchCall?.[1] as RequestInit;
      expect((init.headers as Record<string, string>)['If-Match']).toBe('"0"');
      expect(bodyJson(init)).toEqual({ status: 'COMPLETED', outcome: 'Erased' });
    });
    table = screen.getByRole('table', { name: 'Privacy requests' });
    expect(within(table).getAllByText('COMPLETED').length).toBeGreaterThan(0);
  });

  it('tells a non-admin that settings are restricted', async () => {
    setAccessToken('agent-token');
    vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
      const url = urlOf(input);
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'agent-1', name: 'Ravi' }));
      if (url === '/api/v1/settings') {
        return Promise.resolve(
          json({ code: 'FORBIDDEN', detail: 'Only Admin can manage settings.' }, 403),
        );
      }
      return Promise.resolve(json({}));
    });

    renderAt('/settings');
    expect(await screen.findByText('Settings are available to Admins.')).toBeInTheDocument();
    expect(screen.queryByRole('form', { name: 'Organisation settings' })).not.toBeInTheDocument();
  });

  it('shows onboarding steps, support contact and the update notice on the help page', async () => {
    setAccessToken('agent-token');
    vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
      const url = urlOf(input);
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'agent-1', name: 'Ravi' }));
      if (url.startsWith('/api/v1/app-config?')) {
        return Promise.resolve(
          json({
            platform: 'WEB',
            minimumSupportedVersion: '0.2.0',
            latestVersion: '0.2.0',
            updateRequired: true,
            updateMessage: 'Please update the app to continue.',
            supportContact: 'help@acme.test',
            helpUrl: 'https://help.acme.test',
          }),
        );
      }
      return Promise.resolve(json({}));
    });

    renderAt('/help');
    expect(await screen.findByRole('heading', { level: 1, name: 'Help' })).toBeInTheDocument();
    expect(await screen.findByText('Please update the app to continue.')).toBeInTheDocument();
    expect(screen.getByText(/Open Home to see overdue items/)).toBeInTheDocument();
    expect(screen.getByText('help@acme.test')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'Open the help site' })).toHaveAttribute(
      'href',
      'https://help.acme.test',
    );
    expect(screen.getByRole('link', { name: 'account deletion' })).toHaveAttribute(
      'href',
      '/account-deletion',
    );
  });

  it('serves the public account deletion page without a session', async () => {
    const fetchSpy = vi.spyOn(globalThis, 'fetch');
    renderAt('/account-deletion');
    expect(
      await screen.findByRole('heading', { level: 1, name: 'Delete your account' }),
    ).toBeInTheDocument();
    expect(screen.getByText(/Open Profile/)).toBeInTheDocument();
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it('serves the public privacy policy page without a session', async () => {
    const fetchSpy = vi.spyOn(globalThis, 'fetch');
    renderAt('/privacy-policy');
    expect(
      await screen.findByRole('heading', { level: 1, name: 'Privacy policy' }),
    ).toBeInTheDocument();
    expect(screen.getByText(/encrypted at rest with AES-256-GCM/)).toBeInTheDocument();
    expect(fetchSpy).not.toHaveBeenCalled();
  });
});
