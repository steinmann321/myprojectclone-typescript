#!/usr/bin/env bash
# Hook: shared/utils tests with coverage enforcement via vitest + Istanbul.
# coverage.include in vitest.config.ts ensures every source file is instrumented;
# the 90% threshold catches anything untested.
set -euo pipefail

cd shared

bunx vitest run --coverage
