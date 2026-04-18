#!/usr/bin/env bash
# Hook: Enforce shared types - prevent duplicate type definitions
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v semgrep &> /dev/null; then
  echo "Error: semgrep not found. Install dependencies: pip install semgrep" >&2
  exit 1
fi

echo "Checking for type definitions outside shared package..."

# Run semgrep to enforce shared types
semgrep scan \
  --config .semgrep/shared-types.yml \
  backend/src \
  frontend/app \
  frontend/components \
  frontend/lib \
  --error

echo "All types are properly imported from @myproject/shared"
