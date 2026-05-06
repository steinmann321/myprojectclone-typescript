#!/usr/bin/env bash
set -euo pipefail

cd e2e

if ! bun run test; then
  echo ""
  echo "[e2e_tests] FAILED: Playwright"
  echo "Possible causes — check output above:"
  echo "  1. Assertion failed: fix the application code causing the failure."
  echo "  2. Element not found: verify selectors match current markup."
  echo "  3. Server failed to start: check backend/frontend startup logs."
  echo ""
  echo "E2E tests must assert real user-visible outcomes: visible text, navigation results, form feedback."
  echo "Forbidden:"
  echo "  - Increasing timeouts (timeout, navigationTimeout, actionTimeout): a timeout is a symptom,"
  echo "    not the root cause. Find why the element or state is not ready and fix that instead."
  echo "  - page.waitForTimeout(): a hard sleep is never the correct fix for a timing issue."
  echo "  - test.skip() to defer a failing test"
  echo "  - Asserting only that a page loaded without checking its content"
  echo "Reproduce: bun run test:e2e"
  exit 1
fi
