#!/usr/bin/env bash
set -euo pipefail

cd frontend

if ! bun run build; then
  echo ""
  echo "[build_frontend] FAILED: next build"
  echo "Fix the errors listed above."
  echo "Forbidden: ignoreBuildErrors, ignoreLintErrors in next.config.ts; @ts-ignore without justification."
  echo "Reproduce: bun run --cwd frontend build"
  exit 1
fi
