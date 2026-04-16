#!/usr/bin/env bash
set -euo pipefail

cd backend
# ESLint complexity check (max 10 per function)
bunx eslint "src/**/*.ts" --rule 'complexity: ["error", 10]'
