#!/usr/bin/env bash
set -euo pipefail

# Verify that the union of env keys defined in backend/src/env.ts and
# frontend/lib/env.ts exactly matches the keys declared in .env.example.
#
# Prevents:
#   - New env vars added to code but not documented in .env.example
#   - Keys documented in .env.example but never consumed by any service
#
# File paths can be overridden via env vars for testing:
#   BACKEND_ENV_FILE, FRONTEND_ENV_FILE, ENV_EXAMPLE_FILE

ROOT="$(git rev-parse --show-toplevel)"

BACKEND_ENV_FILE="${BACKEND_ENV_FILE:-$ROOT/backend/src/env.ts}"
FRONTEND_ENV_FILE="${FRONTEND_ENV_FILE:-$ROOT/frontend/lib/env.ts}"
ENV_EXAMPLE_FILE="${ENV_EXAMPLE_FILE:-$ROOT/.env.example}"

# Extract keys from .env.example — non-comment, non-blank lines of the form KEY=...
example_keys=$(grep -E '^[A-Z][A-Z0-9_]+=' "$ENV_EXAMPLE_FILE" | cut -d= -f1 | sort)

# Extract keys from an env.ts file — all-caps identifiers immediately before a colon,
# ignoring comment lines (which start with optional whitespace then //)
extract_ts_keys() {
  grep -E '^[[:space:]]+[A-Z][A-Z0-9_]+:' "$1" \
    | grep -v '^[[:space:]]*//' \
    | sed 's/^[[:space:]]*//' \
    | cut -d: -f1 \
    | sort
}

backend_keys=$(extract_ts_keys "$BACKEND_ENV_FILE")
frontend_keys=$(extract_ts_keys "$FRONTEND_ENV_FILE")

# Union of keys across both env.ts files (deduplicated)
ts_keys=$(printf '%s\n%s\n' "$backend_keys" "$frontend_keys" | sort -u)

# Keys present in ts files but absent from .env.example
missing_from_example=$(comm -23 <(echo "$ts_keys") <(echo "$example_keys") || true)

# Keys present in .env.example but absent from all ts files
missing_from_ts=$(comm -23 <(echo "$example_keys") <(echo "$ts_keys") || true)

errors=0

if [ -n "$missing_from_example" ]; then
  echo "ERROR: env var(s) defined in env.ts but missing from .env.example:" >&2
  echo "$missing_from_example" | sed 's/^/  - /' >&2
  errors=1
fi

if [ -n "$missing_from_ts" ]; then
  echo "ERROR: env var(s) in .env.example but not consumed in any env.ts:" >&2
  echo "$missing_from_ts" | sed 's/^/  - /' >&2
  errors=1
fi

if [ "$errors" -eq 1 ]; then
  echo "" >&2
  echo "  Keep backend/src/env.ts, frontend/lib/env.ts, and .env.example in sync." >&2
  exit 1
fi
