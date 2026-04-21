#!/bin/bash
# Hook: Backend constants enforcement with semgrep
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v semgrep &> /dev/null; then
    echo "Error: semgrep not found. Install dependencies: pip install semgrep" >&2
    exit 1
fi

semgrep scan --config .semgrep/backend.yml backend/src --error
semgrep scan --config .semgrep/ts-rest.yml backend/src --error
