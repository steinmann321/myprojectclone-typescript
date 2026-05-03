#!/usr/bin/env bash
set -euo pipefail

if ! bunx jscpd --config .jscpdrc \
  backend/src \
  frontend/app \
  frontend/components \
  frontend/lib \
  e2e/tests \
  shared/src; then
  echo ""
  echo "[jscpd] FAILED: duplicate code detected (threshold: 0, minLines: 5, minTokens: 50)"
  echo "The output above shows the duplicated blocks and their locations."
  echo "Fix: extract the duplicated logic into a shared function, hook, or constant."
  echo "  - Logic shared across backend features → backend/src/"
  echo "  - Logic shared across frontend → frontend/lib/"
  echo "  - Logic shared across packages → shared/src/utils/"
  echo "  - Test helpers shared across e2e specs → e2e/ (a dedicated fixtures or helpers directory)"
  echo "Forbidden:"
  echo "  - Raising 'threshold', 'minLines', or 'minTokens' in .jscpdrc"
  echo "  - Adding paths to the 'ignore' array in .jscpdrc to hide duplication"
  echo "Reproduce: bunx jscpd --config .jscpdrc backend/src frontend/app frontend/components frontend/lib e2e/tests shared/src"
  exit 1
fi
