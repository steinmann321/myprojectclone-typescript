export const env = {
  // biome-ignore lint/complexity/useLiteralKeys: noPropertyAccessFromIndexSignature requires bracket notation for Bun.env
  BACKEND_PORT: Number.parseInt(Bun.env["BACKEND_PORT"] ?? "3501", 10),
  // biome-ignore lint/complexity/useLiteralKeys: noPropertyAccessFromIndexSignature requires bracket notation for Bun.env
  DATABASE_URL: Bun.env["DATABASE_URL"] ?? "file:./data/myproject.db",
} as const;
