#!/usr/bin/env bash
set -euo pipefail

MAX_LINES_PROD=400
MAX_LINES_TEST=400
MAX_LINES_E2E=400
MAX_LINES_SHARED=200

violations=0

while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_PROD" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_PROD)" >&2
    violations=$((violations + 1))
  fi
done < <(find backend/src -type f -name "*.ts" ! -name "*.spec.ts" ! -name "*.test.ts" ! -name "main.ts")

while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_TEST" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_TEST)" >&2
    violations=$((violations + 1))
  fi
done < <(find backend -type f \( -name "*.spec.ts" -o -name "*.test.ts" \) ! -path "*/node_modules/*")

while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_PROD" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_PROD)" >&2
    violations=$((violations + 1))
  fi
done < <(find frontend -type f \( -name "*.ts" -o -name "*.tsx" \) ! -name "*.spec.ts" ! -name "*.test.ts" ! -name "*.spec.tsx" ! -name "*.test.tsx" ! -path "*/node_modules/*" ! -path "*/.next/*")

while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_TEST" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_TEST)" >&2
    violations=$((violations + 1))
  fi
done < <(find frontend -type f \( -name "*.spec.ts" -o -name "*.test.ts" -o -name "*.spec.tsx" -o -name "*.test.tsx" \) ! -path "*/node_modules/*")

while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_E2E" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_E2E)" >&2
    violations=$((violations + 1))
  fi
done < <(find e2e/tests -type f -name "*.ts")

while IFS= read -r file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES_SHARED" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES_SHARED)" >&2
    violations=$((violations + 1))
  fi
done < <(find shared/src -type f -name "*.ts" ! -name "*.spec.ts" ! -name "*.test.ts")

if [ "$violations" -gt 0 ]; then
  echo "Found $violations file(s) exceeding size limits"
  exit 1
fi

echo "All files within size limits"
