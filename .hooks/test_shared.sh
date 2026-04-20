#!/usr/bin/env bash
# Hook: shared/utils tests must pass + every non-excluded utils source file must appear in LCOV.
# Vitest only measures files actually imported during tests — files absent from LCOV have
# zero coverage and the percentage threshold cannot catch them. The presence check below
# closes that gap: it is the equivalent of Jest's collectCoverageFrom for bun.
set -euo pipefail

cd shared

bun run test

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
# Every utils source file must be imported by at least one test.
#
# DO NOT ADD MORE EXCLUSIONS — if a file is untested, write the test.
# A file belongs here only if it is architecturally impossible to unit-test:
# pure barrel re-exports (no functions, no branches).
# "I haven't written the test yet" is never a valid justification.
EXCLUDED_SRCS=(
  "src/utils/index.ts"   # barrel re-export — no functions, no branches; nothing to unit-test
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
done < <(find src/utils -type f -name '*.ts' \
  -not -name '*.test.ts' \
  -not -name '*.spec.ts' | sort)

[ "$presence_failed" -eq 0 ] || exit 1
