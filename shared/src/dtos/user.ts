import { z } from "zod";
import { UserRoleSchema } from "../models/user";

// type-coverage:ignore-next-line
export const CreateUserSchema = z.object({
  email: z.string().email(),
  name: z.string().min(1),
  role: UserRoleSchema,
});
// type-coverage:ignore-next-line
export type CreateUserInput = z.infer<typeof CreateUserSchema>;
export type ApiResponse<T> = { ok: true; data: T };
type ApiError = { ok: false; error: string };
export type ApiResultPayload<T> = ApiResponse<T> | ApiError;
