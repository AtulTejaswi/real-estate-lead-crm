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

function baseJob(overrides: Record<string, unknown> = {}) {
  return {
    id: 'imp-1',
    status: 'UPLOADED',
    columnMapping: {},
    totalRows: 2,
    validRows: null,
    errorRows: null,
    duplicateRows: null,
    importedRows: null,
    failureReason: null,
    errorFileAttachmentId: null,
    createdAt: '2026-12-25T00:00:00Z',
    startedAt: null,
    finishedAt: null,
    version: 0,
    ...overrides,
  };
}

describe('Phase 7 web screens', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    setAccessToken(null);
  });

  it('saves a view, runs a bulk action and exports leads to CSV', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') {
        return Promise.resolve(json({ id: 'user-1', name: 'Admin', role: 'ADMIN' }));
      }
      if (url.startsWith('/api/v1/sources')) return Promise.resolve(json([source]));
      if (url.startsWith('/api/v1/stages')) return Promise.resolve(json([stage]));
      if (url.startsWith('/api/v1/tags'))
        return Promise.resolve(json([{ id: 'tag-1', name: 'Hot', active: true }]));
      if (url.startsWith('/api/v1/users'))
        return Promise.resolve(
          json({
            items: [{ id: 'user-1', name: 'Admin', status: 'ACTIVE' }],
            page: { page: 0, size: 100, totalElements: 1, totalPages: 1 },
          }),
        );
      if (url.startsWith('/api/v1/saved-views') && method === 'GET') {
        return Promise.resolve(json([]));
      }
      if (url === '/api/v1/saved-views' && method === 'POST') {
        return Promise.resolve(
          json(
            {
              id: 'view-1',
              name: 'Hot leads',
              resource: 'LEADS',
              filters: { priority: 'HIGH' },
              sort: null,
              isDefault: false,
            },
            201,
          ),
        );
      }
      if (url === '/api/v1/leads/bulk' && method === 'POST') {
        return Promise.resolve(
          json({
            results: [{ leadId: 'lead-1', status: 'OK', code: null, message: null }],
            succeeded: 1,
            failed: 0,
          }),
        );
      }
      if (url === '/api/v1/exports' && method === 'POST') {
        return Promise.resolve(
          json(
            {
              id: 'export-1',
              resource: 'LEADS',
              status: 'COMPLETED',
              rowCount: 1,
              downloadUrl: '/api/v1/exports/export-1?org=o&expires=e&signature=s',
              downloadExpiresAt: '2026-12-25T00:15:00Z',
              failureReason: null,
              createdAt: '2026-12-25T00:00:00Z',
              startedAt: '2026-12-25T00:00:00Z',
              finishedAt: '2026-12-25T00:00:01Z',
            },
            202,
          ),
        );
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

    const viewForm = screen.getByRole('form', { name: 'Save current view' });
    await user.type(within(viewForm).getByLabelText('View name'), 'Hot leads');
    await user.click(within(viewForm).getByRole('button', { name: 'Save view' }));
    expect(await screen.findByText('Saved view created.')).toBeInTheDocument();
    expect(screen.getByRole('list', { name: 'Saved views' })).toHaveTextContent('Hot leads');

    await user.click(screen.getByLabelText('Select Ravi Kumar'));
    const bulkForm = await screen.findByRole('form', { name: 'Bulk actions' });
    await user.selectOptions(within(bulkForm).getByLabelText('Action'), 'ADD_TAGS');
    await user.selectOptions(within(bulkForm).getByLabelText('Tag'), 'tag-1');
    await user.click(within(bulkForm).getByRole('button', { name: 'Run bulk action' }));
    expect(
      await screen.findByText('Bulk action finished: 1 succeeded, 0 failed.'),
    ).toBeInTheDocument();
    const bulkCall = fetchSpy.mock.calls.find(
      ([input, init]) => urlOf(input) === '/api/v1/leads/bulk' && init?.method === 'POST',
    );
    expect(bulkCall).toBeDefined();
    expect((bulkCall?.[1]?.headers as Record<string, string>)['Idempotency-Key']).toBeTruthy();
    expect(JSON.parse(bulkCall?.[1]?.body as string)).toMatchObject({
      action: 'ADD_TAGS',
      leadIds: ['lead-1'],
      tagIds: ['tag-1'],
    });

    await user.click(screen.getByRole('button', { name: 'Export CSV' }));
    expect(await screen.findByRole('link', { name: 'Download export' })).toHaveAttribute(
      'href',
      '/api/v1/exports/export-1?org=o&expires=e&signature=s',
    );
    expect(screen.getByRole('status')).toHaveTextContent('Export ready.');
    const exportCall = fetchSpy.mock.calls.find(
      ([input, init]) => urlOf(input) === '/api/v1/exports' && init?.method === 'POST',
    );
    expect(exportCall).toBeDefined();
    expect(JSON.parse(exportCall?.[1]?.body as string)).toMatchObject({ resource: 'LEADS' });
  });

  it('runs the CSV import wizard and shows the result', async () => {
    const user = userEvent.setup();
    setAccessToken('admin-token');
    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation((input, init) => {
      const url = urlOf(input);
      const method = init?.method ?? 'GET';
      if (url === '/api/v1/me') {
        return Promise.resolve(json({ id: 'user-1', name: 'Admin', role: 'ADMIN' }));
      }
      if (url.startsWith('/api/v1/sources')) return Promise.resolve(json([source]));
      if (url === '/api/v1/imports' && method === 'POST') {
        return Promise.resolve(json(baseJob(), 201));
      }
      if (url === '/api/v1/imports/imp-1/mapping' && method === 'POST') {
        return Promise.resolve(json(baseJob({ status: 'MAPPED', version: 1 })));
      }
      if (url === '/api/v1/imports/imp-1/validate' && method === 'POST') {
        return Promise.resolve(
          json({
            job: baseJob({
              status: 'VALIDATED',
              totalRows: 2,
              validRows: 1,
              errorRows: 1,
              duplicateRows: 0,
              version: 2,
            }),
            sampleErrors: [
              {
                rowNumber: 3,
                columnName: 'phone',
                code: 'VALIDATION_FAILED',
                message: 'Phone number is not valid.',
              },
            ],
            duplicateSample: [],
          }),
        );
      }
      if (url === '/api/v1/imports/imp-1/commit' && method === 'POST') {
        return Promise.resolve(json(baseJob({ status: 'COMMITTING', version: 3 }), 202));
      }
      if (url === '/api/v1/imports/imp-1' && method === 'GET') {
        return Promise.resolve(
          json(
            baseJob({
              status: 'COMPLETED',
              totalRows: 2,
              validRows: 1,
              errorRows: 1,
              duplicateRows: 0,
              importedRows: 1,
              errorFileAttachmentId: 'att-1',
              version: 4,
            }),
          ),
        );
      }
      return Promise.resolve(json({}));
    });

    renderAt('/imports');
    expect(
      await screen.findByRole('heading', { level: 1, name: 'Import leads' }),
    ).toBeInTheDocument();

    const uploadForm = screen.getByRole('form', { name: 'Upload CSV' });
    const file = new File(['name,phone\nGood One,9876543210\nBad Row,123\n'], 'leads.csv', {
      type: 'text/csv',
    });
    await user.upload(within(uploadForm).getByLabelText('CSV file'), file);
    await user.click(within(uploadForm).getByRole('button', { name: 'Upload CSV' }));
    expect(await screen.findByText('CSV uploaded. Check the column mapping.')).toBeInTheDocument();

    const mappingForm = await screen.findByRole('form', { name: 'Map columns' });
    expect(within(mappingForm).getByLabelText('Column name')).toHaveValue('name');
    expect(within(mappingForm).getByLabelText('Column phone')).toHaveValue('phone');
    await user.click(within(mappingForm).getByRole('button', { name: 'Save mapping' }));
    expect(await screen.findByText('Column mapping saved.')).toBeInTheDocument();

    await user.click(screen.getByRole('button', { name: 'Validate rows' }));
    expect(await screen.findByText('Rows validated.')).toBeInTheDocument();
    const result = screen.getByLabelText('Validation result');
    expect(result).toHaveTextContent('Valid rows: 1');
    expect(result).toHaveTextContent('error rows: 1');
    expect(within(result).getByRole('list', { name: 'Row errors' })).toHaveTextContent(/Row\s+3/);

    await user.click(
      within(screen.getByRole('form', { name: 'Start import' })).getByRole('button', {
        name: 'Start import',
      }),
    );
    expect(
      await screen.findByText('Import completed. Imported 1 leads.', {}, { timeout: 4000 }),
    ).toBeInTheDocument();
    expect(screen.getByRole('button', { name: 'Download error file' })).toBeInTheDocument();

    await waitFor(() => {
      const mappingCall = fetchSpy.mock.calls.find(
        ([input, init]) =>
          urlOf(input) === '/api/v1/imports/imp-1/mapping' && init?.method === 'POST',
      );
      expect(mappingCall).toBeDefined();
      expect(JSON.parse(mappingCall?.[1]?.body as string)).toMatchObject({
        columnMapping: { name: 'name', phone: 'phone' },
      });
    });
  });
});
