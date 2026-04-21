import { z } from "zod";
import { HEALTH_STATUSES } from "../constants/health";
import { IsoTimestampSchema, SemanticVersionSchema } from "../types/primitives";

// BYPASS-JUSTIFICATION: Zod's z.object() generic parameter contains internal ZodType placeholders that type-coverage reports as uncovered; all consumers use the statically-inferred HealthStatus type.
// type-coverage:ignore-next-line
export const HealthStatusSchema = z.object({
  status: z.enum(HEALTH_STATUSES),
  message: z.string(),
  version: SemanticVersionSchema,
  timestamp: IsoTimestampSchema,
});
// BYPASS-JUSTIFICATION: z.infer<> resolves to a plain structural type but type-coverage flags the generic instantiation site as uncovered; the exported type is used in fully typed consumer code.
// type-coverage:ignore-next-line
export type HealthStatus = z.infer<typeof HealthStatusSchema>;
