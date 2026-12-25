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

  it('moves a lead on the board and asks for a lost reason when required', async () => {
    const user = userEvent.setup();
    setAccessToken('agent-token');
    const wonStage = {
      id: 'stage-won',
      name: 'Converted',
      category: 'WON',
      sortOrder: 1,
      active: true,
      requiresLostReason: false,
      leadCount: 0,
    };
    const lostStage = {
      id: 'stage-lost',
      name: 'Lost',
      category: 'LOST',
      sortOrder: 2,
      active: true,
      requiresLostReason: true,
      leadCount: 0,
    };
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'user-1', name: 'Ravi' }));
      if (url.startsWith('/api/v1/sources')) return Promise.resolve(json([source]));
      if (url.startsWith('/api/v1/stages'))
        return Promise.resolve(json([stage, wonStage, lostStage]));
      if (url.startsWith('/api/v1/lost-reasons'))
        return Promise.resolve(
          json([{ id: 'reason-1', name: 'Budget', active: true, sortOrder: 0 }]),
        );
      if (url === '/api/v1/leads/lead-1/stage' && method === 'POST') {
        return Promise.resolve(json({ ...leadDetail, stage: wonStage }));
      }
      if (url.startsWith('/api/v1/leads') && method === 'GET') {
        return Promise.resolve(
          json({
            items: [leadSummary],
            page: { page: 0, size: 100, totalElements: 1, totalPages: 1 },
          }),
        );
      }
      return Promise.resolve(json({}));
    });

    renderAt('/leads');
    expect(await screen.findByText('Ravi Kumar')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Board' }));
    const newColumn = await screen.findByRole('region', { name: 'New column' });
    expect(within(newColumn).getByText('Ravi Kumar')).toBeInTheDocument();
    expect(screen.getByRole('region', { name: 'Converted column' })).toBeInTheDocument();

    await user.selectOptions(
      within(newColumn).getByLabelText('Move Ravi Kumar to stage'),
      'stage-won',
    );
    expect(await screen.findByText(/Moved Ravi Kumar to Converted/)).toBeInTheDocument();
    const wonCall = fetchSpy.mock.calls.find(
      ([input, init]) => urlOf(input) === '/api/v1/leads/lead-1/stage' && init?.method === 'POST',
    );
    expect(wonCall).toBeDefined();
    expect((wonCall?.[1]?.headers as Record<string, string>)['If-Match']).toBe('"0"');
    expect(JSON.parse(wonCall?.[1]?.body as string)).toMatchObject({ stageId: 'stage-won' });

    const columnAfter = screen.getByRole('region', { name: 'New column' });
    await user.selectOptions(
      within(columnAfter).getByLabelText('Move Ravi Kumar to stage'),
      'stage-lost',
    );
    const moveForm = screen.getByRole('form', { name: 'Move lead to Lost' });
    await user.selectOptions(within(moveForm).getByLabelText('Lost reason'), 'reason-1');
    await user.type(within(moveForm).getByLabelText('Lost reason note'), 'Too expensive');
    await user.click(within(moveForm).getByRole('button', { name: 'Confirm move' }));

    await waitFor(() => {
      const lostCall = fetchSpy.mock.calls.find(
        ([input, init]) =>
          urlOf(input) === '/api/v1/leads/lead-1/stage' &&
          init?.method === 'POST' &&
          (init?.body as string).includes('stage-lost'),
      );
      expect(lostCall).toBeDefined();
      expect(JSON.parse(lostCall?.[1]?.body as string)).toMatchObject({
        stageId: 'stage-lost',
        lostReasonId: 'reason-1',
        lostReasonNote: 'Too expensive',
      });
    });
  });

  it('shows a conflict notice on the board card after a concurrent move', async () => {
    const user = userEvent.setup();
    setAccessToken('agent-token');
    const wonStage = {
      id: 'stage-won',
      name: 'Converted',
      category: 'WON',
      sortOrder: 1,
      active: true,
      requiresLostReason: false,
      leadCount: 0,
    };
    vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'user-1', name: 'Ravi' }));
      if (url.startsWith('/api/v1/sources')) return Promise.resolve(json([source]));
      if (url.startsWith('/api/v1/stages')) return Promise.resolve(json([stage, wonStage]));
      if (url.startsWith('/api/v1/lost-reasons')) return Promise.resolve(json([]));
      if (url === '/api/v1/leads/lead-1/stage' && method === 'POST') {
        return Promise.resolve(
          json({ code: 'RECORD_CHANGED', detail: 'The record changed.' }, 412),
        );
      }
      if (url.startsWith('/api/v1/leads') && method === 'GET') {
        return Promise.resolve(
          json({
            items: [leadSummary],
            page: { page: 0, size: 100, totalElements: 1, totalPages: 1 },
          }),
        );
      }
      return Promise.resolve(json({}));
    });

    renderAt('/leads');
    expect(await screen.findByText('Ravi Kumar')).toBeInTheDocument();
    await user.click(screen.getByRole('button', { name: 'Board' }));
    const newColumn = await screen.findByRole('region', { name: 'New column' });
    await user.selectOptions(
      within(newColumn).getByLabelText('Move Ravi Kumar to stage'),
      'stage-won',
    );

    const alert = await screen.findByRole('alert');
    expect(alert).toHaveTextContent(/changed since you loaded/i);
    expect(within(alert).getByRole('button', { name: 'Reload board' })).toBeInTheDocument();
  });
});
