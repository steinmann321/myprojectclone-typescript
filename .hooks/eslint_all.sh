#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bunx biome lint --error-on-warnings src
