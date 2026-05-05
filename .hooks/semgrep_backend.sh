#!/bin/bash
# Hook: Backend constants enforcement with semgrep
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SEMGREP="$REPO_ROOT/.venv-precommit/bin/semgrep"
if [[ ! -x "$SEMGREP" ]]; then
  echo "ERROR: semgrep not found in .venv-precommit. Run bash install.sh <name> to set up." >&2
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/backend.yml backend/src --error; then
  echo ""
  echo "[semgrep_backend] FAILED: backend.yml (constants, controller conventions, or SQL safety)"
  echo "The rule message above states the exact fix. Rules enforced:"
  echo "  - Numbers (except 0/-1) and strings (4+ chars) → backend/src/constants/ or shared/src/constants/"
  echo "  - @Controller() must have no path prefix — put the version in the contract path (e.g. /v1/resource)"
  echo "  - Never use \$queryRawUnsafe/\$executeRawUnsafe — use Prisma.sql tagged templates"
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/backend.yml backend/src --error"
  exit 1
fi

if ! "$SEMGREP" scan --config .semgrep/ts-rest.yml backend/src --error; then
  echo ""
  echo "[semgrep_backend] FAILED: ts-rest.yml (contract and routing conventions)"
  echo "The rule message above states the exact fix. Rules enforced:"
  echo "  - @Get/@Post/@Put/@Patch/@Delete are forbidden in controllers — use @TsRestHandler(contract.<router>.<route>)"
  echo "  - initContract() must only be called inside shared/src/contracts/"
  echo "  - TsRestModule.register() must explicitly set validateRequestBody, validateRequestQuery, and validateResponses to true"
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/ts-rest.yml backend/src --error"
  exit 1
fi
