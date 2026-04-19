import { z } from "zod";
export const UserRoleSchema = z.enum(["admin", "member", "viewer"]);
// type-coverage:ignore-next-line
export const UserSchema = z.object({
  id: z.string(),
  email: z.string().email(),
  name: z.string(),
  role: UserRoleSchema,
  createdAt: z.string(),
});
// type-coverage:ignore-next-line
export type User = z.infer<typeof UserSchema>;
