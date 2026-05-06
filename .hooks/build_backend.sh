#!/usr/bin/env bash
set -euo pipefail

cd backend
trap 'rm -rf .dist-check' EXIT

if ! bunx prisma generate; then
  echo ""
  echo "[build_backend] FAILED: prisma generate"
  echo "The Prisma schema is invalid or the client could not be generated."
  echo "Fix: Correct backend/prisma/schema.prisma. Do NOT skip generation."
  echo "Reproduce: bun run --cwd backend db:generate"
  exit 1
fi

if ! bunx tsc --outDir .dist-check; then
  echo ""
  echo "[build_backend] FAILED: TypeScript compilation"
  echo "Fix the type errors listed above."
  echo "Forbidden: @ts-ignore, @ts-expect-error without justification, skipLibCheck, loosening tsconfig strictness."
  echo "Reproduce: bun run typecheck:backend"
  exit 1
fi
