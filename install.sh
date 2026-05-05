#!/usr/bin/env bash
# install.sh — rebrand this template to your project name
#
# Local:  bash install.sh <new-name>
# Remote: curl -fsSL <url>/install.sh | bash -s -- <new-name>
#
# Accepts any project name (e.g. "MW SSA App").
# Derives a package-safe slug (e.g. mw-ssa-app) for code/config,
# and uses the original display name in headings and user-visible strings.

set -euo pipefail

TEMPLATE_NAME="myprojectclone-typescript"

NEW=${1:-}

if [[ -z "$NEW" ]]; then
  echo "Usage: bash install.sh <new-name>" >&2
  exit 1
fi

DISPLAY="$NEW"
SLUG=$(echo "$NEW" \
  | tr '[:upper:]' '[:lower:]' \
  | sed 's/[[:space:]]/-/g' \
  | tr -cd 'a-z0-9-' \
  | sed 's/--*/-/g' \
  | sed 's/^-//;s/-$//')

if [[ -z "$SLUG" ]]; then
  echo "Error: '$NEW' produces an empty package slug. Use letters, numbers, or hyphens." >&2
  exit 1
fi

if [[ "$SLUG" == "$TEMPLATE_NAME" ]]; then
  echo "New name is the same as the template name — nothing to do." >&2
  exit 0
fi

# Detect sed in-place flag (macOS vs GNU)
if sed --version &>/dev/null 2>&1; then
  SED_INPLACE=(-i)      # GNU sed
else
  SED_INPLACE=(-i '')   # BSD/macOS sed
fi

echo "Template:  $TEMPLATE_NAME"
echo "Slug:      $SLUG"
echo "Display:   $DISPLAY"
echo ""

# Find all relevant regular files (skip symlinks, node_modules, bun.lock, this script)
find_files() {
  find . -type f \
    \( -name "*.ts" -o -name "*.tsx" -o -name "*.json" \
       -o -name "*.md" -o -name "*.yml" -o -name "*.sh" \) \
    ! -path "*/node_modules/*" \
    ! -name "bun.lock" \
    ! -name "install.sh" \
    | sort
}

# Step 1: Replace template name with slug everywhere
CHANGED=0
while IFS= read -r f; do
  if grep -qF "$TEMPLATE_NAME" "$f" 2>/dev/null; then
    sed "${SED_INPLACE[@]}" "s|${TEMPLATE_NAME}|${SLUG}|g" "$f"
    echo "  updated: $f"
    (( CHANGED++ )) || true
  fi
done < <(find_files)

# Step 2: Apply display name in user-visible places (only when it differs from slug)
if [[ "$DISPLAY" != "$SLUG" ]]; then
  echo ""
  echo "Applying display name in headings and messages ..."

  # Markdown H1 headings
  while IFS= read -r f; do
    [[ "$f" == *.md ]] || continue
    sed "${SED_INPLACE[@]}" "s|^# ${SLUG}$|# ${DISPLAY}|g" "$f"
  done < <(find_files)

  # Frontend page title and description (layout.tsx)
  if [[ -f frontend/app/layout.tsx ]]; then
    sed "${SED_INPLACE[@]}" \
      "s|title: \"${SLUG}\"|title: \"${DISPLAY}\"|g" \
      frontend/app/layout.tsx
    sed "${SED_INPLACE[@]}" \
      "s|description: \"${SLUG} monorepo template\"|description: \"${DISPLAY} monorepo template\"|g" \
      frontend/app/layout.tsx
  fi

  # Seed and fixture messages
  for f in \
    backend/src/seed/seed.service.ts \
    backend/src/health/health.controller.spec.ts
  do
    [[ -f "$f" ]] || continue
    sed "${SED_INPLACE[@]}" "s|${SLUG} is running|${DISPLAY} is running|g" "$f"
  done
fi

echo ""
echo "$CHANGED file(s) updated."
echo ""
echo "Regenerating bun.lock ..."
bun install
echo "Done."
