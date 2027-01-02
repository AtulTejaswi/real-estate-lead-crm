const API_BASE = '/api/v1';

export interface MeResponse {
  id: string;
  email: string;
  name: string;
  phone?: string | null;
  role: string;
  teamId?: string | null;
  teamName?: string | null;
  organization?: { id: string; name: string; slug: string; timezone: string; currency: string };
  mfaEnabled: boolean;
  mfaRequired: boolean;
}

export interface WorkspaceOption {
  name: string;
  slug: string;
}

export interface LoginResult {
  mfaRequired: boolean;
  mfaToken?: string;
  expiresAt?: string;
  accessToken?: string;
  user?: MeResponse;
  workspaceSelectionRequired?: boolean;
  workspaceToken?: string;
  workspaces?: WorkspaceOption[];
}

export interface RefreshResponse {
  accessToken: string;
}

export type RefreshOutcome =
  { status: 'ok'; accessToken: string } | { status: 'unauthorized' } | { status: 'network' };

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

export type AcceptSessionResult =
  | { status: 'OK' }
  | { status: 'MFA'; mfaToken: string }
  | { status: 'WEAK_PASSWORD' }
  | { status: 'INVALID_TOKEN' }
  | { status: 'ERROR' };

interface ErrorBody {
  code?: string;
  detail?: string;
}

let accessToken: string | null = null;
let csrfToken: string | null = null;

const LAST_EMAIL_KEY = 'crm.lastEmail';
const LAST_WORKSPACE_KEY = 'crm.lastWorkspace';
const CACHE_PREFIX = 'crm.cache.';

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
  const csrf = readCsrfToken();
  if (csrf) {
    headers['X-CSRF-Token'] = csrf;
  }
  return headers;
}

export function getAccessToken(): string | null {
  return accessToken;
}

export function setAccessToken(token: string | null): void {
  accessToken = token;
}

function readStorage(key: string): string {
  try {
    return window.localStorage.getItem(key) ?? '';
  } catch {
    return '';
  }
}

function writeStorage(key: string, value: string): void {
  try {
    if (value) {
      window.localStorage.setItem(key, value);
    } else {
      window.localStorage.removeItem(key);
    }
  } catch {
    // Storage can be blocked; remembering the email is optional.
  }
}

/** Last email used on this device. Never stores a password. */
export function rememberedEmail(): string {
  return readStorage(LAST_EMAIL_KEY);
}

/** Last workspace slug used on this device. */
export function rememberedWorkspace(): string {
  return readStorage(LAST_WORKSPACE_KEY);
}

export function rememberSignIn(email: string, workspaceSlug?: string | null): void {
  writeStorage(LAST_EMAIL_KEY, email.trim());
  if (workspaceSlug) {
    writeStorage(LAST_WORKSPACE_KEY, workspaceSlug.trim());
  }
}

export function forgetRememberedWorkspace(): void {
  writeStorage(LAST_WORKSPACE_KEY, '');
}

/** Removes cached CRM data kept on this device. Called on sign-out. */
export function clearLocalCrmData(): void {
  try {
    const keys: string[] = [];
    for (let i = 0; i < window.localStorage.length; i += 1) {
      const key = window.localStorage.key(i);
      if (key && key.startsWith(CACHE_PREFIX)) keys.push(key);
    }
    keys.forEach((key) => window.localStorage.removeItem(key));
  } catch {
    // Ignore blocked storage.
  }
}

/** Reads a cached value for a screen. The cache is cleared on sign-out. */
export function readCache<T>(name: string): T | null {
  try {
    const raw = window.localStorage.getItem(CACHE_PREFIX + name);
    return raw ? (JSON.parse(raw) as T) : null;
  } catch {
    return null;
  }
}

export function writeCache<T>(name: string, value: T): void {
  try {
    window.localStorage.setItem(CACHE_PREFIX + name, JSON.stringify(value));
  } catch {
    // Cache is best effort.
  }
}

async function readError(response: Response): Promise<{ code: string; detail: string }> {
  try {
    const body = (await response.json()) as ErrorBody;
    return { code: body.code ?? 'ERROR', detail: body.detail ?? 'Request failed.' };
  } catch {
    return { code: 'ERROR', detail: 'Request failed.' };
  }
}

function loginErrorMessage(status: number, code: string): string {
  if (status === 401) {
    return 'Email or password is not correct. Check both and try again.';
  }
  if (status === 429 || code === 'TOO_MANY_ATTEMPTS') {
    return 'Too many sign-in attempts. Wait a few minutes and try again.';
  }
  if (status === 400) {
    return 'Enter your email and password.';
  }
  if (status === 403) {
    return 'This account cannot sign in right now. Contact your Admin.';
  }
  return 'Sign in could not be completed. Try again.';
}

export async function login(
  organizationSlug: string | null,
  email: string,
  password: string,
): Promise<LoginResult> {
  let response: Response;
  try {
    const body: Record<string, string> = { email, password };
    if (organizationSlug && organizationSlug.trim()) {
      body.organizationSlug = organizationSlug.trim();
    }
    response = await fetch(`${API_BASE}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'web' },
      body: JSON.stringify(body),
      credentials: 'include',
    });
  } catch {
    throw new Error('No network connection. Check your internet and try again.');
  }

  if (!response.ok) {
    const error = await readError(response);
    throw new Error(loginErrorMessage(response.status, error.code));
  }

  const data = (await response.json()) as {
    mfaRequired?: boolean;
    mfaToken?: string;
    expiresAt?: string;
    accessToken?: string;
    user?: MeResponse;
    workspaceSelectionRequired?: boolean;
    workspaceToken?: string;
    workspaces?: WorkspaceOption[];
  };
  if (data.workspaceSelectionRequired && data.workspaceToken) {
    return {
      mfaRequired: false,
      workspaceSelectionRequired: true,
      workspaceToken: data.workspaceToken,
      expiresAt: data.expiresAt,
      workspaces: data.workspaces ?? [],
    };
  }
  if (data.mfaRequired) {
    return { mfaRequired: true, mfaToken: data.mfaToken, expiresAt: data.expiresAt };
  }
  if (!data.accessToken) {
    throw new Error('Sign in could not be completed. Try again.');
  }
  accessToken = data.accessToken;
  storeCsrfToken(response);
  rememberSignIn(email, data.user?.organization?.slug);
  return { mfaRequired: false, accessToken: data.accessToken, user: data.user };
}

/** Second step of sign-in: pick one workspace after the password was validated. */
export async function chooseWorkspace(
  workspaceToken: string,
  organizationSlug: string,
  email: string,
): Promise<LoginResult> {
  let response: Response;
  try {
    response = await fetch(`${API_BASE}/auth/workspace`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'web' },
      body: JSON.stringify({ workspaceToken, organizationSlug }),
      credentials: 'include',
    });
  } catch {
    throw new Error('No network connection. Check your internet and try again.');
  }
  if (!response.ok) {
    const error = await readError(response);
    if (response.status === 401) {
      throw new Error('This workspace choice expired. Sign in again.');
    }
    throw new Error(loginErrorMessage(response.status, error.code));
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
    throw new Error('Sign in could not be completed. Try again.');
  }
  accessToken = data.accessToken;
  storeCsrfToken(response);
  rememberSignIn(email, organizationSlug);
  return { mfaRequired: false, accessToken: data.accessToken, user: data.user };
}

/** Accept an invitation, set the password and start the session in one call. */
export async function acceptInvitationWithSession(
  token: string,
  newPassword: string,
): Promise<AcceptSessionResult> {
  let response: Response;
  try {
    response = await fetch(`${API_BASE}/auth/invitations/accept`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'web' },
      body: JSON.stringify({ token, newPassword }),
      credentials: 'include',
    });
  } catch {
    return { status: 'ERROR' };
  }
  if (response.status === 422) return { status: 'WEAK_PASSWORD' };
  if (response.status === 400) return { status: 'INVALID_TOKEN' };
  if (!response.ok) return { status: 'ERROR' };
  const data = (await response.json()) as {
    mfaRequired?: boolean;
    mfaToken?: string;
    accessToken?: string;
    user?: MeResponse;
  };
  if (data.mfaRequired && data.mfaToken) {
    return { status: 'MFA', mfaToken: data.mfaToken };
  }
  if (!data.accessToken) return { status: 'ERROR' };
  accessToken = data.accessToken;
  storeCsrfToken(response);
  if (data.user?.email) {
    rememberSignIn(data.user.email, data.user.organization?.slug);
  }
  return { status: 'OK' };
}

export async function verifyMfa(
  mfaToken: string,
  code?: string,
  recoveryCode?: string,
): Promise<VerifyMfaResult> {
  const body = recoveryCode ? { mfaToken, recoveryCode } : { mfaToken, code };
  let response: Response;
  try {
    response = await fetch(`${API_BASE}/auth/mfa/verify`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Client-Type': 'web' },
      body: JSON.stringify(body),
      credentials: 'include',
    });
  } catch {
    return { ok: false, status: 0, code: 'NETWORK', detail: 'No network connection. Try again.' };
  }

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

/**
 * Refresh the session and report why it failed. A network failure keeps the local session;
 * only a real "unauthorised" answer from the server ends it.
 */
export async function refreshSession(): Promise<RefreshOutcome> {
  let response: Response;
  try {
    response = await fetch(`${API_BASE}/auth/refresh`, {
      method: 'POST',
      headers: webSessionHeaders(),
      credentials: 'include',
    });
  } catch {
    return { status: 'network' };
  }
  if (response.status === 401 || response.status === 403) {
    return { status: 'unauthorized' };
  }
  if (!response.ok) {
    return { status: 'network' };
  }
  const data = (await response.json()) as { accessToken?: string };
  if (!data.accessToken) {
    return { status: 'unauthorized' };
  }
  accessToken = data.accessToken;
  storeCsrfToken(response);
  return { status: 'ok', accessToken: data.accessToken };
}

export async function refresh(): Promise<RefreshResponse | null> {
  const outcome = await refreshSession();
  return outcome.status === 'ok' ? { accessToken: outcome.accessToken } : null;
}

export async function logout(): Promise<void> {
  try {
    await fetch(`${API_BASE}/auth/logout`, {
      method: 'POST',
      headers: webSessionHeaders(),
      credentials: 'include',
    });
  } catch {
    // Local sign-out still happens if the server cannot be reached.
  } finally {
    accessToken = null;
    csrfToken = null;
    clearLocalCrmData();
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
    return true;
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
export async function forgotPassword(
  organizationSlug: string | null,
  email: string,
): Promise<boolean> {
  try {
    const body: Record<string, string> = { email };
    if (organizationSlug && organizationSlug.trim()) {
      body.organizationSlug = organizationSlug.trim();
    }
    const response = await fetch(`${API_BASE}/auth/password/forgot`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
      credentials: 'include',
    });
    return response.status === 202;
  } catch {
    return false;
  }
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
