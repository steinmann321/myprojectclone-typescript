#!/bin/bash
# Hook: Frontend CSS linting with stylelint
set -euo pipefail

cd frontend
bunx stylelint "app/**/*.css" "components/**/*.css" --allow-empty-input
