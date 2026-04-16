import { z } from "zod";
export const HealthStatusSchema = z.object({
  status: z.enum(["ok", "degraded", "down"]),
  message: z.string(),
  version: z.string(),
  timestamp: z.string(),
});
export type HealthStatus = z.infer<typeof HealthStatusSchema>;
