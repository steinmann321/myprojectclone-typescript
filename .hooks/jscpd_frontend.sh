#!/usr/bin/env bash
set -euo pipefail

bunx jscpd frontend/app frontend/components frontend/lib --min-lines 5 --min-tokens 50 --threshold 0
