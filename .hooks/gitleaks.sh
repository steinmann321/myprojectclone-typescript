#!/usr/bin/env bash
set -euo pipefail

if ! command -v gitleaks &> /dev/null; then
  echo "ERROR: gitleaks is not installed. Run bash install.sh <name> to set up the environment." >&2
  exit 1
fi

if ! gitleaks protect --staged --exit-code 1; then
  echo "" >&2
  echo "ERROR: Secret or credential detected in the finding(s) above." >&2
  echo "  1. Remove the secret from the file." >&2
  echo "  2. If this is a false positive, add a scoped rule to .gitleaks.toml [allowlist]." >&2
  exit 1
fi
