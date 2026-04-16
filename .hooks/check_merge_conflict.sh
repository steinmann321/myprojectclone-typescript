#!/usr/bin/env bash
set -euo pipefail

violations=0

while IFS= read -r file; do
  [ -f "$file" ] || continue
  if grep -q "^<<<<<<< " "$file" 2>/dev/null; then
    echo "  $file" >&2
    violations=$((violations + 1))
  fi
done < <(git diff --cached --name-only --diff-filter=ACM)

if [ "$violations" -gt 0 ]; then
  echo "ERROR: Merge conflict markers found in the file(s) above." >&2
  echo "Resolve all <<<<<<< sections to their correct final state." >&2
  exit 1
fi
