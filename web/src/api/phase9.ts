import { getAccessToken } from './auth';

const API_BASE = '/api/v1';

export class ApiError extends Error {
  status: number;

  constructor(status: number, message: string) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
  }
}

export type RoundRobinScope = 'OFF' | 'ORGANIZATION' | 'BY_SOURCE';

export interface Settings {
  businessName: string;
  logoAttachmentId: string | null;
  timezone: string;
  currency: string;
  retentionMonths: number;
  roundRobinScope: RoundRobinScope;
  lostRequiresReason: boolean;
  supportContact: string | null;
  helpText: string | null;
  version: number;
}

export type SettingsPatch = Partial<
  Pick<
    Settings,
    | 'businessName'
    | 'timezone'
    | 'currency'
    | 'retentionMonths'
    | 'roundRobinScope'
    | 'lostRequiresReason'
    | 'supportContact'
    | 'helpText'
  >
>;

export interface AppConfig {
  platform: 'ANDROID' | 'IOS' | 'WEB';
  minimumSupportedVersion: string;
  latestVersion: string;
  updateRequired: boolean;
  updateMessage: string | null;
  supportContact: string | null;
  helpUrl: string | null;
}

export type PrivacyRequestType =
  'ACCESS' | 'EXPORT' | 'CORRECTION' | 'ERASURE' | 'DO_NOT_CONTACT' | 'GRIEVANCE' | 'NOMINATION';

export type PrivacyRequestStatus = 'RECEIVED' | 'IN_PROGRESS' | 'COMPLETED' | 'REJECTED';

export interface PrivacyRequest {
  id: string;
  type: PrivacyRequestType;
  status: PrivacyRequestStatus;
  subjectName: string;
  subjectPhone: string | null;
  subjectEmail: string | null;
  details: string | null;
  outcome: string | null;
  handledBy: { id: string; name: string } | null;
  dueAt: string | null;
  completedAt: string | null;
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

export interface PrivacyRequestPage {
  items: PrivacyRequest[];
  page: PageMeta;
}

export interface PrivacyRequestCreate {
  type: PrivacyRequestType;
  subjectName: string;
  subjectPhone?: string | null;
  subjectEmail?: string | null;
  details?: string | null;
}

interface RequestOptions {
  method?: string;
  body?: unknown;
  token?: string | null;
  ifMatch?: string;
}

async function apiRequest<T>(
  path: string,
  options: RequestOptions = {},
): Promise<{ data: T; etag: string | null }> {
  const token = options.token === undefined ? getAccessToken() : options.token;
  const headers: Record<string, string> = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (options.body !== undefined) headers['Content-Type'] = 'application/json';
  if (options.ifMatch) headers['If-Match'] = options.ifMatch;
  const response = await fetch(`${API_BASE}${path}`, {
    method: options.method ?? 'GET',
    headers,
    body: options.body === undefined ? undefined : JSON.stringify(options.body),
    credentials: 'include',
  });
  if (!response.ok) {
    let detail = 'Request failed';
    try {
      const data = (await response.json()) as { detail?: string; title?: string };
      detail = data.detail ?? data.title ?? detail;
    } catch {
      // keep default
    }
    throw new ApiError(response.status, detail);
  }
  if (response.status === 204 || response.status === 202) {
    return { data: undefined as T, etag: null };
  }
  return { data: (await response.json()) as T, etag: response.headers.get('ETag') };
}

export async function getSettings(): Promise<{ settings: Settings; etag: string | null }> {
  const { data, etag } = await apiRequest<Settings>('/settings');
  return { settings: data, etag };
}

export async function updateSettings(patch: SettingsPatch, version: number): Promise<Settings> {
  const { data } = await apiRequest<Settings>('/settings', {
    method: 'PATCH',
    body: patch,
    ifMatch: `"${version}"`,
  });
  return data;
}

export async function getAppConfig(
  platform: 'ANDROID' | 'IOS' | 'WEB',
  version: string,
): Promise<AppConfig> {
  const query = new URLSearchParams({ platform, version });
  const { data } = await apiRequest<AppConfig>(`/app-config?${query.toString()}`, { token: null });
  return data;
}

export async function listPrivacyRequests(params: {
  page?: number;
  size?: number;
  status?: PrivacyRequestStatus | '';
  type?: PrivacyRequestType | '';
}): Promise<PrivacyRequestPage> {
  const query = new URLSearchParams();
  if (params.page !== undefined) query.set('page', String(params.page));
  if (params.size !== undefined) query.set('size', String(params.size));
  if (params.status) query.set('status', params.status);
  if (params.type) query.set('type', params.type);
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const { data } = await apiRequest<PrivacyRequestPage>(`/privacy-requests${suffix}`);
  return data;
}

export async function createPrivacyRequest(body: PrivacyRequestCreate): Promise<PrivacyRequest> {
  const { data } = await apiRequest<PrivacyRequest>('/privacy-requests', {
    method: 'POST',
    body,
  });
  return data;
}

export async function updatePrivacyRequest(
  id: string,
  body: { status?: PrivacyRequestStatus; outcome?: string | null },
  version: number,
): Promise<PrivacyRequest> {
  const { data } = await apiRequest<PrivacyRequest>(`/privacy-requests/${id}`, {
    method: 'PATCH',
    body,
    ifMatch: `"${version}"`,
  });
  return data;
}

export async function requestAccountDeletion(reason?: string): Promise<void> {
  await apiRequest<void>('/me/deletion-request', {
    method: 'POST',
    body: reason ? { reason } : {},
  });
}
