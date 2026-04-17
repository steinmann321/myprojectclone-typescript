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
// type-coverage:ignore-next-line
export const CreateUserSchema = z.object({
  email: z.string().email(),
  name: z.string().min(1),
  role: UserRoleSchema,
});
// type-coverage:ignore-next-line
export type CreateUserInput = z.infer<typeof CreateUserSchema>;
export type ApiResponse<T> = { ok: true; data: T };
export type ApiError = { ok: false; error: string };
export type ApiResult<T> = ApiResponse<T> | ApiError;
