#!/bin/bash
# Hook: Cross-package boundary enforcement (backend ↔ frontend)
# Ensures backend and frontend never import each other via relative paths.
# dep-cruiser runs per-package and cannot catch this; semgrep closes the gap.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SEMGREP="$REPO_ROOT/.venv-precommit/bin/semgrep"
if [[ ! -x "$SEMGREP" ]]; then
  echo "ERROR: semgrep not found in .venv-precommit. Run bash install.sh <name> to set up." >&2
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/arch.yml \
  backend/src \
  frontend/app frontend/components frontend/lib \
  --error; then
  echo ""
  echo "[semgrep_arch] FAILED: cross-package boundary violation"
  echo "The rule message above states the exact location."
  echo "Backend and frontend are isolated packages — they communicate via HTTP API only."
  echo "If a type must cross the boundary, define it in shared/src/ and import from '@myprojectclone-typescript/shared'."
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/arch.yml backend/src frontend/app frontend/components frontend/lib --error"
  exit 1
fi
