export const env = {
  // biome-ignore lint/complexity/useLiteralKeys: noPropertyAccessFromIndexSignature requires bracket notation for process.env
  BACKEND_URL: process.env["BACKEND_URL"] ?? "http://localhost:3501",
} as const;
