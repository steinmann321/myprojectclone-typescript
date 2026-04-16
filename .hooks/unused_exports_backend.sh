#!/usr/bin/env bash
set -euo pipefail

cd backend
bunx ts-unused-exports tsconfig.json
