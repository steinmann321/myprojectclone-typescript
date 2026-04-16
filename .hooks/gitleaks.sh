#!/usr/bin/env bash
set -euo pipefail

if ! command -v gitleaks &> /dev/null; then
    echo "ERROR: gitleaks is not installed. Install with: brew install gitleaks"
    exit 1
fi

gitleaks detect --source . --no-git --exit-code 1
