#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PYTHON="$REPO_ROOT/.venv-precommit/bin/python"
if [[ ! -x "$PYTHON" ]]; then
  echo "ERROR: Python venv not found. Run bash install.sh <name> to set up." >&2
  exit 1
fi

"$PYTHON" - << 'EOF'
import subprocess, sys

tracked = subprocess.check_output(['git', 'ls-files']).decode().splitlines()
staged  = subprocess.check_output(['git', 'diff', '--cached', '--name-only', '--diff-filter=A']).decode().splitlines()
all_files = list(set(tracked + staged))

seen = {}
conflicts = set()
for f in all_files:
    lower = f.lower()
    if lower in seen and seen[lower] != f:
        conflicts.add(f)
        conflicts.add(seen[lower])
    else:
        seen[lower] = f

if conflicts:
    for f in sorted(conflicts):
        print(f"  {f}", file=sys.stderr)
    print("ERROR: Filename case conflict detected.", file=sys.stderr)
    print("Rename to a name that is unique regardless of casing and update all imports.", file=sys.stderr)
    sys.exit(1)
EOF
