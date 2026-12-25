import { getAccessToken } from './auth';
import type { LeadResponse, PageMeta } from './leads';

const API_BASE = '/api/v1';

export type PropertyStatus = 'PLANNED' | 'UNDER_CONSTRUCTION' | 'READY' | 'SOLD_OUT' | 'INACTIVE';

export interface TagRef {
  id: string;
  name: string;
}

export interface PropertyResponse {
  id: string;
  name: string;
  propertyType: TagRef | null;
  location: string | null;
  priceMin: number | null;
  priceMax: number | null;
  currency: string;
  status: PropertyStatus;
  reraRegistrationNumber: string | null;
  notes: string | null;
  linkedLeads: { id: string; name: string; leadNumber: string }[];
  archivedAt: string | null;
  createdAt: string;
  updatedAt: string;
  version: number;
}

export interface PropertyPage {
  items: PropertyResponse[];
  page: PageMeta;
}

export interface PropertyRequest {
  name: string;
  propertyTypeId?: string | null;
  location?: string | null;
  priceMin?: number | null;
  priceMax?: number | null;
  currency?: string;
  status?: PropertyStatus;
  reraRegistrationNumber?: string | null;
  notes?: string | null;
}

export type AttachmentParentType = 'LEAD' | 'PROPERTY' | 'ORGANIZATION_LOGO';
export type ScanStatus = 'PENDING' | 'CLEAN' | 'INFECTED' | 'FAILED';

export interface AttachmentResponse {
  id: string;
  parentType: AttachmentParentType;
  parentId: string;
  fileName: string;
  contentType: string;
  sizeBytes: number;
  scanStatus: ScanStatus;
  createdAt: string;
}

export interface DownloadUrlResponse {
  url: string;
  expiresAt: string;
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

export async function listProperties(
  params: {
    page?: number;
    size?: number;
    q?: string;
    propertyTypeId?: string;
    status?: PropertyStatus;
    includeArchived?: boolean;
  } = {},
): Promise<PropertyPage> {
  const query = new URLSearchParams();
  if (params.page !== undefined) query.set('page', String(params.page));
  if (params.size !== undefined) query.set('size', String(params.size));
  if (params.q) query.set('q', params.q);
  if (params.propertyTypeId) query.set('propertyTypeId', params.propertyTypeId);
  if (params.status) query.set('status', params.status);
  if (params.includeArchived) query.set('includeArchived', 'true');
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const response = await apiFetch(`${API_BASE}/properties${suffix}`);
  if (!response.ok) await throwApiError(response);
  return pageResult<PropertyResponse>(await response.json());
}

export async function createProperty(input: PropertyRequest): Promise<PropertyResponse> {
  const response = await apiFetch(`${API_BASE}/properties`, {
    method: 'POST',
    body: input,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as PropertyResponse;
}

export async function getProperty(id: string): Promise<PropertyResponse> {
  const response = await apiFetch(`${API_BASE}/properties/${id}`);
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as PropertyResponse;
}

export async function updateProperty(
  id: string,
  patch: PropertyRequest,
  version: number,
): Promise<PropertyResponse> {
  const response = await apiFetch(`${API_BASE}/properties/${id}`, {
    method: 'PATCH',
    headers: { 'If-Match': `"${version}"` },
    body: patch,
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as PropertyResponse;
}

export async function archiveProperty(id: string, version: number): Promise<void> {
  const response = await apiFetch(`${API_BASE}/properties/${id}`, {
    method: 'DELETE',
    headers: { 'If-Match': `"${version}"` },
  });
  if (!response.ok) await throwApiError(response);
}

export async function putLeadProperties(
  leadId: string,
  propertyIds: string[],
): Promise<LeadResponse> {
  const response = await apiFetch(`${API_BASE}/leads/${leadId}/properties`, {
    method: 'PUT',
    body: { propertyIds },
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as LeadResponse;
}

export async function uploadAttachment(
  input: {
    parentType: AttachmentParentType;
    parentId: string;
    file: File;
  },
  idempotencyKey: string,
): Promise<AttachmentResponse> {
  const token = getAccessToken();
  const form = new FormData();
  form.append('parentType', input.parentType);
  form.append('parentId', input.parentId);
  form.append('file', input.file);
  const response = await fetch(`${API_BASE}/attachments`, {
    method: 'POST',
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      'Idempotency-Key': idempotencyKey,
    },
    body: form,
    credentials: 'include',
  });
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as AttachmentResponse;
}

export async function getAttachmentDownloadUrl(id: string): Promise<DownloadUrlResponse> {
  const response = await apiFetch(`${API_BASE}/attachments/${id}/download-url`);
  if (!response.ok) await throwApiError(response);
  return (await response.json()) as DownloadUrlResponse;
}

export async function deleteAttachment(id: string): Promise<void> {
  const response = await apiFetch(`${API_BASE}/attachments/${id}`, { method: 'DELETE' });
  if (!response.ok) await throwApiError(response);
}

export function newIdempotencyKey(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') {
    return crypto.randomUUID();
  }
  return `key-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}
