#!/usr/bin/env bash
set -euo pipefail

# Verify bun.lock is committed and consistent with all package.json manifests.
# Fails if any package.json declares a dependency not reflected in bun.lock,
# which would indicate the lockfile was not updated after editing a manifest.
#
# 'bun install --frozen-lockfile' exits non-zero when the lockfile would change.
# All packages are expected to already be in the local Bun cache on a dev
# machine, so this check is effectively instant.

if [ ! -f bun.lock ]; then
  echo "ERROR: bun.lock not found." >&2
  echo "  Run 'bun install' to generate it, then stage bun.lock and re-commit." >&2
  exit 1
fi

if ! bun install --frozen-lockfile 2>&1; then
  echo "" >&2
  echo "ERROR: bun.lock is out of sync with package.json." >&2
  echo "  Run 'bun install' to update the lockfile, stage bun.lock, and re-commit." >&2
  exit 1
fi
