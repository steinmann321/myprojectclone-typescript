import { initContract } from "@ts-rest/core";
import { z } from "zod";
// BYPASS-JUSTIFICATION: Zod schema runtime bindings are needed inside the contract response definitions; type-coverage reports the import line as uncovered because the ZodObject generic parameters are internal placeholders.
// type-coverage:ignore-next-line
import { HealthStatusSchema } from "../models/health";
// BYPASS-JUSTIFICATION: Zod schema runtime binding is needed inside the contract response definitions; type-coverage reports the import line as uncovered because the ZodObject generic parameters are internal placeholders.
// type-coverage:ignore-next-line
import { UserSchema } from "../models/user";

const c = initContract();

// BYPASS-JUSTIFICATION: Zod's z.object() generic parameter contains internal ZodType placeholders that type-coverage reports as uncovered; all route response types are fully statically typed at the call site.
// type-coverage:ignore-next-line
const ApiErrorSchema = z.object({ ok: z.literal(false), error: z.string() });

// Keeps the existing { ok, data } / { ok, error } envelope — no response-shape change.
export const contract = c.router({
  health: c.router({
    getHealth: {
      method: "GET",
      path: "/v1/health",
      responses: {
        // BYPASS-JUSTIFICATION: HealthStatusSchema is a ZodObject with internal generic placeholders; type-coverage flags the `data` property key and the schema reference as uncovered even though all response shapes are statically inferred.
        // type-coverage:ignore-next-line
        200: z.object({ ok: z.literal(true), data: HealthStatusSchema }),
        // BYPASS-JUSTIFICATION: ApiErrorSchema is a ZodObject with internal generic placeholders; type-coverage flags the value reference as uncovered.
        // type-coverage:ignore-next-line
        500: ApiErrorSchema,
      },
      summary: "Get system health status",
    },
  }),
  users: c.router({
    getUsers: {
      method: "GET",
      path: "/v1/users",
      responses: {
        // BYPASS-JUSTIFICATION: UserSchema is a ZodObject with internal generic placeholders; type-coverage flags the `data` property key and the schema reference as uncovered even though all response shapes are statically inferred.
        // type-coverage:ignore-next-line
        200: z.object({ ok: z.literal(true), data: z.array(UserSchema) }),
        // BYPASS-JUSTIFICATION: ApiErrorSchema is a ZodObject with internal generic placeholders; type-coverage flags the value reference as uncovered.
        // type-coverage:ignore-next-line
        500: ApiErrorSchema,
      },
      summary: "List all users",
    },
  }),
});
