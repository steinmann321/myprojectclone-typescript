#!/usr/bin/env bash
set -euo pipefail

if ! command -v osv-scanner &>/dev/null; then
  echo "ERROR: osv-scanner is not installed. Install with: brew install osv-scanner" >&2
  exit 1
fi

osv-scanner scan source --recursive .
