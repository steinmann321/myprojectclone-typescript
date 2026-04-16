#!/bin/bash
# Hook: E2E credentials verification
set -euo pipefail

cd e2e
if [ ! -f verify-credentials.cjs ]; then
  echo "No verify-credentials.cjs found — skipping credentials check"
  exit 0
fi
node verify-credentials.cjs
