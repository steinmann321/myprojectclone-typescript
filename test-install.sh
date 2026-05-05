#!/usr/bin/env bash
# test-install.sh — verify install.sh bootstrap in a clean Docker (Colima) container
#
# Usage: bash test-install.sh
#
# Runs as two phases in the same file:
#   Outer (host): builds a repo archive, spins up ubuntu:24.04, mounts this script
#   Inner (container): exercises error paths, runs install.sh, verifies results

set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# INNER — runs inside the container (_INNER_TEST=1)
# ─────────────────────────────────────────────────────────────────────────────
if [[ "${_INNER_TEST:-}" == "1" ]]; then
  PASS=0
  FAIL=0
  ERRORS=()

  ok()   { printf "  \033[32mPASS\033[0m %s\n" "$1"; PASS=$((PASS+1)); }
  fail() { printf "  \033[31mFAIL\033[0m %s\n" "$1"; FAIL=$((FAIL+1)); ERRORS+=("$1"); }

  check() {
    local desc="$1"; shift
    if "$@" >/dev/null 2>&1; then ok "$desc"; else fail "$desc"; fi
  }

  check_output() {
    local desc="$1" pattern="$2"; shift 2
    local out
    out=$("$@" 2>&1 || true)
    if echo "$out" | grep -qF "$pattern"; then ok "$desc"; else fail "$desc (output: $out)"; fi
  }

  check_absent() {
    local desc="$1" pattern="$2" file="$3"
    if ! grep -qF "$pattern" "$file" 2>/dev/null; then ok "$desc"; else fail "$desc"; fi
  }

  cd /repo

  # PATH used throughout; bun installs to ~/.bun/bin on Linux
  export HOME=/root
  export PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"

  # ── Phase 1: hooks emit the right error when no venv is present ──────────
  echo ""
  echo "=== Phase 1: hook error messages (no venv, no binaries) ==="

  check_output "semgrep hook → install.sh message" \
    "Run bash install.sh" bash .hooks/semgrep_backend.sh

  check_output "python hook → install.sh message" \
    "Run bash install.sh" bash .hooks/check_yaml.sh

  check_output "gitleaks hook → install.sh message" \
    "Run bash install.sh" bash .hooks/gitleaks.sh

  check_output "osv-scanner hook → install.sh message" \
    "Run bash install.sh" bash .hooks/osv_scan.sh

  check_output "trivy hook → install.sh message" \
    "Run bash install.sh" bash .hooks/trivy_audit_backend.sh

  # ── Phase 2: install.sh runs end-to-end ──────────────────────────────────
  echo ""
  echo "=== Phase 2: running install.sh 'Test Project' ==="
  bash install.sh "Test Project"

  # Refresh PATH after bun/local installs
  export PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"

  # ── Phase 3: all tools present ────────────────────────────────────────────
  echo ""
  echo "=== Phase 3: installed tools ==="

  check "python3 installed by install.sh" command -v python3
  check "bun in PATH"                 command -v bun
  check "semgrep binary in venv"      test -x .venv-precommit/bin/semgrep
  check "semgrep --version exits 0"   .venv-precommit/bin/semgrep --version
  check "python binary in venv"       test -x .venv-precommit/bin/python
  check "python >= 3.11"              .venv-precommit/bin/python \
                                        -c "import sys; assert sys.version_info >= (3, 11)"
  check "pre-commit in venv"          .venv-precommit/bin/pre-commit --version
  check "gitleaks in PATH"            command -v gitleaks
  check "osv-scanner in PATH"         command -v osv-scanner
  check "trivy in PATH"               command -v trivy

  # ── Phase 4: git hooks wired ──────────────────────────────────────────────
  echo ""
  echo "=== Phase 4: git hooks ==="

  check "pre-commit hook file exists" test -f .git/hooks/pre-commit
  check "pre-commit hook is executable" test -x .git/hooks/pre-commit

  # ── Phase 5: rename ───────────────────────────────────────────────────────
  echo ""
  echo "=== Phase 5: project rename ==="

  check "slug 'test-project' in package.json" \
    grep -q '"test-project"' package.json
  check_absent "template name gone from package.json" \
    "myprojectclone-typescript" package.json
  check "display name in README" \
    grep -q "Test Project" README.md

  # ── Phase 6: hooks work with venv in place ────────────────────────────────
  echo ""
  echo "=== Phase 6: hook scripts resolve tools via venv ==="

  # check_yaml: no staged files → exits 0 (no violations)
  check "check_yaml.sh exits 0 with empty stage" bash .hooks/check_yaml.sh
  check "check_json.sh exits 0 with empty stage" bash .hooks/check_json.sh
  check "check_toml.sh exits 0 with empty stage" bash .hooks/check_toml.sh

  # ── Phase 7: database + Playwright ────────────────────────────────────────
  echo ""
  echo "=== Phase 7: database + Playwright ==="

  check "backend/.env created"              test -f backend/.env
  check "DATABASE_URL in backend/.env"      grep -q "DATABASE_URL" backend/.env
  check "Prisma DB file exists"             test -f backend/prisma/data/dev.db
  check "Playwright browser cache present"  test -d "$HOME/.cache/ms-playwright"

  # ── Phase 8: unit tests ───────────────────────────────────────────────────
  echo ""
  echo "=== Phase 8: unit tests (bun run test) ==="

  check "bun run test passes" bun run test

  # ── Phase 9: backend server smoke test ────────────────────────────────────
  echo ""
  echo "=== Phase 9: backend smoke test ==="

  bun run --cwd backend start &
  BACKEND_PID=$!
  backend_ok=false
  for i in $(seq 1 20); do
    if curl -sf http://localhost:3501/api/v1/health >/dev/null 2>&1; then
      backend_ok=true
      break
    fi
    sleep 2
  done
  kill "$BACKEND_PID" 2>/dev/null || true
  wait "$BACKEND_PID" 2>/dev/null || true

  check "backend starts and /v1/health responds" test "$backend_ok" = "true"

  # ── Summary ───────────────────────────────────────────────────────────────
  echo ""
  if [[ $FAIL -eq 0 ]]; then
    printf "\033[32mALL %d CHECKS PASSED\033[0m\n" "$PASS"
    exit 0
  else
    printf "\033[31m%d FAILED / %d PASSED\033[0m\n" "$FAIL" "$PASS"
    for e in "${ERRORS[@]}"; do printf "  - %s\n" "$e"; done
    exit 1
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# OUTER — runs on the host
# ─────────────────────────────────────────────────────────────────────────────
REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
IMAGE="ubuntu:24.04"

echo "==> Archiving working tree (excluding .git, node_modules, .venv-precommit) ..."
# Use repo root so the path is within the directory Colima already shares
TMPTAR="$REPO_ROOT/.test-install.tar.gz"
trap 'rm -f "$TMPTAR"' EXIT

# COPYFILE_DISABLE suppresses macOS ._<file> metadata files in the archive
COPYFILE_DISABLE=1 tar -czf "$TMPTAR" \
  --exclude='./.git' \
  --exclude='./node_modules' \
  --exclude='./.venv-precommit' \
  --exclude='./test-install.sh' \
  --exclude='./.test-install.tar.gz' \
  -C "$REPO_ROOT" .

echo "==> Running in $IMAGE ($(docker run --rm "$IMAGE" uname -m)) ..."
docker run --rm \
  -v "$TMPTAR:/tmp/repo.tar.gz:ro" \
  -v "$REPO_ROOT/test-install.sh:/tmp/test-install.sh:ro" \
  -e _INNER_TEST=1 \
  "$IMAGE" \
  bash -euo pipefail -c '
    export DEBIAN_FRONTEND=noninteractive
    echo "--- installing base packages ---"
    apt-get update -qq
    # Intentionally omit python3/python3-venv — install.sh must install them
    apt-get install -y --no-install-recommends \
      curl git unzip ca-certificates >/dev/null 2>&1

    git config --global user.email "ci@test.local"
    git config --global user.name "CI"
    git config --global init.defaultBranch main
    git config --global --add safe.directory /repo

    mkdir /repo && cd /repo
    tar -xzf /tmp/repo.tar.gz
    git init -q && git add -A && git commit -m "initial" -q

    echo "--- repo ready, running tests ---"
    bash /tmp/test-install.sh
  '
