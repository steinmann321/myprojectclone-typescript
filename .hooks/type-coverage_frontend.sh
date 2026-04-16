#!/bin/bash
# Hook: Frontend type coverage check
set -euo pipefail

cd frontend
bunx type-coverage --strict --detail --at-least 100 --ignore-files ".next/**"
