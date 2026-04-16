#!/usr/bin/env bash
# Hook: Shared package — prettier format check
set -euo pipefail

cd shared
bunx prettier --check "src/**/*.ts"
