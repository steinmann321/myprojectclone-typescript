#!/bin/bash
# Hook: Backend architecture validation with dependency-cruiser
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$REPO_ROOT/backend"

if ! "$REPO_ROOT/node_modules/.bin/depcruise" --config ./.dependency-cruiser.cjs src; then
  echo ""
  echo "[depcruise_backend] FAILED: architecture rule violated"
  echo "The violation above shows the rule name and the FROM → TO import. Rules enforced:"
  echo "  - no-circular: extract shared logic to a lower layer"
  echo "  - no-unresolvable: fix or delete the broken local import path"
  echo "  - not-to-test: production code must not import test files"
  echo "  - services-no-controllers: services must not import controllers — data flows upward only"
  echo "  - prisma-no-feature-imports: prisma/ is infrastructure — it must not import any feature module"
  echo "  - no-cross-feature-internals: cross-feature imports must go through a feature's index.ts barrel"
  echo "    Never import internal files of another feature directly"
  echo "  - ts-rest-nest-controllers-only: @ts-rest/* may only be imported in *.controller.ts files"
  echo "Forbidden: adding exceptions or allowedFrom entries to .dependency-cruiser.cjs"
  echo "Reproduce: cd backend && depcruise --config .dependency-cruiser.cjs src"
  exit 1
fi
