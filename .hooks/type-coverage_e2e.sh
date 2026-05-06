#!/bin/bash
# Hook: E2E type coverage check
set -euo pipefail

cd e2e
bunx type-coverage --at-least 100 --strict --detail
