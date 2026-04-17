#!/bin/bash
# Hook: Backend architecture validation with dependency-cruiser
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$REPO_ROOT/backend"
"$REPO_ROOT/node_modules/.bin/depcruise" --config ./.dependency-cruiser.cjs src
