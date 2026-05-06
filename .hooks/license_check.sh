#!/usr/bin/env bash
set -euo pipefail

# Scan all production dependencies for license compliance.
#
# Approved licenses cover permissive open-source licenses compatible with
# closed-source commercial use. Copyleft licenses (GPL, AGPL, LGPL, MPL,
# EUPL, CDDL, etc.) require source disclosure and are not approved.
#
# To approve a new license: update ALLOWED below and document the rationale.
# To allowlist a specific package exception: add it to --excludePackages.

ALLOWED="MIT;ISC;Apache-2.0;BSD-2-Clause;BSD-3-Clause;0BSD;Unlicense;CC0-1.0;BlueOak-1.0.0;Python-2.0;CC-BY-3.0;CC-BY-4.0"

if ! bunx --yes license-checker-rseidelsohn \
  --production \
  --onlyAllow "$ALLOWED" \
  --excludePrivatePackages \
  2>&1; then
  echo "" >&2
  echo "ERROR: One or more dependencies use a license not in the approved list." >&2
  echo "  Approved: $ALLOWED" >&2
  echo "" >&2
  echo "  Options:" >&2
  echo "    1. Replace the dependency with a permissively licensed alternative." >&2
  echo "    2. If the license is acceptable, add it to ALLOWED in .hooks/license_check.sh" >&2
  echo "       with a comment documenting why it is approved." >&2
  echo "    3. For a single known-safe package, add it to --excludePackages in this script." >&2
  exit 1
fi
