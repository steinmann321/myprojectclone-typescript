#!/usr/bin/env bash
set -euo pipefail

bunx jscpd backend/src --min-lines 5 --min-tokens 50 --threshold 0
