#!/usr/bin/env bash
set -euo pipefail

cd frontend
bun audit --audit-level=moderate
