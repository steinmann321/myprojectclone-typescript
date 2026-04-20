#!/bin/bash
# Hook: E2E architecture validation with dependency-cruiser
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$REPO_ROOT/e2e"
"$REPO_ROOT/node_modules/.bin/depcruise" --config ./.dependency-cruiser.cjs constants tests fixtures.ts
