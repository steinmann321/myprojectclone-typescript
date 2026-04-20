#!/usr/bin/env bash
set -euo pipefail

# Bypass directive enforcement: Block blanket, allow specific
# Linter: Biome (ESLint is not used in this project)
# TypeScript compiler directives (@ts-ignore, @ts-nocheck, @ts-expect-error) are all banned.

BACKEND_DIR="backend/src"
FRONTEND_DIR="frontend"
E2E_DIR="e2e"
SHARED_DIR="shared/src"
EXIT_CODE=0

echo "Checking for blanket bypass directives..."

# ============================================================================
# BLOCKED: Blanket bypasses (no rule path specified)
# ============================================================================

check_directory() {
  local dir=$1
  local dir_name=$2

  # Pattern 1: biome-ignore lint without a specific rule path
  # Allowed:  // biome-ignore lint/suspicious/noExplicitAny: reason
  # Banned:   // biome-ignore lint: reason   (suppresses ALL lint rules)
  if grep -rn -E '//\s*biome-ignore lint\s*:' "$dir" \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
    --include="*.ts" --include="*.tsx" --include="*.js" 2>/dev/null | head -1 > /dev/null; then

    echo ""
    echo "ERROR: Blanket 'biome-ignore lint' found in $dir_name"
    echo ""
    grep -rn -E '//\s*biome-ignore lint\s*:' "$dir" \
      --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
      --include="*.ts" --include="*.tsx" --include="*.js" 2>/dev/null
    echo ""
    echo "  Suppressions are a last resort and a code smell — they should be"
    echo "  extremely rare. Fix the code; do not silence the rule."
    echo ""
    echo "  If you are certain no fix exists, the suppression comment itself"
    echo "  must make that case. A reviewer reading it must be able to understand"
    echo "  — without additional context — why the code cannot be changed:"
    echo ""
    echo "    // biome-ignore lint/category/ruleName: <compelling reason, not \"needed\" or \"complex\">"
    echo ""
    EXIT_CODE=1
  fi

  # Pattern 2: @ts-ignore (any form)
  # The \s*$ anchor is intentionally absent: `// @ts-ignore some reason` still
  # silences the compiler and must also be rejected.
  if grep -rn -E '//\s*@ts-ignore' "$dir" \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
    --include="*.ts" --include="*.tsx" 2>/dev/null | head -1 > /dev/null; then

    echo ""
    echo "ERROR: '@ts-ignore' found in $dir_name"
    echo ""
    grep -rn -E '//\s*@ts-ignore' "$dir" \
      --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
      --include="*.ts" --include="*.tsx" 2>/dev/null
    echo ""
    echo "  No TypeScript suppression directives are permitted. Fix the type error."
    echo ""
    EXIT_CODE=1
  fi

  # Pattern 3: @ts-nocheck (disables type checking for the ENTIRE file)
  if grep -rn -E '//\s*@ts-nocheck' "$dir" \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
    --include="*.ts" --include="*.tsx" 2>/dev/null | head -1 > /dev/null; then

    echo ""
    echo "ERROR: '@ts-nocheck' found in $dir_name"
    echo ""
    grep -rn -E '//\s*@ts-nocheck' "$dir" \
      --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
      --include="*.ts" --include="*.tsx" 2>/dev/null
    echo ""
    echo "  '@ts-nocheck' disables type checking for the entire file — this is"
    echo "  never acceptable. Fix the type errors instead."
    echo ""
    EXIT_CODE=1
  fi

  # Pattern 4: @ts-expect-error
  # Unlike @ts-ignore, @ts-expect-error is self-validating — TypeScript reports
  # an error if the suppressed error no longer occurs. However, TypeScript 5.x
  # does not enforce this at compile time in practice (TS2578 is not emitted by
  # tsc --noEmit in this toolchain), so stale directives silently mask future
  # real errors at the same line. Banning @ts-expect-error entirely closes this
  # gap: if the type error is real, fix it; if third-party types are wrong, fix
  # the types or wrap the call site with a typed helper.
  if grep -rn -E '//\s*@ts-expect-error' "$dir" \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
    --include="*.ts" --include="*.tsx" 2>/dev/null | head -1 > /dev/null; then

    echo ""
    echo "ERROR: '@ts-expect-error' found in $dir_name"
    echo ""
    grep -rn -E '//\s*@ts-expect-error' "$dir" \
      --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
      --include="*.ts" --include="*.tsx" 2>/dev/null
    echo ""
    echo "  No TypeScript suppression directives are permitted. Fix the type error."
    echo "  If a third-party type definition is wrong, patch it with a typed"
    echo "  wrapper or module augmentation rather than silencing the compiler."
    echo ""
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

if [ -d "$SHARED_DIR" ]; then
  check_directory "$SHARED_DIR" "shared"
fi

# ============================================================================
# Results
# ============================================================================

if [ $EXIT_CODE -eq 0 ]; then
  echo "No blanket bypasses found"
fi

exit $EXIT_CODE
