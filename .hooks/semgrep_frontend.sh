#!/bin/bash
# Hook: Frontend constants enforcement with semgrep
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SEMGREP="$REPO_ROOT/.venv-precommit/bin/semgrep"
if [[ ! -x "$SEMGREP" ]]; then
  echo "ERROR: semgrep not found in .venv-precommit. Run bash install.sh <name> to set up." >&2
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/frontend-testid.yml frontend/app frontend/components frontend/lib --error; then
  echo ""
  echo "[semgrep_frontend] FAILED: frontend-testid.yml (test ID constants)"
  echo "The rule message above states the exact fix."
  echo "data-testid must never use a string literal. Define the ID in a constants file"
  echo "and reference it as an expression: data-testid={TEST_IDS.YOUR_KEY}"
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/frontend-testid.yml frontend/app frontend/components frontend/lib --error"
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/frontend.yml frontend/app frontend/components frontend/lib --error; then
  echo ""
  echo "[semgrep_frontend] FAILED: frontend.yml (constants)"
  echo "The rule message above states the exact fix."
  echo "Numbers (except 0/-1) and strings (4+ chars) → frontend/**/constants/ or shared/src/constants/"
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/frontend.yml frontend/app frontend/components frontend/lib --error"
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/ts-rest.yml frontend/app frontend/components frontend/lib --error; then
  echo ""
  echo "[semgrep_frontend] FAILED: ts-rest.yml (API client conventions)"
  echo "The rule message above states the exact fix. Rules enforced:"
  echo "  - Raw fetch() is forbidden in frontend/lib/api.ts — use apiClient.* from lib/api-client.ts"
  echo "  - initClient() must only be called in frontend/lib/api-client.ts"
  echo "  - initClient() must include validateResponse: true"
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/ts-rest.yml frontend/app frontend/components frontend/lib --error"
  exit 1
fi
