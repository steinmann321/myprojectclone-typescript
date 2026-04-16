import { type ApiResult, type User, UserRoleSchema } from "@myproject/shared";
import { Hono } from "hono";
import { prisma } from "../db";

export const usersRouter = new Hono();

usersRouter.get("/users", async (c) => {
  const rows = await prisma.user.findMany({ orderBy: { createdAt: "asc" } });
  const users: User[] = rows.map((r) => ({
    id: r.id,
    email: r.email,
    name: r.name,
    role: UserRoleSchema.parse(r.role),
    createdAt: r.createdAt.toISOString(),
  }));
  return c.json<ApiResult<User[]>>({ ok: true, data: users });
});
