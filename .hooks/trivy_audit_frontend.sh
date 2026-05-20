#!/usr/bin/env bash
set -euo pipefail

cd frontend

# Resolve trivy from PATH or the default install location
TRIVY_BIN="${TRIVY_BIN:-}"

if [[ -z "$TRIVY_BIN" ]]; then
  if command -v trivy &>/dev/null; then
    TRIVY_BIN="$(command -v trivy)"
  elif [[ -x "$HOME/.local/bin/trivy" ]]; then
    TRIVY_BIN="$HOME/.local/bin/trivy"
  else
    echo "ERROR: trivy is not installed or not found in PATH or \$HOME/.local/bin." >&2
    exit 1
  fi
fi

if ! "$TRIVY_BIN" fs --severity MEDIUM,HIGH,CRITICAL --scanners vuln --exit-code 1 ./; then
  echo ""
  echo "[trivy_audit_frontend] FAILED: vulnerability detected (MEDIUM / HIGH / CRITICAL)"
  echo "SECURITY: vulnerabilities must be fixed. They cannot be suppressed, ignored, or bypassed."
  echo "The 'Fixed Version' column in the output above shows the target version to update to."
  echo "Fix options in order of preference:"
  echo "  1. Direct dependency: bun update <package>"
  echo "  2. Transitive dependency (no direct bump available): add a root-level override"
  echo "       root package.json → \"overrides\": { \"<package>\": \"^<fixed-version>\" }"
  echo "       then run: bun install"
  echo "  3. No fix exists upstream: pin to the last known-safe version, or replace the dependency with a safe alternative."
  echo "Forbidden:"
  echo "  - --ignore-unfixed, --ignorefile, or --skip-dirs flags"
  echo "  - Adding entries to .trivyignore"
  echo "  - Lowering --severity to exclude MEDIUM or HIGH"
  echo "Reproduce: cd frontend && trivy fs --severity MEDIUM,HIGH,CRITICAL --scanners vuln --exit-code 1 ./"
  exit 1
fi
