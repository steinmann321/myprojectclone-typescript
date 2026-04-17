#!/usr/bin/env bash
set -euo pipefail

if ! command -v osv-scanner &>/dev/null; then
  echo "osv-scanner not found. Install with: brew install osv-scanner" >&2
  exit 1
fi

osv-scanner scan source --recursive .
