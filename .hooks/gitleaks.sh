#!/usr/bin/env bash
set -euo pipefail

# Resolve gitleaks from PATH or the default install location
GITLEAKS_BIN="${GITLEAKS_BIN:-}"

if [[ -z "$GITLEAKS_BIN" ]]; then
  if command -v gitleaks &>/dev/null; then
    GITLEAKS_BIN="$(command -v gitleaks)"
  elif [[ -x "$HOME/.local/bin/gitleaks" ]]; then
    GITLEAKS_BIN="$HOME/.local/bin/gitleaks"
  else
    echo "ERROR: gitleaks is not installed or not found in PATH or \$HOME/.local/bin." >&2
    exit 1
  fi
fi

if ! "$GITLEAKS_BIN" protect --staged --exit-code 1; then
  echo "" >&2
  echo "ERROR: Secret or credential detected in the finding(s) above." >&2
  echo "  1. Remove the secret from the file." >&2
  echo "  2. If this is a false positive, add a scoped rule to .gitleaks.toml [allowlist]." >&2
  exit 1
fi
