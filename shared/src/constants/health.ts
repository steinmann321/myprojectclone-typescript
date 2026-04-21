export const HEALTH_STATUSES = ["ok", "degraded", "down"] as const;
export type HealthStatusValue = (typeof HEALTH_STATUSES)[number];
export const HEALTH_STATUS_OK = HEALTH_STATUSES[0];
export const HEALTH_ROUTE = "/api/v1/health" as const;
