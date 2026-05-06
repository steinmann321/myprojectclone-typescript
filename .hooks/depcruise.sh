#!/bin/bash
# Hook: Frontend architecture validation with dependency-cruiser
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$REPO_ROOT/frontend"

if ! "$REPO_ROOT/node_modules/.bin/depcruise" --config ./.dependency-cruiser.cjs app components lib; then
  echo ""
  echo "[depcruise_frontend] FAILED: architecture rule violated"
  echo "The violation above shows the rule name and the FROM → TO import. Rules enforced:"
  echo "  - no-circular: extract the shared dependency to a lower layer"
  echo "  - no-unresolvable: fix or delete the broken local import path"
  echo "  - not-to-test: production code must not import test files"
  echo "  - lib-no-app-import: lib/ is a utility layer — it must not import from app/ or components/"
  echo "  - components-no-app-import: components/ must not import from app/ (app/ is the consumer)"
  echo "  - ts-rest-client-single-location: only lib/api-client.ts may import @ts-rest/*"
  echo "    All other code must use the shared apiClient singleton from lib/api-client.ts"
  echo "Forbidden: adding exceptions or allowedFrom entries to .dependency-cruiser.cjs"
  echo "Reproduce: cd frontend && depcruise --config .dependency-cruiser.cjs app components lib"
  exit 1
fi
