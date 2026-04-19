#!/bin/bash
# Hook: Shared architecture enforcement
# 1. Internal layer structure + naming conventions (shared/src/)
# 2. Consumer redefinition blocking (backend/ + frontend/)
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v semgrep &> /dev/null; then
  echo "Error: semgrep not found. Install dependencies: pip install semgrep" >&2
  exit 1
fi

echo "Checking shared layer structure and naming conventions..."
semgrep scan --config .semgrep/shared-structure.yml shared/src --error

echo "Checking for shared pattern redefinitions in consumers..."
semgrep scan --config .semgrep/shared-consumers.yml backend/src frontend/app frontend/components frontend/lib --error

echo "Shared architecture enforcement passed."
