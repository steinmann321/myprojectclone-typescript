export const env = {
  // BYPASS-JUSTIFICATION: Biome's noPropertyAccessFromIndexSignature rule requires bracket notation for process.env; dot access would trigger a different Biome error, leaving no compliant alternative.
  // biome-ignore lint/complexity/useLiteralKeys: noPropertyAccessFromIndexSignature requires bracket notation for process.env
  BACKEND_URL: process.env["BACKEND_URL"] ?? "http://localhost:3501",
} as const;
