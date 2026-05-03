#!/usr/bin/env bash
set -euo pipefail

cd backend

if ! bunx prisma migrate diff \
  --from-migrations prisma/migrations \
  --to-schema-datamodel prisma/schema.prisma \
  --exit-code; then
  echo ""
  echo "[prisma_migrate_drift] FAILED: schema.prisma is out of sync with migrations"
  echo "The schema has changes not reflected in any migration file."
  echo "Fix: bun run --cwd backend db:migrate"
  echo "Forbidden:"
  echo "  - Editing existing migration SQL files — migrations are immutable history"
  echo "  - Deleting migration files to resolve the drift"
  echo "  - Squashing migrations to paper over the mismatch"
  echo "Reproduce: cd backend && bunx prisma migrate diff --from-migrations prisma/migrations --to-schema-datamodel prisma/schema.prisma --exit-code"
  exit 1
fi
