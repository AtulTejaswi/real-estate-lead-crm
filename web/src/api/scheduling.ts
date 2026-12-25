import { getAccessToken } from './auth';
import type { PageMeta } from './leads';

const API_BASE = '/api/v1';

export type TaskType = 'CALL' | 'WHATSAPP' | 'MEETING' | 'SITE_VISIT' | 'EMAIL' | 'OTHER';
export type TaskStatus = 'OPEN' | 'COMPLETED' | 'CANCELLED';
export type FollowUpView = 'overdue' | 'today' | 'upcoming' | 'all';
export type VisitStatus = 'SCHEDULED' | 'COMPLETED' | 'NO_SHOW' | 'CANCELLED' | 'RESCHEDULED';
export type VisitOutcome = 'COMPLETED' | 'NO_SHOW' | 'CANCELLED' | 'RESCHEDULED';
export type NotificationType =
  | 'FOLLOW_UP_DUE'
  | 'FOLLOW_UP_OVERDUE'
  | 'VISIT_REMINDER'
  | 'ASSIGNMENT'
  | 'IMPORT_COMPLETED'
  | 'EXPORT_READY';

export interface LeadRef {
  id: string;
  name: string;
  leadNumber: string;
}

export interface UserRef {
  id: string;
  name: string;
}

export interface FollowUp {
  id: string;
  lead: LeadRef;
  assignee: UserRef;
  type: TaskType;
  dueAt: string;
  status: TaskStatus;
  notes: string | null;
  outcome: string | null;
  completedAt: string | null;
  completedBy: UserRef | null;
  cancelledReason: string | null;
  createdAt: string;
  updatedAt: string;
  version: number;
}

export interface FollowUpPage {
  items: FollowUp[];
  page: PageMeta;
}

export interface FollowUpCompleteResult {
  task: FollowUp;
  nextTask: FollowUp | null;
}

export interface SiteVisit {
  id: string;
  lead: LeadRef;
  property: { id: string; name: string } | null;
  agent: UserRef;
  scheduledAt: string;
  location: string;
  status: VisitStatus;
  notes: string | null;
  feedback: string | null;
  outcomeAt: string | null;
  createdAt: string;
  updatedAt: string;
  version: number;
}

export interface SiteVisitPage {
  items: SiteVisit[];
  page: PageMeta;
}

export interface NotificationView {
  id: string;
  type: NotificationType;
  title: string;
  body: string;
  entityType: string | null;
  entityId: string | null;
  readAt: string | null;
  createdAt: string;
}

export interface NotificationPage {
  items: NotificationView[];
  page: PageMeta;
}

export class ApiError extends Error {
  status: number;
  code: string;

  constructor(message: string, status: number, code: string) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
  }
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
  let code = `HTTP_${response.status}`;
  try {
    const data = (await response.json()) as { detail?: string; title?: string; code?: string };
    if (response.status === 412 || data.code === 'RECORD_CHANGED') {
      detail = 'This record changed since you loaded it. Reload and try again.';
      code = 'RECORD_CHANGED';
    } else {
      detail = data.detail ?? data.title ?? 'Request failed';
      code = data.code ?? code;
    }
  } catch {
    // keep defaults
  }
  throw new ApiError(detail, response.status, code);
}

function pageResult<T>(body: unknown): { items: T[]; page: PageMeta } {
  const record = (body ?? {}) as { items?: T[]; page?: Partial<PageMeta> };
  return {
    items: Array.isArray(record.items) ? record.items : [],
    page: {
      page: record.page?.page ?? 0,
      size: record.page?.size ?? 20,
      totalElements: record.page?.totalElements ?? 0,
      totalPages: record.page?.totalPages ?? 0,
    },
  };
}

// ---------------------------------------------------------------- follow-ups

export async function listFollowUps(
  params: {
    view?: FollowUpView;
    leadId?: string;
    assigneeId?: string;
    status?: TaskStatus;
    page?: number;
    size?: number;
  } = {},
): Promise<FollowUpPage> {
  const query = new URLSearchParams();
  if (params.view) query.set('view', params.view);
  if (params.leadId) query.set('leadId', params.leadId);
  if (params.assigneeId) query.set('assigneeId', params.assigneeId);
  if (params.status) query.set('status', params.status);
  if (params.page !== undefined) query.set('page', String(params.page));
  if (params.size !== undefined) query.set('size', String(params.size));
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const response = await apiFetch(`${API_BASE}/follow-ups${suffix}`);
  if (!response.ok) await throwApiError(response);
  return pageResult<FollowUp>(await response.json());
}

export async function createFollowUp(
  input: {
    leadId: string;
    assigneeId?: string;
    type: TaskType;
    dueAt: string;
    notes?: string;
    confirmPastDue?: boolean;
  },
  idempotencyKey: string,
): Promise<FollowUp> {
  const response = await apiFetch(`${API_BASE}/follow-ups`, {
    method: 'POST',
    headers: { 'Idempotency-Key': idempotencyKey },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as FollowUp;
}

export async function rescheduleFollowUp(
  id: string,
  input: { dueAt: string; reason?: string; confirmPastDue?: boolean },
  version: number,
): Promise<FollowUp> {
  const response = await apiFetch(`${API_BASE}/follow-ups/${id}/reschedule`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as FollowUp;
}

export async function completeFollowUp(
  id: string,
  input: {
    outcome: string;
    note?: string;
    scheduleNext?: { type: TaskType; dueAt: string; notes?: string };
  },
  version: number,
): Promise<FollowUpCompleteResult> {
  const response = await apiFetch(`${API_BASE}/follow-ups/${id}/complete`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as FollowUpCompleteResult;
}

export async function cancelFollowUp(
  id: string,
  reason: string,
  version: number,
): Promise<FollowUp> {
  const response = await apiFetch(`${API_BASE}/follow-ups/${id}/cancel`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
    body: { reason },
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as FollowUp;
}

// ---------------------------------------------------------------- site visits

export async function listSiteVisits(
  params: {
    leadId?: string;
    agentId?: string;
    status?: VisitStatus;
    from?: string;
    to?: string;
    page?: number;
    size?: number;
  } = {},
): Promise<SiteVisitPage> {
  const query = new URLSearchParams();
  if (params.leadId) query.set('leadId', params.leadId);
  if (params.agentId) query.set('agentId', params.agentId);
  if (params.status) query.set('status', params.status);
  if (params.from) query.set('from', params.from);
  if (params.to) query.set('to', params.to);
  if (params.page !== undefined) query.set('page', String(params.page));
  if (params.size !== undefined) query.set('size', String(params.size));
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const response = await apiFetch(`${API_BASE}/site-visits${suffix}`);
  if (!response.ok) await throwApiError(response);
  return pageResult<SiteVisit>(await response.json());
}

export async function createSiteVisit(
  input: {
    leadId: string;
    propertyId?: string | null;
    agentId: string;
    scheduledAt: string;
    location: string;
    notes?: string;
    confirmOverlap?: boolean;
  },
  idempotencyKey: string,
): Promise<SiteVisit> {
  const response = await apiFetch(`${API_BASE}/site-visits`, {
    method: 'POST',
    headers: { 'Idempotency-Key': idempotencyKey },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as SiteVisit;
}

export async function recordVisitOutcome(
  id: string,
  input: { outcome: VisitOutcome; feedback?: string; rescheduledAt?: string },
  version: number,
): Promise<SiteVisit> {
  const response = await apiFetch(`${API_BASE}/site-visits/${id}/outcome`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as SiteVisit;
}

// ---------------------------------------------------------------- notifications

export async function listNotifications(
  params: {
    unreadOnly?: boolean;
    page?: number;
    size?: number;
  } = {},
): Promise<NotificationPage> {
  const query = new URLSearchParams();
  if (params.unreadOnly) query.set('unreadOnly', 'true');
  if (params.page !== undefined) query.set('page', String(params.page));
  if (params.size !== undefined) query.set('size', String(params.size));
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const response = await apiFetch(`${API_BASE}/notifications${suffix}`);
  if (!response.ok) await throwApiError(response);
  return pageResult<NotificationView>(await response.json());
}

export async function markNotificationRead(id: string): Promise<void> {
  const response = await apiFetch(`${API_BASE}/notifications/${id}/read`, { method: 'POST' });
  if (!response.ok) await throwApiError(response);
}
