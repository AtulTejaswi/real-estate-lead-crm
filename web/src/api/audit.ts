import { getAccessToken } from './auth';

const API_BASE = '/api/v1';

export interface AuditActor {
  id: string | null;
  name: string;
  type: string;
}

export interface AuditEventView {
  id: string;
  occurredAt: string;
  actor: AuditActor;
  action: string;
  entityType: string | null;
  entityId: string | null;
  ip: string | null;
  traceId: string | null;
  details: Record<string, unknown>;
}

export interface AuditEventPage {
  items: AuditEventView[];
  nextCursor: string | null;
}

export interface AuditEventFilters {
  cursor?: string;
  limit?: number;
  action?: string;
  actorUserId?: string;
  entityType?: string;
  from?: string;
  to?: string;
}

export async function listAuditEvents(params: AuditEventFilters = {}): Promise<AuditEventPage> {
  const token = getAccessToken();
  const query = new URLSearchParams();
  if (params.cursor) query.set('cursor', params.cursor);
  if (params.limit !== undefined) query.set('limit', String(params.limit));
  if (params.action) query.set('action', params.action);
  if (params.actorUserId) query.set('actorUserId', params.actorUserId);
  if (params.entityType) query.set('entityType', params.entityType);
  if (params.from) query.set('from', params.from);
  if (params.to) query.set('to', params.to);
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const response = await fetch(`${API_BASE}/audit-events${suffix}`, {
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    credentials: 'include',
  });
  if (!response.ok) {
    if (response.status === 403) {
      throw new Error('Only an Admin can view the audit log.');
    }
    if (response.status === 401) {
      throw new Error('Sign in to view the audit log.');
    }
    let detail = 'Could not load the audit log.';
    try {
      const data = (await response.json()) as { detail?: string; title?: string };
      detail = data.detail ?? data.title ?? detail;
    } catch {
      // Keep the default message when the body is not JSON.
    }
    throw new Error(detail);
  }
  return (await response.json()) as AuditEventPage;
}
