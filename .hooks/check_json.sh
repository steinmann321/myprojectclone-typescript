#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PYTHON="$REPO_ROOT/.venv-precommit/bin/python"
if [[ ! -x "$PYTHON" ]]; then
  echo "ERROR: Python venv not found. Run bash install.sh <name> to set up." >&2
  exit 1
fi

violations=0

while IFS= read -r file; do
  [[ "$file" == *.json ]] || continue
  [ -f "$file" ] || continue
  if ! "$PYTHON" -m json.tool "$file" > /dev/null 2>&1; then
    echo "  $file" >&2
    violations=$((violations + 1))
  fi
done < <(git diff --cached --name-only --diff-filter=ACM)

if [ "$violations" -gt 0 ]; then
  echo "ERROR: Invalid JSON in the file(s) above." >&2
  exit 1
fi
