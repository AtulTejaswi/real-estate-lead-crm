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

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

const source = { id: 'source-1', name: 'Website', active: true, sortOrder: 0 };
const stage = {
  id: 'stage-1',
  name: 'New',
  category: 'OPEN',
  sortOrder: 0,
  active: true,
  requiresLostReason: false,
  leadCount: 1,
};
const leadSummary = {
  id: 'lead-1',
  leadNumber: 'L-000001',
  name: 'Ravi Kumar',
  phone: '+919876543210',
  email: null,
  stage: { id: 'stage-1', name: 'New', category: 'OPEN' },
  source: { id: 'source-1', name: 'Website' },
  assignedUser: null,
  priority: 'MEDIUM',
  nextFollowUpAt: null,
  doNotContact: false,
  archivedAt: null,
  createdAt: '2026-12-24T00:00:00Z',
  updatedAt: '2026-12-24T00:00:00Z',
  version: 0,
};
const leadDetail = {
  ...leadSummary,
  phoneRaw: '9876543210',
  alternatePhone: null,
  location: 'Pune',
  propertyTypeId: null,
  budgetMin: null,
  budgetMax: null,
  currency: 'INR',
  notes: 'Looking for a 2 BHK',
  requirementBhk: '2',
  requirementArea: null,
  purpose: 'BUY',
  possessionTimeline: null,
  consentStatus: 'UNKNOWN',
  consentRecordedAt: null,
  lostReasonId: null,
  lostReasonNote: null,
  convertedAt: null,
  lostAt: null,
  tags: [],
  interestedPropertyIds: [],
};

describe('Leads pages', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
  });

  it('lists leads and warns about a duplicate before saving', async () => {
    const user = userEvent.setup();
    setAccessToken('agent-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'user-1', name: 'Ravi' }));
      if (url.startsWith('/api/v1/sources')) return Promise.resolve(json([source]));
      if (url.startsWith('/api/v1/stages')) return Promise.resolve(json([stage]));
      if (url === '/api/v1/leads/duplicate-check' && method === 'POST') {
        return Promise.resolve(
          json({
            duplicateExists: true,
            matches: [
              { leadId: 'lead-9', leadNumber: 'L-000009', name: 'Other Lead', matchedOn: 'PHONE' },
            ],
            outOfScopeCount: 0,
          }),
        );
      }
      if (url === '/api/v1/leads' && method === 'POST') {
        return Promise.resolve(json({ ...leadDetail, id: 'lead-2', name: 'New Person' }, 201));
      }
      if (url.startsWith('/api/v1/leads') && method === 'GET') {
        return Promise.resolve(
          json({
            items: [leadSummary],
            page: { page: 0, size: 20, totalElements: 1, totalPages: 1 },
          }),
        );
      }
      return Promise.resolve(json({}));
    });

    renderAt('/leads');

    expect(await screen.findByText('Ravi Kumar')).toBeInTheDocument();
    expect(screen.getByRole('heading', { level: 1, name: 'Leads' })).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Add lead' }));
    const form = screen.getByRole('form', { name: 'Add lead' });
    await user.type(within(form).getByLabelText('Name'), 'New Person');
    await user.type(within(form).getByLabelText('Phone'), '9999999999');
    await user.selectOptions(within(form).getByLabelText('Source'), 'source-1');
    await user.click(within(form).getByRole('button', { name: 'Save lead' }));

    expect(await screen.findByRole('alert')).toHaveTextContent('A possible duplicate exists');
    expect(screen.getByRole('alert')).toHaveTextContent('L-000009');
    expect(
      fetchSpy.mock.calls.some(
        ([input, init]) => urlOf(input) === '/api/v1/leads' && init?.method === 'POST',
      ),
    ).toBe(false);

    await user.click(screen.getByRole('button', { name: 'Save anyway' }));

    expect(await screen.findByText(/Lead saved/)).toBeInTheDocument();
    const createCall = fetchSpy.mock.calls.find(
      ([input, init]) => urlOf(input) === '/api/v1/leads' && init?.method === 'POST',
    );
    expect(createCall).toBeDefined();
    const headers = createCall?.[1]?.headers as Record<string, string>;
    expect(headers['Idempotency-Key']).toBeTruthy();
    expect(JSON.parse(createCall?.[1]?.body as string)).toMatchObject({
      name: 'New Person',
      phone: '9999999999',
      sourceId: 'source-1',
    });
  });

  it('shows lead detail, warns for do-not-contact and saves an edit', async () => {
    const user = userEvent.setup();
    setAccessToken('agent-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'user-1', name: 'Ravi' }));
      if (url.startsWith('/api/v1/sources')) return Promise.resolve(json([source]));
      if (url.startsWith('/api/v1/stages')) return Promise.resolve(json([stage]));
      if (url.startsWith('/api/v1/lost-reasons')) return Promise.resolve(json([]));
      if (url.startsWith('/api/v1/users'))
        return Promise.resolve(
          json({ items: [], page: { page: 0, size: 100, totalElements: 0, totalPages: 0 } }),
        );
      if (url.startsWith('/api/v1/leads/lead-1/activities')) {
        return Promise.resolve(
          json({
            items: [
              {
                id: 'act-1',
                type: 'CREATED',
                actor: { id: 'user-1', name: 'Ravi Kumar' },
                occurredAt: '2026-12-24T00:00:00Z',
                summary: 'Lead created',
                details: {},
                priorActivityId: null,
              },
            ],
            nextCursor: null,
          }),
        );
      }
      if (url === '/api/v1/leads/lead-1' && method === 'PATCH') {
        return Promise.resolve(json({ ...leadDetail, name: 'Ravi K', version: 1 }));
      }
      if (url === '/api/v1/leads/lead-1') {
        return Promise.resolve(json({ ...leadDetail, doNotContact: true }));
      }
      return Promise.resolve(json({}));
    });

    renderAt('/leads/lead-1');

    expect(
      await screen.findByRole('heading', { level: 1, name: /Ravi Kumar/ }),
    ).toBeInTheDocument();
    expect(screen.getByRole('alert')).toHaveTextContent('Do not contact');
    expect(await screen.findByText(/Lead created/)).toBeInTheDocument();

    const form = screen.getByRole('form', { name: 'Edit lead' });
    const nameInput = within(form).getByLabelText('Name');
    await user.clear(nameInput);
    await user.type(nameInput, 'Ravi K');
    await user.click(within(form).getByRole('button', { name: 'Save changes' }));

    await waitFor(() => {
      const patchCall = fetchSpy.mock.calls.find(
        ([input, init]) => urlOf(input) === '/api/v1/leads/lead-1' && init?.method === 'PATCH',
      );
      expect(patchCall).toBeDefined();
      expect((patchCall?.[1]?.headers as Record<string, string>)['If-Match']).toBe('"0"');
    });
    expect(await screen.findByText('Lead saved.')).toBeInTheDocument();
  });
});
