#!/usr/bin/env bash
# Hook: Backend tests with coverage enforcement via vitest + Istanbul.
# coverage.include in vitest.config.ts ensures every source file is instrumented;
# the 90% threshold catches anything untested.
set -euo pipefail

cd backend

# prisma generate already ran in Phase 8 (build_backend.sh).
# With fail_fast:true, Phase 9 only runs if Phase 8 succeeded,
# so the generated client is already on disk — no need to regenerate.
if ! DATABASE_URL="file:./data/test.db" bunx vitest run --coverage; then
  echo ""
  echo "[test_backend] FAILED: vitest (test failure or coverage)"
  echo "Two possible causes — check output above:"
  echo "  1. Test assertion failed: fix the code or the test logic."
  echo "  2. Coverage below 90% per-file (lines/functions/branches): add real tests."
  echo ""
  echo "Tests must verify behavior: arrange inputs, call the unit, assert specific outputs or side-effects."
  echo "Every branch (if/else, guard, throw) must be exercised by a dedicated test case."
  echo "Forbidden:"
  echo "  - Filler assertions: expect(x).toBeDefined(), expect(true).toBe(true)"
  echo "  - Mocking the entire module under test (no real logic is exercised)"
  echo "  - test.skip() to defer a failing test"
  echo "  - /* istanbul ignore */ to hide coverage gaps"
  echo "  - Lowering thresholds in vitest.config.ts"
  echo "Reproduce: DATABASE_URL=\"file:./data/test.db\" bun run --cwd backend test"
  exit 1
fi
