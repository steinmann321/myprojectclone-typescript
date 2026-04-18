#!/usr/bin/env bash
set -euo pipefail

bunx jscpd --config .jscpdrc \
  backend/src \
  frontend/app \
  frontend/components \
  frontend/lib \
  e2e/tests \
  shared/src
