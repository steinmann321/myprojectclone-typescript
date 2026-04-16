#!/usr/bin/env bash
set -euo pipefail

cd backend
bunx prisma format --check
