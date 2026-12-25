import { fireEvent, render, screen, waitFor, within } from '@testing-library/react';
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

const leadSummary = {
  id: 'lead-1',
  leadNumber: 'L-000001',
  name: 'Ravi Kumar',
  phone: '+919876543210',
  email: null,
  stage: { id: 'stage-1', name: 'New', category: 'OPEN' },
  source: null,
  assignedUser: null,
  priority: 'MEDIUM',
  nextFollowUpAt: null,
  doNotContact: false,
  archivedAt: null,
  createdAt: '2026-12-24T00:00:00Z',
  updatedAt: '2026-12-24T00:00:00Z',
  version: 0,
};

function task(overrides: Record<string, unknown> = {}) {
  return {
    id: 'task-1',
    lead: { id: 'lead-1', name: 'Ravi Kumar', leadNumber: 'L-000001' },
    assignee: { id: 'agent-1', name: 'Ravi Kumar' },
    type: 'CALL',
    dueAt: '2026-12-25T10:00:00Z',
    status: 'OPEN',
    notes: null,
    outcome: null,
    completedAt: null,
    completedBy: null,
    cancelledReason: null,
    createdAt: '2026-12-24T00:00:00Z',
    updatedAt: '2026-12-24T00:00:00Z',
    version: 0,
    ...overrides,
  };
}

const page = (items: unknown[]) => ({
  items,
  page: { page: 0, size: 20, totalElements: items.length, totalPages: items.length > 0 ? 1 : 0 },
});

const visit = (overrides: Record<string, unknown> = {}) => ({
  id: 'visit-1',
  lead: { id: 'lead-1', name: 'Ravi Kumar', leadNumber: 'L-000001' },
  property: null,
  agent: { id: 'agent-1', name: 'Ravi Kumar' },
  scheduledAt: '2026-12-26T10:00:00Z',
  location: 'Pune site',
  status: 'SCHEDULED',
  notes: null,
  feedback: null,
  outcomeAt: null,
  createdAt: '2026-12-24T00:00:00Z',
  updatedAt: '2026-12-24T00:00:00Z',
  version: 0,
  ...overrides,
});

describe('Home, follow-ups and visits pages', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
  });

  it('Home shows overdue, today, visits, leads without next action and marks a notification read', async () => {
    const user = userEvent.setup();
    setAccessToken('agent-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'agent-1', name: 'Ravi' }));
      if (url.startsWith('/api/v1/notifications?') && method === 'GET') {
        return Promise.resolve(
          json(
            page([
              {
                id: 'n1',
                type: 'FOLLOW_UP_OVERDUE',
                title: 'Follow-up overdue',
                body: 'Follow-up overdue for Ravi Kumar (CALL)',
                entityType: 'FOLLOW_UP',
                entityId: 'task-1',
                readAt: null,
                createdAt: '2026-12-25T00:00:00Z',
              },
            ]),
          ),
        );
      }
      if (url === '/api/v1/notifications/n1/read' && method === 'POST') {
        return Promise.resolve(new Response(null, { status: 204 }));
      }
      if (url.startsWith('/api/v1/follow-ups?view=overdue')) {
        return Promise.resolve(json(page([task({ id: 'task-overdue' })])));
      }
      if (url.startsWith('/api/v1/follow-ups?view=today')) {
        return Promise.resolve(json(page([task({ id: 'task-today' })])));
      }
      if (url.startsWith('/api/v1/site-visits')) {
        return Promise.resolve(json(page([visit()])));
      }
      if (url.startsWith('/api/v1/leads')) {
        return Promise.resolve(json(page([leadSummary])));
      }
      return Promise.resolve(json({}));
    });

    renderAt('/home');

    expect(await screen.findByRole('heading', { level: 1, name: 'Home' })).toBeInTheDocument();
    expect(await screen.findByText('Follow-up overdue')).toBeInTheDocument();
    expect(screen.getByRole('list', { name: 'Overdue follow-ups' })).toHaveTextContent(
      'Ravi Kumar',
    );
    expect(screen.getByRole('list', { name: "Today's follow-ups" })).toHaveTextContent(
      'Ravi Kumar',
    );
    expect(screen.getByRole('list', { name: 'Upcoming visits' })).toHaveTextContent('Pune site');
    expect(screen.getByText('Open leads without a next action')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Mark read' }));
    await waitFor(() =>
      expect(
        fetchSpy.mock.calls.some(
          ([input, init]) =>
            urlOf(input) === '/api/v1/notifications/n1/read' && init?.method === 'POST',
        ),
      ).toBe(true),
    );
  });

  it('Follow-ups page switches views and completes a task with a next follow-up', async () => {
    const user = userEvent.setup();
    setAccessToken('agent-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') return Promise.resolve(json({ id: 'agent-1', name: 'Ravi' }));
      if (url.startsWith('/api/v1/leads')) return Promise.resolve(json(page([leadSummary])));
      if (url === '/api/v1/follow-ups/task-1/complete' && method === 'POST') {
        return Promise.resolve(
          json({
            task: task({ status: 'COMPLETED', outcome: 'Connected' }),
            nextTask: task({ id: 'task-2' }),
          }),
        );
      }
      if (url.startsWith('/api/v1/follow-ups?view=overdue')) {
        return Promise.resolve(json(page([task({ id: 'task-overdue', type: 'WHATSAPP' })])));
      }
      if (url.startsWith('/api/v1/follow-ups')) return Promise.resolve(json(page([task()])));
      return Promise.resolve(json({}));
    });

    renderAt('/follow-ups');

    expect(
      await screen.findByRole('heading', { level: 1, name: 'Follow-ups' }),
    ).toBeInTheDocument();
    expect(await screen.findByText(/Ravi Kumar/, { selector: 'a' })).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Overdue' }));
    await waitFor(() =>
      expect(
        fetchSpy.mock.calls.some(([input]) =>
          urlOf(input).startsWith('/api/v1/follow-ups?view=overdue'),
        ),
      ).toBe(true),
    );

    await user.click(screen.getByRole('button', { name: 'Today' }));
    await user.click(await screen.findByRole('button', { name: 'Complete' }));
    const form = screen.getByRole('form', { name: 'Complete follow-up' });
    await user.type(within(form).getByLabelText('Outcome'), 'Connected');
    await user.click(within(form).getByLabelText('Schedule the next follow-up'));
    fireEvent.change(within(form).getByLabelText('Next due time'), {
      target: { value: '2027-01-02T10:00' },
    });
    await user.click(within(form).getByRole('button', { name: 'Complete task' }));

    expect(await screen.findByText(/The next follow-up is scheduled/)).toBeInTheDocument();
    const completeCall = fetchSpy.mock.calls.find(
      ([input]) => urlOf(input) === '/api/v1/follow-ups/task-1/complete',
    );
    expect(completeCall).toBeDefined();
    const completeBody = JSON.parse(completeCall?.[1]?.body as string) as {
      outcome: string;
      scheduleNext?: { type: string; dueAt: string };
    };
    expect(completeBody.outcome).toBe('Connected');
    expect(completeBody.scheduleNext?.type).toBe('CALL');
    expect(completeBody.scheduleNext?.dueAt).toBe(new Date('2027-01-02T10:00').toISOString());
    expect(completeCall?.[1]?.headers).toMatchObject({ 'If-Match': '"0"' });
  });

  it('Visits page warns on agent overlap and records an outcome with If-Match', async () => {
    const user = userEvent.setup();
    setAccessToken('agent-token');
    let visitAttempts = 0;
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') {
        return Promise.resolve(json({ id: 'agent-1', name: 'Ravi Kumar', role: 'AGENT' }));
      }
      if (url.startsWith('/api/v1/leads')) return Promise.resolve(json(page([leadSummary])));
      if (url.startsWith('/api/v1/users')) {
        return Promise.resolve(
          json(
            page([
              {
                id: 'agent-1',
                email: 'agent@acme.test',
                name: 'Ravi Kumar',
                phone: null,
                role: 'AGENT',
                teamId: null,
                teamName: null,
                status: 'ACTIVE',
                mfaEnabled: false,
                lastLoginAt: null,
                activationLink: null,
                createdAt: '2026-12-24T00:00:00Z',
                updatedAt: '2026-12-24T00:00:00Z',
                version: 0,
              },
            ]),
          ),
        );
      }
      if (url === '/api/v1/site-visits' && method === 'POST') {
        visitAttempts += 1;
        if (visitAttempts === 1) {
          return Promise.resolve(
            json(
              {
                type: 'about:blank',
                title: 'Unprocessable Entity',
                status: 422,
                detail: 'The agent has another visit at this time. Set confirmOverlap=true.',
                code: 'AGENT_TIME_OVERLAP',
              },
              422,
            ),
          );
        }
        return Promise.resolve(json(visit({ id: 'visit-new' }), 201));
      }
      if (url === '/api/v1/site-visits/visit-1/outcome' && method === 'POST') {
        return Promise.resolve(
          json(
            visit({
              status: 'NO_SHOW',
              feedback: 'Did not come',
              outcomeAt: '2026-12-26T11:00:00Z',
            }),
          ),
        );
      }
      if (url.startsWith('/api/v1/site-visits')) return Promise.resolve(json(page([visit()])));
      return Promise.resolve(json({}));
    });

    renderAt('/visits');

    expect(await screen.findByRole('heading', { level: 1, name: 'Visits' })).toBeInTheDocument();
    expect(await screen.findByText('Pune site')).toBeInTheDocument();

    const form = screen.getByRole('form', { name: 'Schedule site visit' });
    expect(await within(form).findByLabelText('Agent')).toHaveValue('agent-1');
    fireEvent.change(within(form).getByLabelText('Time'), {
      target: { value: '2027-01-05T10:00' },
    });
    await user.type(within(form).getByLabelText('Location'), 'Baner site');
    await user.click(within(form).getByRole('button', { name: 'Schedule visit' }));

    const warning = await screen.findByRole('alert');
    expect(warning).toHaveTextContent('The agent has another visit at this time');
    await user.click(within(warning).getByRole('button', { name: 'Schedule anyway' }));

    await waitFor(() => expect(visitAttempts).toBe(2));
    const createCalls = fetchSpy.mock.calls.filter(
      ([input, init]) => urlOf(input) === '/api/v1/site-visits' && init?.method === 'POST',
    );
    const secondBody = JSON.parse(createCalls[1]?.[1]?.body as string) as {
      confirmOverlap?: boolean;
      agentId?: string;
    };
    expect(secondBody.confirmOverlap).toBe(true);
    expect(secondBody.agentId).toBe('agent-1');

    await user.click(await screen.findByRole('button', { name: 'Record outcome' }));
    const outcomeForm = screen.getByRole('form', { name: 'Record visit outcome' });
    await user.selectOptions(within(outcomeForm).getByLabelText('Outcome'), 'NO_SHOW');
    await user.type(within(outcomeForm).getByLabelText('Feedback'), 'Did not come');
    await user.click(within(outcomeForm).getByRole('button', { name: 'Save outcome' }));

    expect(await screen.findByText('Visit outcome recorded.')).toBeInTheDocument();
    const outcomeCall = fetchSpy.mock.calls.find(
      ([input]) => urlOf(input) === '/api/v1/site-visits/visit-1/outcome',
    );
    expect(outcomeCall?.[1]?.headers).toMatchObject({ 'If-Match': '"0"' });
    const outcomeBody = JSON.parse(outcomeCall?.[1]?.body as string) as { outcome: string };
    expect(outcomeBody.outcome).toBe('NO_SHOW');
  });
});
