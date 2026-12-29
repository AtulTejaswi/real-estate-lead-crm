const API_BASE = '/api/v1';

export interface MeResponse {
  id: string;
  email: string;
  name: string;
  phone?: string | null;
  role: string;
  teamId?: string | null;
  teamName?: string | null;
  mfaEnabled: boolean;
  mfaRequired: boolean;
}

export interface LoginResult {
  mfaRequired: boolean;
  mfaToken?: string;
  expiresAt?: string;
  accessToken?: string;
  user?: MeResponse;
}

export interface RefreshResponse {
  accessToken: string;
}

export interface MfaEnrollResponse {
  status?: 'PENDING' | 'ACTIVE';
  otpAuthUri?: string;
  secret?: string;
  recoveryCodes?: string[];
}

export type VerifyMfaResult =
  | { ok: true; accessToken: string; user?: MeResponse }
  | { ok: false; status: number; code: string; detail: string };

export type EnrollMfaResult =
  | { ok: true; data: MfaEnrollResponse }
  | { ok: false; status: number; code: string; detail: string };

interface ErrorBody {
  code?: string;
  detail?: string;
}

let accessToken: string | null = null;
let csrfToken: string | null = null;

function storeCsrfToken(response: Response): void {
  const header = response.headers.get('X-CSRF-Token');
  if (header) {
    csrfToken = header;
  }
}

function readCsrfToken(): string | null {
  if (csrfToken) {
    return csrfToken;
  }
  if (typeof document === 'undefined') return null;
  const prefix = 'csrf_token=';
  const entry = document.cookie.split('; ').find((part) => part.startsWith(prefix));
  return entry ? decodeURIComponent(entry.slice(prefix.length)) : null;
}

function webSessionHeaders(): Record<string, string> {
  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    'X-Client-Type': 'web',
  };
  const csrfToken = readCsrfToken();
  if (csrfToken) {
    headers['X-CSRF-Token'] = csrfToken;
  }
  return headers;
}

export function getAccessToken(): string | null {
  return accessToken;
}

export function setAccessToken(token: string | null): void {
  accessToken = token;
}

async function readError(response: Response): Promise<{ code: string; detail: string }> {
  try {
    const body = (await response.json()) as ErrorBody;
    return { code: body.code ?? 'ERROR', detail: body.detail ?? 'Request failed.' };
  } catch {
    return { code: 'ERROR', detail: 'Request failed.' };
  }
}

export async function login(
  organizationSlug: string,
  email: string,
  password: string,
): Promise<LoginResult> {
  const response = await fetch(`${API_BASE}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'web' },
    body: JSON.stringify({ organizationSlug, email, password }),
    credentials: 'include',
  });

  if (!response.ok) {
    if (response.status === 401) {
      throw new Error('Email, password or organisation is not correct.');
    }
    const error = await readError(response);
    throw new Error(error.detail);
  }

  const data = (await response.json()) as {
    mfaRequired?: boolean;
    mfaToken?: string;
    expiresAt?: string;
    accessToken?: string;
    user?: MeResponse;
  };
  if (data.mfaRequired) {
    return { mfaRequired: true, mfaToken: data.mfaToken, expiresAt: data.expiresAt };
  }
  if (!data.accessToken) {
    throw new Error('Login failed.');
  }
  accessToken = data.accessToken;
  storeCsrfToken(response);
  return { mfaRequired: false, accessToken: data.accessToken, user: data.user };
}

export async function verifyMfa(
  mfaToken: string,
  code?: string,
  recoveryCode?: string,
): Promise<VerifyMfaResult> {
  const body = recoveryCode ? { mfaToken, recoveryCode } : { mfaToken, code };
  const response = await fetch(`${API_BASE}/auth/mfa/verify`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'web' },
    body: JSON.stringify(body),
    credentials: 'include',
  });

  if (!response.ok) {
    const error = await readError(response);
    return { ok: false, status: response.status, ...error };
  }
  const data = (await response.json()) as { accessToken?: string; user?: MeResponse };
  if (!data.accessToken) {
    return { ok: false, status: 500, code: 'ERROR', detail: 'Verification failed.' };
  }
  accessToken = data.accessToken;
  storeCsrfToken(response);
  return { ok: true, accessToken: data.accessToken, user: data.user };
}

export async function enrolMfa(
  action: 'begin' | 'confirm',
  currentPassword: string,
  code?: string,
): Promise<EnrollMfaResult> {
  const token = getAccessToken();
  if (!token) {
    return { ok: false, status: 401, code: 'UNAUTHORIZED', detail: 'Authentication required.' };
  }
  const body = code ? { action, currentPassword, code } : { action, currentPassword };
  const response = await fetch(`${API_BASE}/me/mfa`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(body),
    credentials: 'include',
  });

  if (!response.ok) {
    const error = await readError(response);
    return { ok: false, status: response.status, ...error };
  }
  const data = (await response.json()) as MfaEnrollResponse;
  return { ok: true, data };
}

export async function refresh(): Promise<RefreshResponse | null> {
  try {
    const response = await fetch(`${API_BASE}/auth/refresh`, {
      method: 'POST',
      headers: webSessionHeaders(),
      credentials: 'include',
    });

    if (!response.ok) {
      return null;
    }

    const data = (await response.json()) as { accessToken?: string };
    if (!data.accessToken) {
      return null;
    }
    accessToken = data.accessToken;
    storeCsrfToken(response);
    return { accessToken: data.accessToken };
  } catch {
    return null;
  }
}

export async function logout(): Promise<void> {
  try {
    await fetch(`${API_BASE}/auth/logout`, {
      method: 'POST',
      headers: webSessionHeaders(),
      credentials: 'include',
    });
  } finally {
    accessToken = null;
    csrfToken = null;
  }
}

export async function validateSession(): Promise<boolean> {
  const token = getAccessToken();
  if (!token) {
    return false;
  }
  try {
    const response = await fetch(`${API_BASE}/me`, {
      headers: { Authorization: `Bearer ${token}` },
      credentials: 'include',
    });
    return response.ok;
  } catch {
    return false;
  }
}

export async function getMe(): Promise<MeResponse> {
  const token = getAccessToken();
  if (!token) {
    throw new Error('Not authenticated');
  }

  const response = await fetch(`${API_BASE}/me`, {
    headers: { Authorization: `Bearer ${token}` },
    credentials: 'include',
  });

  if (!response.ok) {
    throw new Error('Failed to get user info');
  }

  return (await response.json()) as MeResponse;
}

/** Change own password. Requires current password and revokes other sessions. */
export async function changePassword(
  currentPassword: string,
  newPassword: string,
): Promise<{ ok: boolean; status: number }> {
  const token = getAccessToken();
  if (!token) {
    return { ok: false, status: 401 };
  }

  const response = await fetch(`${API_BASE}/me/password`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ currentPassword, newPassword }),
    credentials: 'include',
  });

  return { ok: response.ok, status: response.status };
}

export interface SessionInfo {
  id: string;
  deviceName: string | null;
  userAgent: string | null;
  ip: string | null;
  createdAt: string;
  lastUsedAt: string | null;
  expiresAt: string;
  current: boolean;
}

export const IDLE_TIMEOUT_MINUTES = 15;
export const IDLE_TIMEOUT_MS = IDLE_TIMEOUT_MINUTES * 60 * 1000;

export function shouldSignOutForIdle(lastActivityMs: number, nowMs: number): boolean {
  return nowMs - lastActivityMs >= IDLE_TIMEOUT_MS;
}

/** List the caller's active sessions (devices). */
export async function listSessions(): Promise<SessionInfo[]> {
  const token = getAccessToken();
  if (!token) {
    throw new Error('Authentication required.');
  }
  const response = await fetch(`${API_BASE}/me/sessions`, {
    headers: { Authorization: `Bearer ${token}` },
    credentials: 'include',
  });
  if (!response.ok) {
    const error = await readError(response);
    throw new Error(error.detail);
  }
  return (await response.json()) as SessionInfo[];
}

/** Sign out one of the caller's other sessions. */
export async function revokeSession(id: string): Promise<void> {
  const token = getAccessToken();
  if (!token) {
    throw new Error('Authentication required.');
  }
  const response = await fetch(`${API_BASE}/me/sessions/${encodeURIComponent(id)}`, {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${token}` },
    credentials: 'include',
  });
  if (!response.ok) {
    const error = await readError(response);
    throw new Error(error.detail);
  }
}

/** Sign out all devices, including this one, and clear the local session. */
export async function logoutAll(): Promise<void> {
  try {
    await fetch(`${API_BASE}/auth/logout-all`, {
      method: 'POST',
      headers: webSessionHeaders(),
      credentials: 'include',
    });
  } finally {
    accessToken = null;
    csrfToken = null;
  }
}

/** Request a password reset. Always answers 202 for known and unknown accounts. */
export async function forgotPassword(organizationSlug: string, email: string): Promise<boolean> {
  const response = await fetch(`${API_BASE}/auth/password/forgot`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ organizationSlug, email }),
    credentials: 'include',
  });

  return response.status === 202;
}

export type ResetPasswordResult = 'OK' | 'INVALID_TOKEN' | 'WEAK_PASSWORD' | 'ERROR';

/** Reset password with a single-use token. */
export async function resetPassword(
  token: string,
  newPassword: string,
): Promise<ResetPasswordResult> {
  const response = await fetch(`${API_BASE}/auth/password/reset`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ token, newPassword }),
    credentials: 'include',
  });

  if (response.status === 204) {
    return 'OK';
  }
  if (response.status === 422) {
    return 'WEAK_PASSWORD';
  }
  if (response.status === 400) {
    return 'INVALID_TOKEN';
  }
  return 'ERROR';
}
