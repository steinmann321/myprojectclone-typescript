import { HEALTH_STATUSES } from "../constants/health";

export const HEALTH_ERROR_CODES = {
  RECORD_NOT_FOUND: "HEALTH_RECORD_NOT_FOUND",
  SERVICE_DEGRADED: "HEALTH_SERVICE_DEGRADED",
} as const;

export const HEALTH_ERROR_MESSAGES = {
  RECORD_NOT_FOUND: "Health record not found",
} as const;

export type HealthErrorCode = (typeof HEALTH_ERROR_CODES)[keyof typeof HEALTH_ERROR_CODES];
// Import used to validate constants are layered correctly
void HEALTH_STATUSES;
