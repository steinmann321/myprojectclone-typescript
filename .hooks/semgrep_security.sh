#!/bin/bash
# Hook: Security rules — all modules (backend + frontend + e2e + shared)
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v semgrep &> /dev/null; then
    echo "Error: semgrep not found. Install dependencies: pip install semgrep" >&2
    exit 1
fi

semgrep scan --config .semgrep/security.yml \
  backend/src \
  frontend/app frontend/components frontend/lib \
  e2e \
  shared/src \
  --error
