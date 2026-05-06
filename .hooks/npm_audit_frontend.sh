#!/usr/bin/env bash
set -euo pipefail

cd frontend

if ! bun audit --audit-level=moderate; then
  echo ""
  echo "[npm_audit_frontend] FAILED: vulnerable dependency (moderate or above)"
  echo "SECURITY: vulnerabilities must be fixed. They cannot be suppressed, ignored, or bypassed."
  echo "Fix options in order of preference:"
  echo "  1. Direct dependency: bun update <package>"
  echo "  2. Transitive dependency (no direct bump available): add a root-level override"
  echo "       root package.json → \"overrides\": { \"<package>\": \"^<fixed-version>\" }"
  echo "       then run: bun install"
  echo "  3. No fix exists upstream: pin to the last known-safe version, or replace the dependency with a safe alternative."
  echo "Forbidden:"
  echo "  - Lowering --audit-level to high or critical"
  echo "  - Adding audit ignore entries to bunfig.toml or .npmrc"
  echo "Reproduce: cd frontend && bun audit --audit-level=moderate"
  exit 1
fi
