#!/bin/bash
# Hook: E2E constants enforcement with semgrep
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v semgrep &> /dev/null; then
    echo "Error: semgrep not found. Install dependencies: pip install semgrep" >&2
    exit 1
fi

semgrep scan --config .semgrep/e2e.yml e2e --error
