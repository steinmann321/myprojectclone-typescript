export const env = {
  BACKEND_PORT: Number.parseInt(Bun.env.BACKEND_PORT ?? "3001", 10),
  BACKEND_DB_PATH: Bun.env.BACKEND_DB_PATH ?? "./data/myproject.db",
} as const;
