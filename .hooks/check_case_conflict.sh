#!/usr/bin/env bash
set -euo pipefail

python3 - << 'EOF'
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
