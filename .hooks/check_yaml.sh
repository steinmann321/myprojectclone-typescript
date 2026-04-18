#!/usr/bin/env bash
set -euo pipefail

if ! python3 -c "import yaml" 2>/dev/null; then
  echo "ERROR: PyYAML is not installed. Install with: pip3 install pyyaml" >&2
  exit 1
fi

violations=0

while IFS= read -r file; do
  [[ "$file" == *.yaml ]] || [[ "$file" == *.yml ]] || continue
  [ -f "$file" ] || continue
  if ! python3 -c "import yaml, sys; yaml.safe_load(open(sys.argv[1]))" "$file" 2>/dev/null; then
    echo "  $file" >&2
    violations=$((violations + 1))
  fi
done < <(git diff --cached --name-only --diff-filter=ACM)

if [ "$violations" -gt 0 ]; then
  echo "ERROR: Invalid YAML in the file(s) above." >&2
  exit 1
fi
