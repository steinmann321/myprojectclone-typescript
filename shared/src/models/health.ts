import { z } from "zod";
import { HEALTH_STATUSES } from "../constants/health";
import { IsoTimestampSchema, SemanticVersionSchema } from "../types/primitives";

// type-coverage:ignore-next-line
export const HealthStatusSchema = z.object({
  status: z.enum(HEALTH_STATUSES),
  message: z.string(),
  version: SemanticVersionSchema,
  timestamp: IsoTimestampSchema,
});
// type-coverage:ignore-next-line
export type HealthStatus = z.infer<typeof HealthStatusSchema>;
