#!/bin/bash
# Hook: Verify every ts-rest contract route has a @TsRestHandler in a controller
set -euo pipefail

CONTRACT="shared/src/contracts/api.ts"
CONTROLLERS_DIR="backend/src"

if [ ! -f "$CONTRACT" ]; then
  echo "Error: contract file not found at $CONTRACT" >&2
  exit 1
fi

# Extract leaf route key names from the contract.
# Strategy: a "leaf" route key is a property name that immediately precedes a
# block containing "method:" (distinguishing it from c.router({...}) blocks).
leaf_keys=$(awk '
  BEGIN { prev_key = "" }
  /^    [a-z][a-zA-Z]+: \{$/ {
    split($0, parts, ":")
    key = parts[1]
    gsub(/^[ \t]+/, "", key)
    prev_key = key
  }
  /method:/ && prev_key != "" {
    print prev_key
    prev_key = ""
  }
' "$CONTRACT")

if [ -z "$leaf_keys" ]; then
  echo "Warning: no leaf routes found in $CONTRACT — skipping check" >&2
  exit 0
fi

# Collect all @TsRestHandler references from controller files.
# sed extracts the argument after "contract." from @TsRestHandler(contract.<path>).
# Using sed instead of grep -P for portability (BSD grep on macOS lacks -P support).
handler_refs=""
while IFS= read -r -d '' controller; do
  refs=$(sed -n 's/.*@TsRestHandler(contract\.\([^)]*\)).*/\1/p' "$controller" 2>/dev/null || true)
  if [ -n "$refs" ]; then
    handler_refs="$handler_refs $refs"
  fi
done < <(find "$CONTROLLERS_DIR" -name "*.controller.ts" -not -name "*.spec.ts" -print0 2>/dev/null)

missing=""
while IFS= read -r key; do
  [ -z "$key" ] && continue
  if ! echo "$handler_refs" | grep -qw "$key"; then
    missing="$missing\n  $key (no @TsRestHandler(contract.*.$key) found)"
  fi
done <<< "$leaf_keys"

if [ -n "$missing" ]; then
  echo "ERROR: The following contract routes have no @TsRestHandler implementation:" >&2
  printf '%b\n' "$missing" >&2
  echo "" >&2
  echo "Every route defined in $CONTRACT must have a corresponding" >&2
  echo "@TsRestHandler(contract.<router>.<key>) in $CONTROLLERS_DIR/**/*.controller.ts" >&2
  exit 1
fi

count=$(echo "$leaf_keys" | wc -l | tr -d ' ')
echo "Contract completeness check passed: $count route(s) implemented."
