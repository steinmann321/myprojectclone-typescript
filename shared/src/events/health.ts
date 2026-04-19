import type { HealthStatus } from "../models/health";
import type { IsoTimestamp } from "../types/primitives";

export type HealthDegradedEvent = {
  readonly type: "health.degraded";
  readonly payload: {
    readonly previousStatus: HealthStatus["status"];
    readonly currentStatus: "degraded" | "down";
    readonly timestamp: IsoTimestamp;
  };
};

export type HealthRestoredEvent = {
  readonly type: "health.restored";
  readonly payload: {
    readonly status: HealthStatus;
    readonly timestamp: IsoTimestamp;
  };
};

export type HealthEvent = HealthDegradedEvent | HealthRestoredEvent;
