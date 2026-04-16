#!/usr/bin/env bash
set -euo pipefail

cd frontend
bunx prettier --write "src/**/*.{ts,tsx,css,json}"
