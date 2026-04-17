// type-coverage:ignore-next-line
import { type ApiResult, type HealthStatus, HealthStatusSchema } from "@myproject/shared";
import { Hono } from "hono";
import { HTTP_STATUS } from "../constants/http";
import { prisma } from "../db";

export const healthRouter = new Hono();

healthRouter.get("/health", async (c) => {
  const row = await prisma.healthMessage.findFirst({ where: { id: 1 } });
  if (!row) {
    return c.json<ApiResult<never>>(
      { ok: false, error: "Health record not found" },
      HTTP_STATUS.INTERNAL_SERVER_ERROR
    );
  }
  const health: HealthStatus = {
    // type-coverage:ignore-next-line
    status: HealthStatusSchema.shape.status.parse(row.status),
    message: row.message,
    version: row.version,
    timestamp: new Date().toISOString(),
  };
  return c.json<ApiResult<HealthStatus>>({ ok: true, data: health });
});
