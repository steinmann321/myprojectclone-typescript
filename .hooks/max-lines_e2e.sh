#!/bin/bash
# Hook: E2E max lines check (600 lines limit)
set -euo pipefail

MAX_LINES=600
FILES=$(find e2e/tests -type f \( -name "*.ts" -o -name "*.tsx" \) 2>/dev/null || true)

if [ -z "$FILES" ]; then
    exit 0
fi

for f in $FILES; do
    lines=$(wc -l < "$f" | tr -d "[:space:]")
    if [ "$lines" -gt $MAX_LINES ]; then
        echo "Error: $f exceeds limit ($MAX_LINES lines)" >&2
        exit 1
    fi
done
