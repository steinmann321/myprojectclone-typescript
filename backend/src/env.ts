export const env = {
  BACKEND_PORT: Number.parseInt(Bun.env.BACKEND_PORT ?? "3001", 10),
  DATABASE_URL: Bun.env.DATABASE_URL ?? "file:./data/myproject.db",
} as const;
