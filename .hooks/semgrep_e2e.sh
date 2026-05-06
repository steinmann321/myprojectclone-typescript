#!/bin/bash
# Hook: E2E constants enforcement with semgrep
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SEMGREP="$REPO_ROOT/.venv-precommit/bin/semgrep"
if [[ ! -x "$SEMGREP" ]]; then
  echo "ERROR: semgrep not found in .venv-precommit. Run bash install.sh <name> to set up." >&2
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/e2e.yml e2e --error; then
  echo ""
  echo "[semgrep_e2e] FAILED: e2e.yml (constants or black-box discipline)"
  echo "The rule message above states the exact fix. Rules enforced:"
  echo "  - Numbers (except 0/-1) and strings → e2e/constants/ only"
  echo "  - No direct HTTP: fetch, axios, page.request.* are banned — drive the app through the UI only"
  echo "  - No programmatic navigation: page.goto is banned — navigate via UI interactions"
  echo "  - No network stubbing: page.route/context.route are banned — test against the real stack"
  echo "  - No waitForTimeout, no page.pause, no raw page.screenshot (use captureScreen() helper)"
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/e2e.yml e2e --error"
  exit 1
fi
