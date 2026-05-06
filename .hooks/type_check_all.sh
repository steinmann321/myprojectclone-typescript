#!/usr/bin/env bash
# Hook: All TypeScript — type checking
# Note: Each component has its own tsconfig.json for framework-specific settings
set -euo pipefail

echo "Running TypeScript type check on all components..."

# Backend
cd backend
bunx tsc --noEmit || {
  echo "Backend type check failed"
  exit 1
}
cd ..

# Frontend
cd frontend
bunx tsc --noEmit || {
  echo "Frontend type check failed"
  exit 1
}
cd ..

# E2E
cd e2e
bunx tsc --noEmit || {
  echo "E2E type check failed"
  exit 1
}
cd ..

# Shared
cd shared
bunx tsc --noEmit || {
  echo "Shared package type check failed"
  exit 1
}
cd ..

echo "All TypeScript code passes type checking"
