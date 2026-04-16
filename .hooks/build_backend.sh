#!/usr/bin/env bash
set -euo pipefail

cd backend
bunx prisma generate
bun build ./src/index.ts --target bun --outdir .dist-check
rm -rf .dist-check
