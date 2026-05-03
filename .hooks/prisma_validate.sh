#!/usr/bin/env bash
set -euo pipefail

cd backend

if ! bunx prisma validate; then
  echo ""
  echo "[prisma_validate] FAILED: schema.prisma is invalid"
  echo "Fix the schema errors listed above in backend/prisma/schema.prisma."
  echo "Common causes: unknown field types, missing @relation targets, invalid model references."
  echo "Reproduce: cd backend && bunx prisma validate"
  exit 1
fi
