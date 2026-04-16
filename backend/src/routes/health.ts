import type { ApiResult, HealthStatus } from "@myproject/shared";
import { db } from "../db";
import { HTTP_STATUS } from "../http.constants";
import { json } from "../router";

interface HealthRow {
  status: "ok" | "degraded" | "down";
  message: string;
  version: string;
}

export function getHealthHandler(_req: Request): Response {
  const row = db
    .query<HealthRow, []>(
      "SELECT status, message, version FROM health_messages WHERE id = 1 LIMIT 1"
    )
    .get();

  if (!row) {
    const result: ApiResult<never> = { error: "Health record not found", ok: false };
    return json(result, HTTP_STATUS.INTERNAL_SERVER_ERROR);
  }

  const health: HealthStatus = {
    status: row.status,
    message: row.message,
    version: row.version,
    timestamp: new Date().toISOString(),
  };

  const result: ApiResult<HealthStatus> = { data: health, ok: true };
  return json(result);
}
