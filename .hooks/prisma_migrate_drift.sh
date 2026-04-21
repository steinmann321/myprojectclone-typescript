#!/usr/bin/env bash
set -euo pipefail
cd backend
bunx prisma migrate diff \
  --from-migrations prisma/migrations \
  --to-schema-datamodel prisma/schema.prisma \
  --exit-code
