#!/usr/bin/env bash
# Hook: Frontend tests must pass + every non-excluded source file must appear in LCOV.
# vitest.config.ts sets coverage.include, so Istanbul instruments every source file and
# reports it at 0% even when it is never imported — the 90% threshold would catch it.
# The presence check below adds a second layer: it names the exact file missing from
# coverage and tells the developer what to do, rather than emitting a generic threshold failure.
set -euo pipefail

cd frontend

bunx vitest run --coverage

LCOV="coverage/lcov.info"
if [ ! -f "$LCOV" ]; then
  echo "ERROR: no lcov.info produced — no test files found?" >&2
  exit 1
fi

# ---- Parse LCOV in one pass ----
lcov_files=""
while IFS=: read -r key val; do
  case "$key" in
    SF)  lcov_files+="$val"$'\n' ;;
  esac
done < "$LCOV"

# ---- Source file presence check ----
# Every source file not listed here must be imported by at least one test.
#
# DO NOT ADD MORE EXCLUSIONS — if a file is untested, write the test.
# A file belongs here only if it is architecturally impossible to unit-test:
# pure constants (no functions/branches), framework shell files (covered by e2e),
# or UI primitives that require a React testing harness not present in this project.
# "I haven't written the test yet" is never a valid justification.
#
# Note: files inside any constants/ directory are excluded from the scan below
# via -not -path '*/constants/*' — consistent with the semgrep constants rules.
EXCLUDED_SRCS=(
  "lib/env.ts"               # constants object — no functions, no branches; nothing to unit-test
  "app/layout.tsx"           # RSC shell — metadata + nav markup only; covered by e2e
  "app/page.tsx"             # RSC shell — JSX render only; all fetch logic extracted to lib/api.ts; covered by e2e
  "app/health/page.tsx"      # RSC shell — JSX render only; all fetch logic extracted to lib/api.ts; covered by e2e
  "components/ui/button.tsx" # pure UI primitive — no business logic; @testing-library/react not installed; covered by e2e
)

presence_failed=0
while IFS= read -r f; do
  excluded=false
  for ex in "${EXCLUDED_SRCS[@]}"; do
    [[ "$f" == "$ex" ]] && excluded=true && break
  done
  [[ "$excluded" == true ]] && continue

  if ! printf '%s\n' "$lcov_files" | grep -qxF "$f"; then
    echo "ERROR: $f is not imported by any test — add a test that imports it" >&2
    presence_failed=1
  fi
done < <(find lib app components -type f \( -name '*.ts' -o -name '*.tsx' \) -not -name '*.test.ts' -not -name '*.test.tsx' -not -path '*/constants/*' | sort)

[ "$presence_failed" -eq 0 ] || exit 1
