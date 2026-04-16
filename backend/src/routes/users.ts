import type { ApiResult, User } from "@myproject/shared";
import { db } from "../db";
import { json } from "../router";

interface UserRow {
  id: string;
  email: string;
  name: string;
  role: "admin" | "member" | "viewer";
  created_at: string;
}

export function getUsersHandler(_req: Request): Response {
  const rows = db
    .query<UserRow, []>("SELECT id, email, name, role, created_at FROM users ORDER BY created_at")
    .all();

  const users: User[] = rows.map((r) => ({
    id: r.id,
    email: r.email,
    name: r.name,
    role: r.role,
    createdAt: r.created_at,
  }));

  const result: ApiResult<User[]> = { data: users, ok: true };
  return json(result);
}
