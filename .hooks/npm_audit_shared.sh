#!/usr/bin/env bash
set -euo pipefail

cd shared
bun audit --audit-level=moderate
