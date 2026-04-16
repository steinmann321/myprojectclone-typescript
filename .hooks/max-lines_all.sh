#!/usr/bin/env bash
# Hook: All TypeScript — max lines enforcement
set -euo pipefail

MAX_LINES_PROD=400
MAX_LINES_TEST=400
MAX_LINES_E2E=400
MAX_LINES_SHARED=200

violations=0

echo "Checking file sizes across all TypeScript components..."

# Backend production files (max 400)
while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_PROD" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_PROD for prod)" >&2
    violations=$((violations + 1))
  fi
done < <(find backend/src -type f -name "*.ts" ! -name "*.spec.ts" ! -name "*.test.ts" ! -name "main.ts")

# Backend test files (max 600)
while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_TEST" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_TEST for tests)" >&2
    violations=$((violations + 1))
  fi
done < <(find backend -type f \( -name "*.spec.ts" -o -name "*.test.ts" \))

# Frontend production files (max 400)
while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_PROD" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_PROD for prod)" >&2
    violations=$((violations + 1))
  fi
done < <(find frontend/src -type f \( -name "*.ts" -o -name "*.tsx" \) ! -name "*.spec.ts" ! -name "*.test.ts" ! -path "*/node_modules/*" ! -path "*/test/*")

# Frontend test files (max 600)
while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_TEST" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_TEST for tests)" >&2
    violations=$((violations + 1))
  fi
done < <(find frontend -type f \( -name "*.spec.ts" -o -name "*.test.ts" \) ! -path "*/node_modules/*" -o -path "*/test/*" ! -path "*/node_modules/*")

# E2E files (max 600)
while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_E2E" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_E2E for e2e)" >&2
    violations=$((violations + 1))
  fi
done < <(find e2e/tests -type f -name "*.ts")

# Shared package (max 200 - DTOs should be focused)
while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_SHARED" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_SHARED for shared types)" >&2
    violations=$((violations + 1))
  fi
done < <(find shared/src -type f -name "*.ts" ! -name "*.spec.ts" ! -name "*.test.ts")

if [ "$violations" -gt 0 ]; then
  echo "Found $violations file(s) exceeding size limits"
  exit 1
fi

echo "All files within size limits"
