#!/bin/bash
# Hook: Shared package type coverage check
set -euo pipefail

cd shared
bunx type-coverage --strict --detail --at-least 100
