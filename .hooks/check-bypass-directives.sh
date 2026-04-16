#!/usr/bin/env bash
set -euo pipefail

# Bypass directive enforcement: Block blanket, allow specific
# Designed for LLM-managed codebase - TypeScript/JavaScript version

BACKEND_DIR="backend/src"
FRONTEND_DIR="frontend/src"
E2E_DIR="e2e"
EXIT_CODE=0

echo "Checking for blanket bypass directives..."

# ============================================================================
# BLOCKED: Blanket bypasses (no error code specified)
# ============================================================================

check_directory() {
  local dir=$1
  local dir_name=$2

  # Pattern 1: eslint-disable (without rule name)
  if grep -rn -E '//\s*eslint-disable\s*($|[^-]|//)' "$dir" \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
    --include="*.ts" --include="*.tsx" --include="*.js" 2>/dev/null | head -1 > /dev/null; then

    echo "ERROR: Blanket '// eslint-disable' found in $dir_name (must specify rule name):"
    grep -rn -E '//\s*eslint-disable\s*($|[^-]|//)' "$dir" \
      --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
      --include="*.ts" --include="*.tsx" --include="*.js" 2>/dev/null
    echo "Fix: // eslint-disable → // eslint-disable-next-line @typescript-eslint/no-explicit-any"
    EXIT_CODE=1
  fi

  # Pattern 2: @ts-ignore (should use @ts-expect-error with comment)
  if grep -rn -E '//\s*@ts-ignore\s*$' "$dir" \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
    --include="*.ts" --include="*.tsx" 2>/dev/null | head -1 > /dev/null; then

    echo "ERROR: Blanket '// @ts-ignore' found in $dir_name (use @ts-expect-error with explanation):"
    grep -rn -E '//\s*@ts-ignore\s*$' "$dir" \
      --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
      --include="*.ts" --include="*.tsx" 2>/dev/null
    echo "Fix: // @ts-ignore → // @ts-expect-error: Reason for suppression"
    EXIT_CODE=1
  fi
}

# Check all directories
if [ -d "$BACKEND_DIR" ]; then
  check_directory "$BACKEND_DIR" "backend"
fi

if [ -d "$FRONTEND_DIR" ]; then
  check_directory "$FRONTEND_DIR" "frontend"
fi

if [ -d "$E2E_DIR" ]; then
  check_directory "$E2E_DIR" "e2e"
fi

# ============================================================================
# Results
# ============================================================================

if [ $EXIT_CODE -eq 0 ]; then
  echo "No blanket bypasses found"
fi

exit $EXIT_CODE
