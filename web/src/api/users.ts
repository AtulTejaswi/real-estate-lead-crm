import { getAccessToken } from './auth';

const API_BASE = '/api/v1';

export type RoleCode = 'ADMIN' | 'MANAGER' | 'AGENT';
export type UserStatus = 'INVITED' | 'ACTIVE' | 'DEACTIVATED';

export interface UserView {
  id: string;
  email: string;
  name: string;
  phone: string | null;
  role: RoleCode;
  teamId: string | null;
  teamName: string | null;
  status: UserStatus;
  mfaEnabled: boolean;
  lastLoginAt: string | null;
  activationLink: string | null;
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

export interface UserPage {
  items: UserView[];
  page: PageMeta;
}

export interface TeamView {
  id: string;
  name: string;
  memberCount: number;
  active: boolean;
}

export interface UserListParams {
  page?: number;
  size?: number;
  teamId?: string;
  role?: RoleCode;
  status?: UserStatus;
  q?: string;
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
    const data = (await response.json()) as { detail?: string; title?: string };
    return data.detail ?? data.title ?? 'Request failed';
  } catch {
    return 'Request failed';
  }
}

export async function listUsers(params: UserListParams = {}): Promise<UserPage> {
  const query = new URLSearchParams();
  if (params.page !== undefined) query.set('page', String(params.page));
  if (params.size !== undefined) query.set('size', String(params.size));
  if (params.teamId) query.set('teamId', params.teamId);
  if (params.role) query.set('role', params.role);
  if (params.status) query.set('status', params.status);
  if (params.q) query.set('q', params.q);
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const response = await apiFetch(`${API_BASE}/users${suffix}`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as UserPage;
}

export async function inviteUser(input: {
  email: string;
  name: string;
  role: RoleCode;
  teamId: string | null;
}): Promise<UserView> {
  const response = await apiFetch(`${API_BASE}/users`, {
    method: 'POST',
    headers: { 'Idempotency-Key': crypto.randomUUID() },
    body: input,
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as UserView;
}

export async function getUser(id: string): Promise<UserView> {
  const response = await apiFetch(`${API_BASE}/users/${id}`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as UserView;
}

export async function updateUser(
  id: string,
  patch: { name?: string; role?: RoleCode; teamId?: string | null },
  version: number,
): Promise<UserView> {
  const response = await apiFetch(`${API_BASE}/users/${id}`, {
    method: 'PATCH',
    headers: { 'If-Match': `"${version}"` },
    body: patch,
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as UserView;
}

export async function deactivateUser(
  id: string,
  version: number,
  reassignToUserId: string | null,
): Promise<UserView> {
  const response = await apiFetch(`${API_BASE}/users/${id}/deactivate`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
    body: { reassignToUserId },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as UserView;
}

export async function activateUser(id: string, version: number): Promise<UserView> {
  const response = await apiFetch(`${API_BASE}/users/${id}/activate`, {
    method: 'POST',
    headers: { 'If-Match': `"${version}"` },
  });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as UserView;
}

export async function listTeams(): Promise<TeamView[]> {
  const response = await apiFetch(`${API_BASE}/teams`);
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as TeamView[];
}

export async function createTeam(name: string): Promise<TeamView> {
  const response = await apiFetch(`${API_BASE}/teams`, { method: 'POST', body: { name } });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as TeamView;
}

export async function renameTeam(id: string, name: string): Promise<TeamView> {
  const response = await apiFetch(`${API_BASE}/teams/${id}`, { method: 'PATCH', body: { name } });
  if (!response.ok) throw new Error(await errorMessage(response));
  return (await response.json()) as TeamView;
}

export async function deleteTeam(id: string): Promise<void> {
  const response = await apiFetch(`${API_BASE}/teams/${id}`, { method: 'DELETE' });
  if (!response.ok) throw new Error(await errorMessage(response));
}

export type AcceptInvitationResult = 'OK' | 'INVALID_TOKEN' | 'WEAK_PASSWORD' | 'ERROR';

export async function acceptInvitation(
  token: string,
  newPassword: string,
): Promise<AcceptInvitationResult> {
  const response = await apiFetch(`${API_BASE}/auth/invitations/accept`, {
    method: 'POST',
    body: { token, newPassword },
  });
  if (response.status === 204) return 'OK';
  if (response.status === 422) return 'WEAK_PASSWORD';
  if (response.status === 400) return 'INVALID_TOKEN';
  return 'ERROR';
}
