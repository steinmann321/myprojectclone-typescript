#!/usr/bin/env bash
set -euo pipefail

cd backend

if ! bunx prisma format --check; then
  echo ""
  echo "[prisma_format] FAILED: schema.prisma is not formatted"
  echo "Fix: run 'bunx prisma format' in backend/ — the formatter rewrites the schema automatically."
  echo "Do not manually adjust whitespace or indentation in schema.prisma."
  echo "Reproduce: cd backend && bunx prisma format --check"
  exit 1
fi
