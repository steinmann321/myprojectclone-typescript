#!/usr/bin/env bash
set -euo pipefail

violations=0

while IFS= read -r file; do
  [[ "$file" == *.toml ]] || continue
  [ -f "$file" ] || continue
  if ! python3 -c "import tomllib, sys; tomllib.load(open(sys.argv[1], 'rb'))" "$file" 2>/dev/null; then
    echo "  $file" >&2
    violations=$((violations + 1))
  fi
done < <(git diff --cached --name-only --diff-filter=ACM)

if [ "$violations" -gt 0 ]; then
  echo "ERROR: Invalid TOML in the file(s) above." >&2
  exit 1
fi
