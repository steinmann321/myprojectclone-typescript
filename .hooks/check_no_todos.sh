#!/usr/bin/env bash
set -euo pipefail

# Ban TODO/FIXME/HACK/XXX comment markers in source files.
# These become invisible technical debt at scale — open a tracked issue instead.
# Scoped to tracked .ts/.tsx files via git ls-files (excludes generated/untracked paths).

PATTERN='(TODO|FIXME|HACK|XXX)(\s|:|\(|$)'

found=0

while IFS= read -r file; do
  matches=$(grep -nE "$PATTERN" "$file" 2>/dev/null || true)
  if [[ -n "$matches" ]]; then
    echo "ERROR: stale comment marker in $file:"
    echo "$matches"
    echo ""
    found=1
  fi
done < <(git ls-files '*.ts' '*.tsx')

if [[ $found -eq 1 ]]; then
  echo "TODO/FIXME/HACK/XXX markers are not allowed. Open a tracked issue instead."
  exit 1
fi
