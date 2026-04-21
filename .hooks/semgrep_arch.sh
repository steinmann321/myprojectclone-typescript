#!/bin/bash
# Hook: Cross-package boundary enforcement (backend ↔ frontend)
# Ensures backend and frontend never import each other via relative paths.
# dep-cruiser runs per-package and cannot catch this; semgrep closes the gap.
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v semgrep &> /dev/null; then
  echo "Error: semgrep not found. Install dependencies: pip install semgrep" >&2
  exit 1
fi

semgrep scan --config .semgrep/arch.yml \
  backend/src \
  frontend/app frontend/components frontend/lib \
  --error
