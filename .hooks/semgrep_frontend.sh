#!/bin/bash
# Hook: Frontend constants enforcement with semgrep
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v semgrep &> /dev/null; then
    echo "Error: semgrep not found. Install dependencies: pip install semgrep" >&2
    exit 1
fi

semgrep scan --config .semgrep/frontend-testid.yml frontend/app frontend/components frontend/lib --error
semgrep scan --config .semgrep/frontend.yml frontend/app frontend/components frontend/lib --error
semgrep scan --config .semgrep/ts-rest.yml frontend/app frontend/components frontend/lib --error
