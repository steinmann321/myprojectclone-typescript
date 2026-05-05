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
  [[ "$file" == *.yaml ]] || [[ "$file" == *.yml ]] || continue
  [ -f "$file" ] || continue
  if ! "$PYTHON" -c "import yaml, sys; yaml.safe_load(open(sys.argv[1]))" "$file" 2>/dev/null; then
    echo "  $file" >&2
    violations=$((violations + 1))
  fi
done < <(git diff --cached --name-only --diff-filter=ACM)

if [ "$violations" -gt 0 ]; then
  echo "ERROR: Invalid YAML in the file(s) above." >&2
  exit 1
fi
