#!/bin/bash
# Hook: Security rules — all modules (backend + frontend + e2e + shared)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SEMGREP="$REPO_ROOT/.venv-precommit/bin/semgrep"
if [[ ! -x "$SEMGREP" ]]; then
  echo "ERROR: semgrep not found in .venv-precommit. Run bash install.sh <name> to set up." >&2
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/security.yml \
  backend/src \
  frontend/app frontend/components frontend/lib \
  e2e \
  shared/src \
  --error; then
  echo ""
  echo "[semgrep_security] FAILED: security rule violation"
  echo "SECURITY: these rules are non-negotiable and cannot be suppressed or bypassed."
  echo "The rule message above states the exact fix. Rules enforced:"
  echo "  - eval(), new Function(): execute arbitrary strings — remove and use a safe alternative"
  echo "  - child_process: process spawning is not allowed in application code"
  echo "  - dangerouslySetInnerHTML: bypasses React XSS protection — never use it"
  echo "  - Hardcoded localhost URLs: use environment variables (e.g. env.NEXT_PUBLIC_API_URL)"
  echo "  - HTTP (not HTTPS) URLs: all external connections must use HTTPS"
  echo "  - node:net, node:os, node:dgram, node:worker_threads: banned in frontend code"
  echo "Forbidden: # nosemgrep suppression. There is no acceptable use of these patterns in application code."
  echo "Reproduce: semgrep scan --config .semgrep/security.yml backend/src frontend/app frontend/components frontend/lib e2e shared/src --error"
  exit 1
fi
