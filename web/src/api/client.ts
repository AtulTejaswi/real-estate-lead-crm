import { client } from './generated/client.gen';
import type { Problem } from './generated/types.gen';

export type ProblemDetails = Problem;

/**
 * Point the shared generated client at a different base URL. The generator already sets the
 * default to `/api/v1` (from the OpenAPI contract); tests or a split-origin deployment call this.
 */
export function configureApiClient(baseUrl: string): void {
  client.setConfig({ baseUrl });
}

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

export { getAppConfig } from './generated/sdk.gen';
export type { AppConfigResponse } from './generated/types.gen';
