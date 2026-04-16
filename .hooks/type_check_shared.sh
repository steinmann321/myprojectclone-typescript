#!/usr/bin/env bash
# Hook: Shared package — typescript type check
set -euo pipefail

cd shared
bunx tsc --noEmit
