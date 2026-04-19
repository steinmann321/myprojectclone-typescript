#!/usr/bin/env bash
# Hook: Floating promise detection via typescript-eslint.
# Biome cannot perform type-aware analysis; this minimal ESLint config
# runs only the two rules that require TypeScript's type checker:
#   - no-floating-promises  — unhandled Promise return values
#   - no-misused-promises   — async callbacks passed where sync is expected
set -euo pipefail
cd "$(dirname "$0")/.."

if ! bunx eslint --config eslint.promises.config.mjs; then
  echo "" >&2
  echo "ERROR: Floating promise violations detected (see above)." >&2
  echo "" >&2
  echo "Common fixes:" >&2
  echo "  no-floating-promises — await the call, or prepend 'void' if intentionally fire-and-forget" >&2
  echo "  no-misused-promises  — don't pass async callbacks to forEach/map/filter;" >&2
  echo "                         use 'for...of' with await, or Promise.all() instead" >&2
  exit 1
fi
