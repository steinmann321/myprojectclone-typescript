#!/usr/bin/env bash
# Hook: Frontend type coverage check
set -euo pipefail

cd frontend

if ! bunx type-coverage --strict --detail --at-least 100 --ignore-files ".next/**" \
  2>&1; then
  echo ""
  echo "✗ Type coverage is below 100%."
  echo ""
  echo "  THE ONLY CORRECT FIX IS TO PROPERLY TYPE THE REPORTED EXPRESSION."
  echo ""
  echo "  This means: define an interface or type for the data, annotate the"
  echo "  variable, narrow with a type guard — whatever it takes. Even if it"
  echo "  is a lot of work, that work is always the right answer."
  echo ""
  echo "  Suppression (type-coverage:ignore-next-line / ignore-file) and blind"
  echo "  casts (as SomeType) are introducing technical debt and are only"
  echo "  permitted when it is 100% certain that no proper typing is possible"
  echo "  (e.g. a 3rd-party API with no published schema and no way to infer"
  echo "  one from the code). If you reach for suppression before exhausting"
  echo "  proper typing options, you are doing it wrong."
  echo ""
  echo "  When suppression truly cannot be avoided, add a BYPASS-JUSTIFICATION"
  echo "  comment on the line above explaining exactly why proper typing is"
  echo "  impossible — not just inconvenient."
  exit 1
fi
