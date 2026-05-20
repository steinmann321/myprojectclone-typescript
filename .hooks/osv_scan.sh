#!/usr/bin/env bash
set -euo pipefail

# Resolve osv-scanner from PATH or the default install location
OSV_SCANNER_BIN="${OSV_SCANNER_BIN:-}"

if [[ -z "$OSV_SCANNER_BIN" ]]; then
  if command -v osv-scanner &>/dev/null; then
    OSV_SCANNER_BIN="$(command -v osv-scanner)"
  elif [[ -x "$HOME/.local/bin/osv-scanner" ]]; then
    OSV_SCANNER_BIN="$HOME/.local/bin/osv-scanner"
  else
    echo "ERROR: osv-scanner is not installed or not found in PATH or \$HOME/.local/bin." >&2
    exit 1
  fi
fi

if ! "$OSV_SCANNER_BIN" scan source --recursive .; then
  echo ""
  echo "[osv_scan] FAILED: vulnerability found (GHSA / NVD / OSS-Fuzz)"
  echo "SECURITY: vulnerabilities must be fixed. They cannot be suppressed, ignored, or bypassed."
  echo "Fix options in order of preference:"
  echo "  1. Direct dependency: bun update <package>"
  echo "  2. Transitive dependency (no direct bump available): add a root-level override"
  echo "       root package.json → \"overrides\": { \"<package>\": \"^<fixed-version>\" }"
  echo "       then run: bun install"
  echo "  3. No fix exists upstream: pin to the last known-safe version, or replace the dependency with a safe alternative."
  echo "Forbidden:"
  echo "  - Adding ignore entries to .osv-scanner.toml"
  echo "  - Excluding paths with --ignore-glob"
  echo "Reproduce: osv-scanner scan source --recursive ."
  exit 1
fi
