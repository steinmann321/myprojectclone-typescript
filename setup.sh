#!/usr/bin/env bash
set -euo pipefail

if ! command -v python3 &>/dev/null; then
  echo "Error: python3 is required. Install it via 'brew install python' or from python.org." >&2
  exit 1
fi

if [ ! -d ".venv" ]; then
  echo "Creating Python venv at .venv/ ..."
  python3 -m venv .venv
fi

echo "Installing pre-commit into .venv/ ..."
.venv/bin/pip install --quiet --upgrade pre-commit

echo "Installing pre-commit git hook ..."
.venv/bin/pre-commit install

echo ""
echo "Setup complete. pre-commit will run automatically on every git commit."
