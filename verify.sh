#!/usr/bin/env bash
# Re-verify the environment at any point after ./setup.sh
# Runs all checks and prints a pass/fail summary — does not exit on first failure.
set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

phase() { echo -e "\n${BOLD}${BLUE}══ $* ══${RESET}"; }
step()  { echo -e "  ${GREEN}▸${RESET} $*"; }
ok()    { echo -e "  ${GREEN}✓${RESET}  $*"; }
err()   { echo -e "  ${RED}✗${RESET}  $*" >&2; }

# ── Result tracking ───────────────────────────────────────────────────────────
LABELS=()
RESULTS=()

record_pass() { LABELS+=("$1"); RESULTS+=("pass"); }
record_fail() { LABELS+=("$1"); RESULTS+=("fail"); }

# ── Port polling helper ───────────────────────────────────────────────────────
wait_for_port() {
  local port="$1"
  local timeout=60
  local elapsed=0
  step "Waiting for port $port..."
  while ! (echo > /dev/tcp/localhost/"$port") &>/dev/null 2>&1; do
    if [ "$elapsed" -ge "$timeout" ]; then
      err "Timed out waiting for port $port after ${timeout}s"
      return 1
    fi
    sleep 2
    elapsed=$((elapsed + 2))
  done
  ok "Port $port is up"
}

# =============================================================================
# Step 1: Tool Presence
# =============================================================================
phase "Step 1: Tool Presence"

check_binary() {
  local label="$1"
  local cmd="${2:-$1}"
  if command -v "$cmd" &>/dev/null; then
    ok "$label: $(command -v "$cmd")"
    record_pass "$label"
  else
    err "$label: not found"
    record_fail "$label"
  fi
}

check_file() {
  local label="$1"
  local path="$2"
  if [ -f "$path" ]; then
    ok "$label: $path"
    record_pass "$label"
  else
    err "$label: $path not found"
    record_fail "$label"
  fi
}

check_binary "bun"
check_binary "gitleaks"
check_binary "trivy"
check_binary "osv-scanner"
check_file   ".venv/bin/pre-commit" ".venv/bin/pre-commit"
check_file   ".venv/bin/semgrep"    ".venv/bin/semgrep"

# python3 version check
if command -v python3 &>/dev/null; then
  PYTHON_VER="$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
  PYTHON_MAJOR="$(echo "$PYTHON_VER" | cut -d. -f1)"
  PYTHON_MINOR="$(echo "$PYTHON_VER" | cut -d. -f2)"
  if [ "$PYTHON_MAJOR" -ge 3 ] && [ "$PYTHON_MINOR" -ge 11 ]; then
    ok "python3 >= 3.11 ($PYTHON_VER)"
    record_pass "python3 >= 3.11"
  else
    err "python3 >= 3.11 required (found $PYTHON_VER)"
    record_fail "python3 >= 3.11"
  fi
else
  err "python3: not found"
  record_fail "python3 >= 3.11"
fi

# =============================================================================
# Step 2: Type Check
# =============================================================================
phase "Step 2: Type Check"

step "Running bun run typecheck..."
if bun run typecheck; then
  ok "typecheck passed"
  record_pass "typecheck"
else
  err "typecheck failed"
  record_fail "typecheck"
fi

# =============================================================================
# Step 3: Unit / Integration Tests
# =============================================================================
phase "Step 3: Unit / Integration Tests"

step "Running bun run test..."
if bun run test; then
  ok "tests passed"
  record_pass "tests"
else
  err "tests failed"
  record_fail "tests"
fi

# =============================================================================
# Step 4: Build + E2E Tests (servers required for both)
# =============================================================================
phase "Step 4: Build + E2E Tests"

# Next.js prerender fetches live backend data at build time; backend must be up.
step "Starting servers..."
./run.sh
wait_for_port 3501
wait_for_port 3500

step "Running bun run build..."
if bun run build; then
  ok "build passed"
  record_pass "build"
else
  err "build failed"
  record_fail "build"
fi

# =============================================================================
# Step 5: E2E Tests
# =============================================================================
phase "Step 5: E2E Tests"

E2E_PASS=true
step "Running e2e tests..."
if (cd e2e && bun run test); then
  ok "e2e tests passed"
else
  E2E_PASS=false
  err "e2e tests failed"
fi

step "Stopping servers..."
./stop.sh || true
ok "Servers stopped"

if $E2E_PASS; then
  record_pass "e2e"
else
  record_fail "e2e"
fi

# =============================================================================
# Step 6: Pre-commit (all files)
# =============================================================================
phase "Step 6: Pre-commit (all files)"

step "Running .venv/bin/pre-commit run --all-files..."
if .venv/bin/pre-commit run --all-files; then
  ok "pre-commit passed"
  record_pass "pre-commit"
else
  err "pre-commit failed"
  record_fail "pre-commit"
fi

# =============================================================================
# Summary
# =============================================================================
phase "Summary"

echo ""
printf "  %-36s %s\n" "Check" "Result"
printf "  %-36s %s\n" "$(printf '%.0s─' {1..36})" "──────"

OVERALL_PASS=true
for i in "${!LABELS[@]}"; do
  label="${LABELS[$i]}"
  result="${RESULTS[$i]}"
  if [ "$result" = "pass" ]; then
    printf "  %-36s %b\n" "$label" "${GREEN}PASS${RESET}"
  else
    printf "  %-36s %b\n" "$label" "${RED}FAIL${RESET}"
    OVERALL_PASS=false
  fi
done

echo ""
if $OVERALL_PASS; then
  echo -e "  ${GREEN}${BOLD}All checks passed.${RESET}"
  exit 0
else
  echo -e "  ${RED}${BOLD}Some checks failed. See output above for details.${RESET}"
  exit 1
fi
