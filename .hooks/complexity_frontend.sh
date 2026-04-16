#!/usr/bin/env bash
set -euo pipefail

cd frontend
# ESLint complexity check (max 10 per function)
bunx eslint "src/**/*.{ts,tsx}" --rule 'complexity: ["error", 10]'
