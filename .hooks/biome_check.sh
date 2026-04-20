#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

biome_output=$(bunx @biomejs/biome@2.4.12 check --write . 2>&1)
echo "$biome_output"

if echo "$biome_output" | grep -qE "Fixed [0-9]+ file"; then
  echo "" >&2
  echo "Biome auto-fixed formatting/imports — changes written to disk." >&2
  echo "Please review, git add the fixed files, and re-commit." >&2
  exit 1
fi

if ! bunx @biomejs/biome@2.4.12 check .; then
  echo "" >&2
  echo "ERROR: Biome found issues that cannot be auto-fixed — see violations above." >&2
  exit 1
fi
