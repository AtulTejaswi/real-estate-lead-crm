import { getAccessToken } from './auth';

const API_BASE = '/api/v1';

export type SavedViewResource = 'LEADS' | 'FOLLOW_UPS' | 'SITE_VISITS';

export interface SavedView {
  id: string;
  name: string;
  resource: SavedViewResource;
  filters: Record<string, unknown>;
  sort: string | null;
  isDefault: boolean;
}

export interface SavedViewInput {
  name: string;
  resource: SavedViewResource;
  filters: Record<string, unknown>;
  sort?: string | null;
  isDefault?: boolean;
}

export type BulkAction = 'ASSIGN' | 'CHANGE_STAGE' | 'ADD_TAGS' | 'REMOVE_TAGS';

export interface BulkRequest {
  action: BulkAction;
  leadIds: string[];
  assigneeId?: string | null;
  stageId?: string;
  tagIds?: string[];
  lostReasonId?: string;
  reason?: string;
}

export interface BulkItemResult {
  leadId: string;
  status: 'OK' | 'DENIED' | 'NOT_FOUND' | 'INVALID';
  code: string | null;
  message: string | null;
}

export interface BulkResponse {
  results: BulkItemResult[];
  succeeded: number;
  failed: number;
}

export type ExportResource = 'LEADS' | 'FOLLOW_UPS' | 'SITE_VISITS';
export type ExportJobStatus = 'QUEUED' | 'RUNNING' | 'COMPLETED' | 'FAILED' | 'EXPIRED';

export interface ExportJob {
  id: string;
  resource: ExportResource;
  status: ExportJobStatus;
  rowCount: number | null;
  downloadUrl: string | null;
  downloadExpiresAt: string | null;
  failureReason: string | null;
  createdAt: string;
  startedAt: string | null;
  finishedAt: string | null;
}

export interface ExportCreateInput {
  resource: ExportResource;
  filters?: Record<string, unknown>;
  sort?: string;
}

export type ImportJobStatus =
  'UPLOADED' | 'MAPPED' | 'VALIDATED' | 'COMMITTING' | 'COMPLETED' | 'FAILED' | 'CANCELLED';

export interface ImportJob {
  id: string;
  status: ImportJobStatus;
  columnMapping?: Record<string, string | null>;
  totalRows: number | null;
  validRows: number | null;
  errorRows: number | null;
  duplicateRows: number | null;
  importedRows: number | null;
  failureReason: string | null;
  errorFileAttachmentId: string | null;
  createdAt: string;
  startedAt: string | null;
  finishedAt: string | null;
  version: number;
}

export interface ImportRowError {
  rowNumber: number;
  columnName: string | null;
  code: string;
  message: string;
}

export interface DuplicateSample {
  rowNumber: number;
  matchedOn: 'PHONE' | 'EMAIL';
  existingLeadNumber: string;
}

export interface ImportValidateResult {
  job: ImportJob;
  sampleErrors: ImportRowError[];
  duplicateSample: DuplicateSample[];
}

export interface ImportCommitInput {
  duplicateStrategy: 'SKIP' | 'IMPORT_ANYWAY';
  defaultSourceId?: string;
  defaultAssigneeId?: string | null;
}

async function apiFetch(
  url: string,
  options: { method?: string; body?: unknown; headers?: Record<string, string> } = {},
): Promise<Response> {
  const token = getAccessToken();
  return fetch(url, {
    method: options.method ?? 'GET',
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(options.headers ?? {}),
    },
    body: options.body === undefined ? undefined : JSON.stringify(options.body),
    credentials: 'include',
  });
}

async function throwApiError(response: Response): Promise<never> {
  let detail = 'Request failed';
  try {
    const data = (await response.json()) as { detail?: string; title?: string; code?: string };
    detail = data.detail ?? data.title ?? detail;
  } catch {
    // keep default
  }
  throw new Error(detail);
}

export function newIdempotencyKey(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') {
    return crypto.randomUUID();
  }
  return `key-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

// ----------------------------------------------------------------- saved views

export async function listSavedViews(resource?: SavedViewResource): Promise<SavedView[]> {
  const suffix = resource ? `?resource=${resource}` : '';
  const response = await apiFetch(`${API_BASE}/saved-views${suffix}`);
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as SavedView[];
}

export async function createSavedView(input: SavedViewInput): Promise<SavedView> {
  const response = await apiFetch(`${API_BASE}/saved-views`, { method: 'POST', body: input });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as SavedView;
}

export async function updateSavedView(id: string, input: SavedViewInput): Promise<SavedView> {
  const response = await apiFetch(`${API_BASE}/saved-views/${id}`, {
    method: 'PATCH',
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as SavedView;
}

export async function deleteSavedView(id: string): Promise<void> {
  const response = await apiFetch(`${API_BASE}/saved-views/${id}`, { method: 'DELETE' });
  if (!response.ok) await throwApiError(response);
}

// ---------------------------------------------------------------- bulk actions

export async function bulkLeads(input: BulkRequest, idempotencyKey: string): Promise<BulkResponse> {
  const response = await apiFetch(`${API_BASE}/leads/bulk`, {
    method: 'POST',
    headers: { 'Idempotency-Key': idempotencyKey },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as BulkResponse;
}

// ----------------------------------------------------------------------- merge

export async function mergeLead(
  sourceLeadId: string,
  survivorId: string,
  idempotencyKey: string,
): Promise<unknown> {
  const response = await apiFetch(`${API_BASE}/leads/${sourceLeadId}/merge`, {
    method: 'POST',
    headers: { 'Idempotency-Key': idempotencyKey },
    body: { survivorId },
  });
  if (!response.ok) await throwApiError(response);
  return await response.json();
}

// --------------------------------------------------------------------- exports

export async function createExport(
  input: ExportCreateInput,
  idempotencyKey: string,
): Promise<ExportJob> {
  const response = await apiFetch(`${API_BASE}/exports`, {
    method: 'POST',
    headers: { 'Idempotency-Key': idempotencyKey },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as ExportJob;
}

export async function getExport(id: string): Promise<ExportJob> {
  const response = await apiFetch(`${API_BASE}/exports/${id}`);
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as ExportJob;
}

// --------------------------------------------------------------------- imports

export async function uploadImportFile(file: File, idempotencyKey: string): Promise<ImportJob> {
  const token = getAccessToken();
  const form = new FormData();
  form.append('file', file);
  const response = await fetch(`${API_BASE}/imports`, {
    method: 'POST',
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      'Idempotency-Key': idempotencyKey,
    },
    body: form,
    credentials: 'include',
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as ImportJob;
}

export async function getImport(id: string): Promise<ImportJob> {
  const response = await apiFetch(`${API_BASE}/imports/${id}`);
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as ImportJob;
}

export async function setImportMapping(
  id: string,
  columnMapping: Record<string, string | null>,
): Promise<ImportJob> {
  const response = await apiFetch(`${API_BASE}/imports/${id}/mapping`, {
    method: 'POST',
    body: { columnMapping },
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as ImportJob;
}

export async function validateImport(id: string): Promise<ImportValidateResult> {
  const response = await apiFetch(`${API_BASE}/imports/${id}/validate`, { method: 'POST' });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as ImportValidateResult;
}

export async function commitImport(
  id: string,
  input: ImportCommitInput,
  idempotencyKey: string,
): Promise<ImportJob> {
  const response = await apiFetch(`${API_BASE}/imports/${id}/commit`, {
    method: 'POST',
    headers: { 'Idempotency-Key': idempotencyKey },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as ImportJob;
}
