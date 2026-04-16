#!/usr/bin/env bash
set -euo pipefail

# Optional: Set NPM_AUDIT_FIX=true to auto-fix vulnerabilities
# WARNING: This can introduce breaking changes!

cd backend

if [ "${NPM_AUDIT_FIX:-false}" = "true" ]; then
  echo "Auto-fixing npm vulnerabilities (NPM_AUDIT_FIX=true)..."
  bun audit fix
else
  bun audit --audit-level=high
fi
