#!/usr/bin/env bash
set -euo pipefail

violations=0

while IFS= read -r file; do
  [[ "$file" == *.json ]] || continue
  [ -f "$file" ] || continue
  if ! python3 -m json.tool "$file" > /dev/null 2>&1; then
    echo "  $file" >&2
    violations=$((violations + 1))
  fi
done < <(git diff --cached --name-only --diff-filter=ACM)

if [ "$violations" -gt 0 ]; then
  echo "ERROR: Invalid JSON in the file(s) above." >&2
  exit 1
fi
