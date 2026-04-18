#!/usr/bin/env bash
set -euo pipefail

cd backend
bunx prisma generate
bunx tsc --outDir .dist-check
rm -rf .dist-check
