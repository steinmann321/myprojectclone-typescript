#!/bin/bash
# Hook: Duplication check for frontend and e2e combined
set -euo pipefail

bunx jscpd --config .jscpdrc frontend/app frontend/components frontend/lib e2e/tests
