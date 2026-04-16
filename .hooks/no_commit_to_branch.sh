#!/usr/bin/env bash
set -euo pipefail

PROTECTED_BRANCH="main"
current_branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "")

if [ "$current_branch" = "$PROTECTED_BRANCH" ]; then
  echo "ERROR: Direct commits to 'main' are not allowed." >&2
  echo "Switch to a feature branch: git switch -c feat/<your-feature-name>" >&2
  exit 1
fi
