#!/usr/bin/env bash
set -euo pipefail

cd e2e
bunx eslint "**/*.ts" --fix
