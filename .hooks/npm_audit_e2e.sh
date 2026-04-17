#!/usr/bin/env bash
set -euo pipefail

cd e2e
bun audit --audit-level=moderate
