import type { ApiResultPayload, HealthStatus, User } from "@myproject/shared";
import { HEALTH_ROUTE } from "@myproject/shared";
import { env } from "@/lib/env";

export async function getUsers(): Promise<User[]> {
  const res = await fetch(`${env.BACKEND_URL}/api/users`, { cache: "no-store" });
  const result: ApiResultPayload<User[]> = await res.json();
  if (!result.ok) {
    throw new Error(result.error);
  }
  return result.data;
}

export async function getHealth(): Promise<HealthStatus> {
  const res = await fetch(`${env.BACKEND_URL}${HEALTH_ROUTE}`, { cache: "no-store" });
  const result: ApiResultPayload<HealthStatus> = await res.json();
  if (!result.ok) {
    throw new Error(result.error);
  }
  return result.data;
}
