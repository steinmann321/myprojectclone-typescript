#!/usr/bin/env bash
# Hook: Frontend tests with coverage enforcement via vitest + Istanbul.
# coverage.include in vitest.config.ts ensures every source file is instrumented;
# the 90% threshold catches anything untested.
set -euo pipefail

cd frontend

if ! bunx vitest run --coverage; then
  echo ""
  echo "[test_frontend] FAILED: vitest (test failure or coverage)"
  echo "Two possible causes — check output above:"
  echo "  1. Test assertion failed: fix the code or the test logic."
  echo "  2. Coverage below 90% per-file (lines/functions/branches): add real tests."
  echo ""
  echo "Tests must assert specific rendered output or state changes, not just that a component mounts."
  echo "Every conditional render branch must have its own test case."
  echo "Forbidden:"
  echo "  - Filler assertions: expect(x).toBeDefined(), expect(x).toBeTruthy()"
  echo "  - Rendering a component without asserting anything meaningful about its output"
  echo "  - test.skip() to defer a failing test"
  echo "  - /* istanbul ignore */ to hide coverage gaps"
  echo "  - Lowering thresholds in vitest.config.ts"
  echo "Reproduce: bun run --cwd frontend test"
  exit 1
fi
