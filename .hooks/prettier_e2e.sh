#!/usr/bin/env bash
set -euo pipefail

cd e2e
bunx prettier --write "**/*.{ts,js}"
