#!/bin/bash
# Hook: E2E TypeScript type checking
set -euo pipefail

if [ ! -f ./e2e/node_modules/.bin/tsc ]; then
    echo "Error: tsc not found. Install dependencies: cd e2e && bun install" >&2
    exit 1
fi

cd e2e
./node_modules/.bin/tsc --noEmit
