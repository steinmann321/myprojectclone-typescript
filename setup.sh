#!/usr/bin/env bash
set -euo pipefail

OS="$(uname -s)"
case "$OS" in
  Darwin)
    exec "$(dirname "$0")/mac_setup.sh" "$@"
    ;;
  *)
    echo "Error: This template only supports macOS at this time." >&2
    echo "       Detected OS: $OS" >&2
    exit 1
    ;;
esac
