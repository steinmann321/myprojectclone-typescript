import type { ApiResultPayload, HealthStatus, User } from "@myprojectclone-typescript/shared";
import { apiClient } from "@/lib/api-client";

export async function getUsers(): Promise<User[]> {
  const result = await apiClient.users.getUsers();
  // BYPASS-JUSTIFICATION: @ts-rest/core infers result.body as `unknown`; the discriminated-union variant cannot be resolved statically — a typed cast is the only way to access the structured payload.
  // type-coverage:ignore-next-line
  const body = result.body as ApiResultPayload<User[]>;
  if (!body.ok) {
    throw new Error(body.error);
  }
  return body.data;
}

export async function getHealth(): Promise<HealthStatus> {
  const result = await apiClient.health.getHealth();
  // BYPASS-JUSTIFICATION: @ts-rest/core infers result.body as `unknown`; the discriminated-union variant cannot be resolved statically — a typed cast is the only way to access the structured payload.
  // type-coverage:ignore-next-line
  const body = result.body as ApiResultPayload<HealthStatus>;
  if (!body.ok) {
    throw new Error(body.error);
  }
  return body.data;
}
