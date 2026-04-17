#!/bin/bash
# Hook: Frontend architecture validation with dependency-cruiser
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$REPO_ROOT/frontend"
"$REPO_ROOT/node_modules/.bin/depcruise" --config ./.dependency-cruiser.cjs app components lib
