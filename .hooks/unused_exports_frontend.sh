#!/usr/bin/env bash
set -euo pipefail

cd frontend
bunx ts-unused-exports tsconfig.json --excludePathsFromReport="app;components/ui;lib;next.config.ts;tailwind.config.ts;vitest.config.ts;vitest.setup.ts;.next"
