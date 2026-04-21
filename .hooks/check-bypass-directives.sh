#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------
# Bypass directive enforcement — every tool, every directive
#
# ALL suppression/bypass directives (Biome, TypeScript compiler, type-coverage,
# Semgrep, or any other tool) require a justification comment on the
# immediately preceding line:
#
#   // BYPASS-JUSTIFICATION: <specific, detailed reason — no vague wording>
#   // biome-ignore lint/style/useImportType: DI token
#
# Rules:
#   - The justification must be on the line directly above the directive.
#   - It must explain the exact constraint that makes a fix impossible.
#   - Vague justifications ("needed", "complex", "workaround") will be
#     rejected in code review. The justification must stand on its own.
#
# Covered tools:
#   Biome     — biome-ignore lint/<rule>, biome-ignore format
#   TypeScript — @ts-ignore, @ts-nocheck, @ts-expect-error
#   type-coverage — type-coverage:ignore-next-line, type-coverage:ignore-file
#   Semgrep   — nosemgrep
# ---------------------------------------------------------------------------

BACKEND_DIR="backend/src"
FRONTEND_DIR="frontend"
E2E_DIR="e2e"
SHARED_DIR="shared/src"
EXIT_CODE=0

# Matches any bypass/suppression directive from any supported tool.
BYPASS_PATTERN='(biome-ignore|@ts-ignore|@ts-nocheck|@ts-expect-error|type-coverage:ignore|nosemgrep)'

check_directory() {
  local dir=$1
  local dir_name=$2
  local dir_violations=0

  # Find all lines containing a bypass directive in TS/JS source files.
  local matches
  matches=$(grep -rn -E "$BYPASS_PATTERN" "$dir" \
    --include="*.ts" --include="*.tsx" --include="*.js" \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.next \
    2>/dev/null || true)

  [ -z "$matches" ] && return

  while IFS= read -r match; do
    [ -z "$match" ] && continue

    # grep output: file:lineno:content
    local file lineno
    file=$(echo "$match" | cut -d: -f1)
    lineno=$(echo "$match" | cut -d: -f2)

    [ -z "$file" ] || [ -z "$lineno" ] && continue

    # Read the immediately preceding line.
    local prevline=""
    if [ "$lineno" -gt 1 ]; then
      prevline=$(sed -n "$((lineno - 1))p" "$file" 2>/dev/null || true)
    fi

    # A justification comment must appear on the line directly above.
    if ! echo "$prevline" | grep -qE '//\s*BYPASS-JUSTIFICATION:'; then
      if [ "$dir_violations" -eq 0 ]; then
        echo ""
        echo "ERROR [$dir_name] — bypass directive without justification:"
        echo ""
      fi
      echo "  $match"
      dir_violations=$((dir_violations + 1))
      EXIT_CODE=1
    fi
  done <<< "$matches"

  if [ "$dir_violations" -gt 0 ]; then
    echo ""
    cat <<'HELP'
  Fix the underlying issue. If that is genuinely impossible, add a justification
  comment on the line directly above the directive:

    // BYPASS-JUSTIFICATION: <explain the exact constraint that makes a fix impossible>
    // biome-ignore lint/style/useImportType: DI token

  Acceptable: state the exact tool constraint, language limitation, or framework
  requirement. Example:
    "NestJS emitDecoratorMetadata requires a value import for DI token resolution;
     using `import type` causes runtime injection failures with no config-level fix."

  Not acceptable: "needed", "complex", "required", "workaround", "ignore this".

HELP
  fi
}

[ -d "$BACKEND_DIR" ] && check_directory "$BACKEND_DIR" "backend"
[ -d "$FRONTEND_DIR" ] && check_directory "$FRONTEND_DIR" "frontend"
[ -d "$E2E_DIR" ]       && check_directory "$E2E_DIR"       "e2e"
[ -d "$SHARED_DIR" ]    && check_directory "$SHARED_DIR"    "shared"

if [ $EXIT_CODE -eq 0 ]; then
  echo "All bypass directives are justified"
fi

exit $EXIT_CODE
