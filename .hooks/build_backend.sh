#!/usr/bin/env bash
set -euo pipefail

cd backend
trap 'rm -rf .dist-check' EXIT
bunx prisma generate
bunx tsc --outDir .dist-check
