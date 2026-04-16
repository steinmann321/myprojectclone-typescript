#!/usr/bin/env bash
set -euo pipefail
# Complexity enforcement is now handled by Biome via noExcessiveCognitiveComplexity
# Delegate to the linting hook
"$(dirname "$0")/eslint_all.sh"
