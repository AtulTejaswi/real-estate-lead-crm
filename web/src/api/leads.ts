import { getAccessToken } from './auth';

const API_BASE = '/api/v1';

export type LeadPriority = 'LOW' | 'MEDIUM' | 'HIGH' | 'URGENT';
export type StageCategory = 'OPEN' | 'WON' | 'LOST';
export type ConsentStatus = 'UNKNOWN' | 'CONSENTED' | 'REFUSED' | 'WITHDRAWN';

export interface NamedItem {
  id: string;
  name: string;
  active: boolean;
  sortOrder?: number;
}

export interface StageView {
  id: string;
  name: string;
  category: StageCategory;
  sortOrder: number;
  active: boolean;
  requiresLostReason: boolean;
  leadCount: number;
}

export interface LeadRef {
  id: string;
  name: string;
}

export interface StageRef {
  id: string;
  name: string;
  category: StageCategory;
}

export interface SourceRef {
  id: string;
  name: string;
}

export interface LeadListItem {
  id: string;
  leadNumber: string;
  name: string;
  phone: string;
  email: string | null;
  stage: StageRef;
  source: SourceRef | null;
  assignedUser: LeadRef | null;
  priority: LeadPriority;
  nextFollowUpAt: string | null;
  doNotContact: boolean;
  archivedAt: string | null;
  createdAt: string;
  updatedAt: string;
  version: number;
}

export interface PageMeta {
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
}

export interface LeadPage {
  items: LeadListItem[];
  page: PageMeta;
}

export interface LeadResponse {
  id: string;
  leadNumber: string;
  name: string;
  phone: string;
  phoneRaw: string | null;
  alternatePhone: string | null;
  email: string | null;
  location: string | null;
  propertyTypeId: string | null;
  budgetMin: number | null;
  budgetMax: number | null;
  currency: string;
  source: SourceRef | null;
  stage: StageRef;
  assignedUser: LeadRef | null;
  priority: LeadPriority;
  notes: string | null;
  requirementBhk: string | null;
  requirementArea: number | null;
  purpose: 'BUY' | 'RENT' | 'INVEST' | null;
  possessionTimeline: string | null;
  consentStatus: ConsentStatus;
  consentRecordedAt: string | null;
  doNotContact: boolean;
  lostReasonId: string | null;
  lostReasonNote: string | null;
  convertedAt: string | null;
  lostAt: string | null;
  nextFollowUpAt: string | null;
  archivedAt: string | null;
  tags: { id: string; name: string }[];
  interestedPropertyIds: string[];
  createdAt: string;
  updatedAt: string;
  version: number;
}

export interface DuplicateMatch {
  leadId: string;
  leadNumber: string;
  name: string;
  matchedOn?: 'PHONE' | 'EMAIL';
  assignedUserName?: string | null;
}

export interface DuplicateCheckResult {
  duplicateExists: boolean;
  matches: DuplicateMatch[];
  outOfScopeCount: number;
}

export interface ActivityView {
  id: string;
  type: string;
  actor: LeadRef | null;
  occurredAt: string;
  summary: string;
  details: Record<string, unknown>;
  priorActivityId: string | null;
}

export interface ActivityPage {
  items: ActivityView[];
  nextCursor: string | null;
}

export interface LeadListParams {
  page?: number;
  size?: number;
  q?: string;
  stageId?: string;
  stageCategory?: StageCategory;
  sourceId?: string;
  priority?: LeadPriority;
  archived?: boolean;
  hasNextFollowUp?: boolean;
}

export interface LeadCreateInput {
  name: string;
  phone: string;
  sourceId: string;
  email?: string;
  alternatePhone?: string;
  location?: string;
  priority?: LeadPriority;
  budgetMin?: number;
  budgetMax?: number;
  notes?: string;
  consentStatus?: ConsentStatus;
  doNotContact?: boolean;
  tagIds?: string[];
}

export interface LeadUpdateInput {
  name?: string;
  phone?: string;
  email?: string | null;
  location?: string | null;
  priority?: LeadPriority;
  budgetMin?: number | null;
  budgetMax?: number | null;
  notes?: string | null;
  sourceId?: string;
  consentStatus?: ConsentStatus;
  doNotContact?: boolean;
  tagIds?: string[];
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

async function errorMessage(response: Response): Promise<string> {
  try {
    const data = (await response.json()) as { detail?: string; title?: string; code?: string };
    if (response.status === 412 || data.code === 'RECORD_CHANGED') {
      return 'This record changed since you loaded it. Reload and try again.';
    }
    return data.detail ?? data.title ?? 'Request failed';
  } catch {
    return 'Request failed';
  }
}

export function newIdempotencyKey(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') {
    return crypto.randomUUID();
  }
  return `key-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

export async function listLeads(params: LeadListParams = {}): Promise<LeadPage> {
  const query = new URLSearchParams();
  if (params.page !== undefined) query.set('page', String(params.page));
  if (params.size !== undefined) query.set('size', String(params.size));
  if (params.q) query.set('q', params.q);
  if (params.stageId) query.set('stageId', params.stageId);
  if (params.stageCategory) query.set('stageCategory', params.stageCategory);
  if (params.sourceId) query.set('sourceId', params.sourceId);
  if (params.priority) query.set('priority', params.priority);
  if (params.archived) query.set('archived', String(params.archived));
  if (params.hasNextFollowUp !== undefined)
    query.set('hasNextFollowUp', String(params.hasNextFollowUp));
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const response = await apiFetch(`${API_BASE}/leads${suffix}`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadPage;
}

export async function createLead(
  input: LeadCreateInput,
  idempotencyKey: string,
): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads`, {
    method: 'POST',
    headers: { 'Idempotency-Key': idempotencyKey },
    body: input,
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadResponse;
}

export async function getLead(id: string): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads/${id}`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadResponse;
}

export async function updateLead(
  id: string,
  patch: LeadUpdateInput,
  version: number,
): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads/${id}`, {
    method: 'PATCH',
    headers: { 'If-Match': `"${version}"` },
    body: patch,
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadResponse;
}

export async function archiveLead(id: string, version: number): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads/${id}/archive`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadResponse;
}

export async function restoreLead(id: string, version: number): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads/${id}/restore`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadResponse;
}

export async function deleteLead(id: string, version: number): Promise<void> {
  const response = await apiFetch(`${API_BASE}/leads/${id}`, {
    method: 'DELETE',
    headers: { 'If-Match': `"${version}"` },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
}

export async function assignLead(
  id: string,
  assigneeId: string | null,
  version: number,
  reason?: string,
): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads/${id}/assign`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
    body: { assigneeId, reason },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadResponse;
}

export async function changeLeadStage(
  id: string,
  stageId: string,
  version: number,
  options: { reason?: string; lostReasonId?: string; lostReasonNote?: string } = {},
): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads/${id}/stage`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
    body: { stageId, ...options },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as LeadResponse;
}

export async function checkDuplicate(input: {
  phone?: string;
  email?: string;
  excludeLeadId?: string;
}): Promise<DuplicateCheckResult> {
  const response = await apiFetch(`${API_BASE}/leads/duplicate-check`, {
    method: 'POST',
    body: input,
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as DuplicateCheckResult;
}

export async function logLeadContact(
  id: string,
  input: { channel: 'CALL' | 'WHATSAPP' | 'MEETING' | 'EMAIL'; outcome: string; note?: string },
): Promise<ActivityView> {
  const response = await apiFetch(`${API_BASE}/leads/${id}/contacts`, {
    method: 'POST',
    body: input,
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as ActivityView;
}

export async function addLeadNote(
  id: string,
  text: string,
  correctsActivityId?: string,
): Promise<ActivityView> {
  const response = await apiFetch(`${API_BASE}/leads/${id}/notes`, {
    method: 'POST',
    body: correctsActivityId ? { text, correctsActivityId } : { text },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as ActivityView;
}

export async function listLeadActivities(id: string, cursor?: string): Promise<ActivityPage> {
  const query = cursor ? `?cursor=${encodeURIComponent(cursor)}` : '';
  const response = await apiFetch(`${API_BASE}/leads/${id}/activities${query}`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as ActivityPage;
}

export async function listSources(): Promise<NamedItem[]> {
  const response = await apiFetch(`${API_BASE}/sources`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as NamedItem[];
}

export async function listStages(): Promise<StageView[]> {
  const response = await apiFetch(`${API_BASE}/stages`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as StageView[];
}

export async function listLostReasons(): Promise<NamedItem[]> {
  const response = await apiFetch(`${API_BASE}/lost-reasons`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as NamedItem[];
}

export async function listTags(): Promise<NamedItem[]> {
  const response = await apiFetch(`${API_BASE}/tags`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as NamedItem[];
}

export async function createConfigItem(
  kind: 'sources' | 'lost-reasons' | 'tags' | 'property-types',
  name: string,
): Promise<NamedItem> {
  const response = await apiFetch(`${API_BASE}/${kind}`, { method: 'POST', body: { name } });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as NamedItem;
}

export async function deleteConfigItem(
  kind: 'sources' | 'lost-reasons' | 'tags' | 'property-types',
  id: string,
): Promise<void> {
  const response = await apiFetch(`${API_BASE}/${kind}/${id}`, { method: 'DELETE' });
  if (!response.ok) throw new Error(await errorMessage(response));
}
