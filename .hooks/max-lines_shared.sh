#!/usr/bin/env bash
# Hook: Shared package — max lines (200 per file for DTOs)
set -euo pipefail

MAX_LINES=200

find shared/src -type f \( -name "*.ts" ! -name "*.spec.ts" ! -name "*.test.ts" \) | while read file; do
  lines=$(wc -l < "$file")
  if [ "$lines" -gt "$MAX_LINES" ]; then
    echo "ERROR: $file has $lines lines (max $MAX_LINES)" >&2
    exit 1
  fi
done

echo "All shared package files meet size requirements"
