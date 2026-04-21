#!/usr/bin/env bash
# Hook: Backend tests must pass + every non-excluded source file must appear in LCOV.
# vitest.config.ts sets coverage.include, so Istanbul instruments every source file and
# reports it at 0% even when it is never imported — the 90% threshold would catch it.
# The presence check below adds a second layer: it names the exact file missing from
# coverage and tells the developer what to do, rather than emitting a generic threshold failure.
set -euo pipefail

cd backend

# prisma generate already ran in Phase 8 (build_backend.sh).
# With fail_fast:true, Phase 9 only runs if Phase 8 succeeded,
# so the generated client is already on disk — no need to regenerate.
DATABASE_URL="file:./data/test.db" bunx vitest run --coverage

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
# pure constants (no functions/branches), or server entry points that start
# live processes when imported (covered by e2e instead).
# "I haven't written the test yet" is never a valid justification.
#
# Note: files inside any constants/ directory are excluded from the scan below
# via -not -path '*/constants/*' — consistent with the semgrep constants rules.
EXCLUDED_SRCS=(
  "src/main.ts"   # server entry — starts NestJS app when imported; covered by e2e
  "src/env.ts"    # constants object — no functions, no branches; nothing to unit-test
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
done < <(find src -type f -name '*.ts' \
  -not -name '*.test.ts' \
  -not -name '*.spec.ts' \
  -not -path '*/constants/*' | sort)

[ "$presence_failed" -eq 0 ] || exit 1
