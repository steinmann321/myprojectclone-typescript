export const env = {
  // BYPASS-JUSTIFICATION: Biome's noPropertyAccessFromIndexSignature rule requires bracket notation for Bun.env; dot access would trigger a different Biome error, leaving no compliant alternative.
  // biome-ignore lint/complexity/useLiteralKeys: noPropertyAccessFromIndexSignature requires bracket notation for Bun.env
  BACKEND_PORT: Number.parseInt(Bun.env["BACKEND_PORT"] ?? "3501", 10),
  // BYPASS-JUSTIFICATION: Biome's noPropertyAccessFromIndexSignature rule requires bracket notation for Bun.env; dot access would trigger a different Biome error, leaving no compliant alternative.
  // biome-ignore lint/complexity/useLiteralKeys: noPropertyAccessFromIndexSignature requires bracket notation for Bun.env
  DATABASE_URL: Bun.env["DATABASE_URL"] ?? "file:./data/myprojectclone-typescript.db",
} as const;
