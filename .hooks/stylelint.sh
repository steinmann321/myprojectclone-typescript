#!/bin/bash
# Hook: Frontend CSS linting with stylelint
set -euo pipefail

cd frontend

if ! bunx stylelint "app/**/*.css" "components/**/*.css" --allow-empty-input; then
  echo ""
  echo "[stylelint] FAILED: CSS violations detected"
  echo "Fix the violations listed above."
  echo "Forbidden:"
  echo "  - /* stylelint-disable */ or /* stylelint-disable-next-line */ inline suppressions"
  echo "  - Disabling or lowering rules in stylelint config"
  echo "Reproduce: cd frontend && bunx stylelint 'app/**/*.css' 'components/**/*.css'"
  exit 1
fi
