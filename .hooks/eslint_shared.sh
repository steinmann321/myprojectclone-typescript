#!/usr/bin/env bash
# Hook: Shared package — eslint check
set -euo pipefail

cd shared
bunx eslint "src/**/*.ts"
