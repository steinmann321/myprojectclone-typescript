#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if ! bunx @biomejs/biome@2.4.12 check .; then
  echo "" >&2
  echo "ERROR: Biome format/lint check failed (see violations above)." >&2
  echo "" >&2
  echo "Common fixes:" >&2
  echo "  noParameterAssign    — use a local variable instead of reassigning a parameter" >&2
  echo "  useNamingConvention  — camelCase: vars/functions | PascalCase: types/classes/Zod schemas | CONSTANT_CASE: consts" >&2
  echo "  noReExportAll        — replace 'export * from' with explicit named exports" >&2
  echo "  noExplicitAny        — replace 'any' with a real type or 'unknown'" >&2
  echo "  useLiteralKeys       — if triggered on process.env or Bun.env: access must go through" >&2
  echo "                         frontend/lib/env.ts or backend/src/env.ts — never inline" >&2
  echo "" >&2
  echo "Auto-fix (format + safe lint fixes): bunx @biomejs/biome@2.4.12 check --write ." >&2
  exit 1
fi
