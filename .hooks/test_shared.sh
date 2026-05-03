#!/usr/bin/env bash
# Hook: shared/utils tests with coverage enforcement via vitest + Istanbul.
# coverage.include in vitest.config.ts ensures every source file is instrumented;
# the 90% threshold catches anything untested.
set -euo pipefail

cd shared

if ! bunx vitest run --coverage; then
  echo ""
  echo "[test_shared] FAILED: vitest (test failure or coverage)"
  echo "Two possible causes — check output above:"
  echo "  1. Test assertion failed: fix the utility or the test logic."
  echo "  2. Coverage below 90% per-file (lines/functions/branches): add real tests."
  echo ""
  echo "Shared utils are pure functions — every branch and edge case must be covered explicitly."
  echo "Assert specific return values or thrown errors for concrete inputs, including invalid ones."
  echo "Forbidden:"
  echo "  - Filler assertions: expect(fn).toBeDefined(), expect(result).toBeTruthy()"
  echo "  - /* istanbul ignore */ to hide coverage gaps"
  echo "  - Lowering thresholds in vitest.config.ts"
  echo "Reproduce: bun run --cwd shared test"
  exit 1
fi
