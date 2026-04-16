#!/bin/bash
# Hook: E2E duplication check
set -euo pipefail

bunx jscpd --threshold 0 --gitignore e2e/tests
