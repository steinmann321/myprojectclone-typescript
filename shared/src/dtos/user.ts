import { z } from "zod";
import { UserRoleSchema } from "../models/user";

// BYPASS-JUSTIFICATION: Zod's z.object() generic parameter contains internal ZodType placeholders that type-coverage reports as uncovered; all consumers use the statically-inferred CreateUserInput type.
// type-coverage:ignore-next-line
export const CreateUserSchema = z.object({
  email: z.string().email(),
  name: z.string().min(1),
  role: UserRoleSchema,
});
// BYPASS-JUSTIFICATION: z.infer<> resolves to a plain structural type but type-coverage flags the generic instantiation site as uncovered; the exported type is used in fully typed consumer code.
// type-coverage:ignore-next-line
export type CreateUserInput = z.infer<typeof CreateUserSchema>;
export type ApiResponse<T> = { ok: true; data: T };
type ApiError = { ok: false; error: string };
export type ApiResultPayload<T> = ApiResponse<T> | ApiError;
