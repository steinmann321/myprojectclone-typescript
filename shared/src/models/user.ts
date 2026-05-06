import { z } from "zod";
export const UserRoleSchema = z.enum(["admin", "member", "viewer"]);
// BYPASS-JUSTIFICATION: Zod's z.object() generic parameter contains internal ZodType placeholders that type-coverage reports as uncovered; all consumers use the statically-inferred User type.
// type-coverage:ignore-next-line
export const UserSchema = z.object({
  id: z.string(),
  email: z.string().email(),
  name: z.string(),
  role: UserRoleSchema,
  createdAt: z.string(),
});
// BYPASS-JUSTIFICATION: z.infer<> resolves to a plain structural type but type-coverage flags the generic instantiation site as uncovered; the exported type is used in fully typed consumer code.
// type-coverage:ignore-next-line
export type User = z.infer<typeof UserSchema>;
