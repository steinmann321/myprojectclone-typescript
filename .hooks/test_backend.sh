#!/usr/bin/env bash
# Hook: Backend tests with 90% coverage threshold enforcement
set -euo pipefail

cd backend
bunx prisma generate

# Run tests with coverage — fails immediately if no test files exist
output=$(DATABASE_URL="file:./data/test.db" bun test --coverage 2>&1)
echo "$output"

# Parse "All files" coverage line and enforce 90% on both functions and lines
funcs=$(echo "$output" | awk '/^All files/{print $4}')
lines=$(echo "$output" | awk '/^All files/{print $6}')

if [ -z "$funcs" ] || [ -z "$lines" ]; then
  echo "ERROR: Could not parse coverage output." >&2
  exit 1
fi

threshold=90
failed=0

if awk "BEGIN{exit !($funcs < $threshold)}"; then
  echo "ERROR: Function coverage $funcs% is below $threshold%" >&2
  failed=1
fi

if awk "BEGIN{exit !($lines < $threshold)}"; then
  echo "ERROR: Line coverage $lines% is below $threshold%" >&2
  failed=1
fi

[ "$failed" -eq 0 ] || exit 1
echo "Coverage OK — functions: $funcs%, lines: $lines%"
