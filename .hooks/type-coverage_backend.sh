#!/bin/bash
# Hook: Backend type coverage check
set -euo pipefail

cd backend
bunx type-coverage --strict --detail --ignore-unread --ignore-nested --at-least 100
