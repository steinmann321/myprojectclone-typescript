#!/bin/bash
# Hook: E2E architecture validation with dependency-cruiser
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$REPO_ROOT/e2e"

if ! "$REPO_ROOT/node_modules/.bin/depcruise" --config ./.dependency-cruiser.cjs constants tests fixtures.ts; then
  echo ""
  echo "[depcruise_e2e] FAILED: architecture rule violated"
  echo "The violation above shows the rule name and the FROM → TO import. Rules enforced:"
  echo "  - no-circular: circular imports are forbidden"
  echo "  - no-unresolvable: fix or delete the broken local import path"
  echo "  - constants-no-tests: constants/ is a leaf layer — it must not import from tests/ or fixtures"
  echo "  - fixtures-no-tests: fixtures are consumed by tests, not the other way around"
  echo "Forbidden: adding exceptions or allowedFrom entries to .dependency-cruiser.cjs"
  echo "Reproduce: cd e2e && depcruise --config .dependency-cruiser.cjs constants tests fixtures.ts"
  exit 1
fi
