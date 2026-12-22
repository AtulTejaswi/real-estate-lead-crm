import { client } from './generated/client.gen';
import type { Problem } from './generated/types.gen';

export type ProblemDetails = Problem;

export function apiBaseUrl(): string {
  return import.meta.env.VITE_API_BASE_URL ?? '/api/v1';
}

/** Point the generated client at a base URL. Called once at startup and by tests. */
export function configureApiClient(baseUrl: string = apiBaseUrl()) {
  client.setConfig({ baseUrl });
  return client;
}

/** Shared browser client. Access-token and CSRF handling are added in Phase 2. */
export const api = configureApiClient();

export class ApiError extends Error {
  readonly problem: ProblemDetails;
  readonly status: number;

  constructor(problem: ProblemDetails, status: number) {
    super(problem.title);
    this.name = 'ApiError';
    this.problem = problem;
    this.status = status;
  }
}

export function toApiError(problem: ProblemDetails, status: number): ApiError {
  return new ApiError(problem, status);
}

export { getAppConfig } from './generated/sdk.gen';
export type { AppConfigResponse } from './generated/types.gen';
