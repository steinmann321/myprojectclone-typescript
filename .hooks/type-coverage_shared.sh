#!/bin/bash
# Hook: Shared package type coverage check
set -euo pipefail

cd shared
bunx type-coverage --strict --detail --ignore-unread --ignore-nested --at-least 100
