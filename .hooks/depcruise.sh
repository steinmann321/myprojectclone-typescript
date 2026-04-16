#!/bin/bash
# Hook: Frontend architecture validation with dependency-cruiser
set -euo pipefail

cd frontend
bunx depcruise --config ./.dependency-cruiser.cjs app components lib
