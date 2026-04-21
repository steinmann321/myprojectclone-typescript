#!/usr/bin/env bash
# Hook: Backend tests with coverage enforcement via vitest + Istanbul.
# coverage.include in vitest.config.ts ensures every source file is instrumented;
# the 90% threshold catches anything untested.
set -euo pipefail

cd backend

# prisma generate already ran in Phase 8 (build_backend.sh).
# With fail_fast:true, Phase 9 only runs if Phase 8 succeeded,
# so the generated client is already on disk — no need to regenerate.
DATABASE_URL="file:./data/test.db" bunx vitest run --coverage
