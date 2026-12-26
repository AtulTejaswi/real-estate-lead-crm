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

const period = { from: '2026-12-01', to: '2026-12-25' };

const dashboard = {
  period,
  timezone: 'Asia/Kolkata',
  activeLeads: 3,
  newLeads: { total: 5, imported: 1 },
  dueToday: 1,
  overdue: 1,
  siteVisits: { total: 3, completed: 1, noShow: 1, cancelled: 0, rescheduled: 0, scheduled: 1 },
  conversions: 2,
  lost: 1,
  conversionRate: 0.2,
  firstResponseMinutesMedian: 45,
  followUpDisciplineRate: 0.5,
};

const bySource = {
  period,
  timezone: 'Asia/Kolkata',
  items: [
    {
      sourceId: 'source-1',
      sourceName: 'Website',
      newLeads: 3,
      conversions: 2,
      lost: 0,
      conversionRate: 0.667,
    },
  ],
};

const byStage = {
  timezone: 'Asia/Kolkata',
  items: [
    { stageId: 'stage-1', stageName: 'New', category: 'OPEN', leadCount: 3 },
    { stageId: 'stage-2', stageName: 'Converted', category: 'WON', leadCount: 2 },
  ],
};

const trend = {
  period,
  timezone: 'Asia/Kolkata',
  points: [{ month: '2026-12', newLeads: 5, conversions: 2, lost: 1, conversionRate: 0.4 }],
};

const conversion = {
  period,
  timezone: 'Asia/Kolkata',
  cohorts: [{ month: '2026-12', created: 5, won: 1, conversionRate: 0.2 }],
};

const agents = {
  period,
  timezone: 'Asia/Kolkata',
  items: [
    {
      userId: 'user-1',
      name: 'Ravi Kumar',
      activeLeads: 1,
      newLeads: 2,
      followUpsCompleted: 3,
      followUpDisciplineRate: 0.5,
      visitsCompleted: 1,
      conversions: 2,
      firstResponseMinutesMedian: 45,
    },
  ],
};

function mockReports(agentStatus: number) {
  return vi.spyOn(globalThis, 'fetch').mockImplementation((input) => {
    const url = urlOf(input);
    if (url === '/api/v1/me') return Promise.resolve(json({ id: 'user-1', name: 'Ravi' }));
    if (url.startsWith('/api/v1/reports/dashboard')) return Promise.resolve(json(dashboard));
    if (url.startsWith('/api/v1/reports/by-source')) return Promise.resolve(json(bySource));
    if (url.startsWith('/api/v1/reports/by-stage')) return Promise.resolve(json(byStage));
    if (url.startsWith('/api/v1/reports/trend')) return Promise.resolve(json(trend));
    if (url.startsWith('/api/v1/reports/conversion')) return Promise.resolve(json(conversion));
    if (url.startsWith('/api/v1/reports/agents')) {
      return Promise.resolve(
        agentStatus === 200
          ? json(agents)
          : json({ code: 'FORBIDDEN', detail: 'Agents cannot view agent reports.' }, agentStatus),
      );
    }
    return Promise.resolve(json({}));
  });
}

describe('Reports page', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
  });

  it('shows dashboard figures and report tables and applies a period', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const fetchSpy = mockReports(200);

    renderAt('/reports');
    expect(await screen.findByRole('heading', { level: 1, name: 'Reports' })).toBeInTheDocument();
    const figures = await screen.findByLabelText('Dashboard figures');
    expect(figures).toHaveTextContent('Active leads: 3');
    expect(figures).toHaveTextContent('New leads: 5');
    expect(figures).toHaveTextContent('imported 1');
    expect(figures).toHaveTextContent('Conversion rate: 20%');
    expect(figures).toHaveTextContent('First response time (median): 45.0 min');
    expect(figures).toHaveTextContent('Follow-up discipline: 50%');

    const stageTable = screen.getByRole('table', { name: 'Leads by stage' });
    expect(within(stageTable).getByText('New')).toBeInTheDocument();
    expect(within(stageTable).getByText('Converted')).toBeInTheDocument();
    const sourceTable = screen.getByRole('table', { name: 'Leads by source' });
    expect(sourceTable).toHaveTextContent('Website');
    expect(sourceTable).toHaveTextContent('66.7%');
    const agentTable = screen.getByRole('table', { name: 'Agent performance' });
    expect(agentTable).toHaveTextContent('Ravi Kumar');
    expect(agentTable).toHaveTextContent('45.0 min');

    const periodForm = screen.getByRole('form', { name: 'Report period' });
    await user.type(within(periodForm).getByLabelText('From'), '2026-12-01');
    await user.type(within(periodForm).getByLabelText('To'), '2026-12-25');
    await user.click(within(periodForm).getByRole('button', { name: 'Apply period' }));

    await waitFor(() => {
      expect(
        fetchSpy.mock.calls.some(
          ([input]) => urlOf(input) === '/api/v1/reports/dashboard?from=2026-12-01&to=2026-12-25',
        ),
      ).toBe(true);
    });
  });

  it('tells an agent that agent performance is restricted', async () => {
    setAccessToken('agent-token');
    mockReports(403);

    renderAt('/reports');
    expect(
      await screen.findByText('Agent performance is available to Admins and Managers.'),
    ).toBeInTheDocument();
    expect(screen.queryByRole('table', { name: 'Agent performance' })).not.toBeInTheDocument();
    expect(await screen.findByLabelText('Dashboard figures')).toHaveTextContent('Active leads: 3');
  });
});
