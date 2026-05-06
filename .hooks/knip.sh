#!/usr/bin/env bash
set -euo pipefail

if ! bunx knip; then
  echo ""
  echo "[knip] FAILED: unused files, exports, or dependencies detected"
  echo "Every item listed above is dead code or an undeclared usage. Fix by type:"
  echo "  - Unused file: delete it, or add it as an entry in knip.config.ts if it is"
  echo "    intentionally side-effectful (e.g. CLI-invoked) with a comment explaining why"
  echo "  - Unused export: remove the 'export' keyword, or delete the symbol if unreachable"
  echo "  - Unused dependency: remove it from package.json and run bun install"
  echo "Forbidden: adding to ignoreDependencies or ignore arrays in knip.config.ts without"
  echo "  a code comment proving knip cannot detect the usage (dynamic import, CLI-only, etc.)"
  echo "Reproduce: bunx knip"
  exit 1
fi
