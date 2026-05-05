#!/usr/bin/env bash
# rename-project.sh — rebrand this template to your project name
# Usage: ./rename-project.sh <new-name>
#
# Replaces all occurrences of the template name in source files
# (*.ts, *.tsx, *.json, *.md, *.yml, *.sh), skips node_modules,
# bun.lock, and symlinks, then regenerates the lockfile.

set -euo pipefail

TEMPLATE_NAME="myprojectclone-typescript"

NEW=${1:-}

if [[ -z "$NEW" ]]; then
  echo "Usage: $0 <new-name>" >&2
  exit 1
fi

OLD="$TEMPLATE_NAME"

if [[ "$OLD" == "$NEW" ]]; then
  echo "New name is the same as the template name — nothing to do." >&2
  exit 0
fi

# Detect sed in-place flag (macOS vs GNU)
if sed --version &>/dev/null 2>&1; then
  SED_INPLACE=(-i)        # GNU sed
else
  SED_INPLACE=(-i '')     # BSD/macOS sed
fi

echo "Renaming '$OLD' → '$NEW' ..."

# Find all relevant regular files (skip symlinks, node_modules, bun.lock)
mapfile -t FILES < <(
  find . -type f \
    \( -name "*.ts" -o -name "*.tsx" -o -name "*.json" \
       -o -name "*.md" -o -name "*.yml" -o -name "*.sh" \) \
    ! -path "*/node_modules/*" \
    ! -name "bun.lock" \
    | sort
)

CHANGED=0
for f in "${FILES[@]}"; do
  if grep -qF "$OLD" "$f" 2>/dev/null; then
    sed "${SED_INPLACE[@]}" "s|${OLD}|${NEW}|g" "$f"
    echo "  updated: $f"
    (( CHANGED++ )) || true
  fi
done

echo ""
echo "$CHANGED file(s) updated."
echo ""
echo "Regenerating bun.lock ..."
bun install
echo "Done."
