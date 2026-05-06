import { HEALTH_STATUS_OK, type HealthStatusValue } from "../constants/health";

export function isHealthOk(status: HealthStatusValue): boolean {
  return status === HEALTH_STATUS_OK;
}

export function isHealthDegraded(status: HealthStatusValue): boolean {
  return status !== HEALTH_STATUS_OK;
}
