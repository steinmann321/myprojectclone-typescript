export interface HealthStatus {
  status: "ok" | "degraded" | "down";
  message: string;    // Text served from DB fixture
  version: string;
  timestamp: string;  // ISO 8601
}
