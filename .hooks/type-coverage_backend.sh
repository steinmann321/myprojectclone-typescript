#!/bin/bash
# Hook: Backend type coverage check
set -euo pipefail

cd backend
bunx type-coverage --strict --detail --at-least 100
