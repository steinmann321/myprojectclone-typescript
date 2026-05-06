#!/bin/bash
# Hook: Shared architecture validation with dependency-cruiser
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cd "$REPO_ROOT/shared"

if ! "$REPO_ROOT/node_modules/.bin/depcruise" --config ./.dependency-cruiser.cjs src; then
  echo ""
  echo "[depcruise_shared] FAILED: architecture rule violated"
  echo "The violation above shows the rule name and the FROM → TO import. Rules enforced:"
  echo "  - no-circular: circular imports are forbidden"
  echo "  - not-to-test: production code must not import test files"
  echo "  - no-framework-imports: shared/ must be framework-agnostic"
  echo "    Must not import React, Next.js, NestJS, Fastify, or node:* — use Zod and plain TypeScript only"
  echo "  - Strict layer DAG — each layer may only import from layers to its left:"
  echo "    constants → errors → utils → types → models → dtos → events → contracts"
  echo "    Move the symbol to a lower layer or restructure to avoid the upward import"
  echo "  - no-import-from-contracts: only src/index.ts may re-export from contracts/"
  echo "Forbidden: adding exceptions or allowedFrom entries to .dependency-cruiser.cjs"
  echo "Reproduce: cd shared && depcruise --config .dependency-cruiser.cjs src"
  exit 1
fi
