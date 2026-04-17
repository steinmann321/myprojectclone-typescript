import { z } from "zod";
// type-coverage:ignore-next-line
export const HealthStatusSchema = z.object({
  status: z.enum(["ok", "degraded", "down"]),
  message: z.string(),
  version: z.string(),
  timestamp: z.string(),
});
// type-coverage:ignore-next-line
export type HealthStatus = z.infer<typeof HealthStatusSchema>;
