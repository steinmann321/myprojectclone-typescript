#!/bin/bash
# Hook: Shared architecture enforcement
# 1. Internal layer structure + naming conventions (shared/src/)
# 2. Consumer redefinition blocking (backend/ + frontend/)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SEMGREP="$REPO_ROOT/.venv-precommit/bin/semgrep"
if [[ ! -x "$SEMGREP" ]]; then
  echo "ERROR: semgrep not found in .venv-precommit. Run bash install.sh <name> to set up." >&2
  exit 1
fi

echo "Checking shared layer structure and naming conventions..."
if ! "$SEMGREP" scan --config .semgrep/shared-structure.yml shared/src --error; then
  echo ""
  echo "[semgrep_shared-arch] FAILED: shared-structure.yml (naming, layer placement, or construct)"
  echo "The rule message above states the exact fix. Rules enforced:"
  echo "  - Zod schemas in shared/ must have a 'Schema' suffix"
  echo "  - Types in shared/dtos/ must end in Dto, Request, Response, Input, or Payload"
  echo "  - Types in shared/events/ must end in Event or Message"
  echo "  - CRUD schemas (Create/Update/Delete/Patch/Upsert prefix) belong in dtos/, not models/"
  echo "  - No classes or TypeScript enums — use Zod schemas and z.infer<> types"
  echo "  - Function exports belong in shared/utils/ only"
  echo "  - index.ts files must only re-export, never declare"
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/shared-structure.yml shared/src --error"
  exit 1
fi

echo "Checking for shared pattern redefinitions in consumers..."
if ! "$SEMGREP" scan --config .semgrep/shared-consumers.yml backend/src frontend/app frontend/components frontend/lib --error; then
  echo ""
  echo "[semgrep_shared-arch] FAILED: shared-consumers.yml (type redefined outside shared/)"
  echo "The rule message above states the exact fix."
  echo "Types and schemas ending in Dto, Schema, Response, Event, or Message must be defined"
  echo "in shared/src/ and imported from '@myprojectclone-typescript/shared'. Do not redefine them in backend or frontend."
  echo "Forbidden: # nosemgrep suppression. Fix the code, not the rule."
  echo "Reproduce: semgrep scan --config .semgrep/shared-consumers.yml backend/src frontend/app frontend/components frontend/lib --error"
  exit 1
fi

echo "Shared architecture enforcement passed."
