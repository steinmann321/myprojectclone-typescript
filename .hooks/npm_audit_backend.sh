#!/usr/bin/env bash
set -euo pipefail

cd backend
bun audit --audit-level=moderate
