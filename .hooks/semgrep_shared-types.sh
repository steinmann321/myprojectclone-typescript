#!/usr/bin/env bash
# Hook: Enforce shared types - prevent duplicate type definitions
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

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
