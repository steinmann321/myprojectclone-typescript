#!/usr/bin/env bash
set -euo pipefail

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
warn()  { echo -e "  ${YELLOW}⚠${RESET}  $*"; }
ok()    { echo -e "  ${GREEN}✓${RESET}  $*"; }
err()   { echo -e "  ${RED}✗${RESET}  $*" >&2; }

# ── Guard: macOS only ─────────────────────────────────────────────────────────
if [ "$(uname -s)" != "Darwin" ]; then
  err "mac_setup.sh must only run on macOS (Darwin). Detected: $(uname -s)"
  exit 1
fi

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
# PHASE A: Prerequisites
# =============================================================================
phase "Phase A: Prerequisites"

# git
if ! command -v git &>/dev/null; then
  err "git is not installed. Run: xcode-select --install"
  exit 1
fi
ok "git $(git --version | cut -d' ' -f3)"

# python3 >= 3.11 (required for tomllib stdlib used in check_toml.sh)
if ! command -v python3 &>/dev/null; then
  err "python3 not found. Install via: brew install python@3.11"
  exit 1
fi
PYTHON_VER="$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
PYTHON_MAJOR="$(echo "$PYTHON_VER" | cut -d. -f1)"
PYTHON_MINOR="$(echo "$PYTHON_VER" | cut -d. -f2)"
if [ "$PYTHON_MAJOR" -lt 3 ] || { [ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -lt 11 ]; }; then
  err "python3 >= 3.11 required (found $PYTHON_VER). Install via: brew install python@3.11"
  exit 1
fi
ok "python3 $PYTHON_VER"

# Homebrew — install if missing
if ! command -v brew &>/dev/null; then
  step "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Add Homebrew to PATH for the current session (Apple Silicon vs Intel)
  if [ -f "/opt/homebrew/bin/brew" ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -f "/usr/local/bin/brew" ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi
ok "brew $(brew --version 2>/dev/null | head -1 | awk '{print $2}')"

# bun — install if missing
if ! command -v bun &>/dev/null; then
  step "Installing Bun..."
  curl -fsSL https://bun.sh/install | bash
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
  # shellcheck disable=SC1091
  [ -f "$HOME/.bun/env" ] && source "$HOME/.bun/env"
fi
ok "bun $(bun --version)"

# =============================================================================
# PHASE B: Homebrew System Tools (idempotent)
# =============================================================================
phase "Phase B: Homebrew System Tools"

brew_install() {
  local pkg="$1"
  if brew ls --versions "$pkg" &>/dev/null; then
    ok "$pkg already installed ($(brew ls --versions "$pkg" | awk '{print $2}'))"
  else
    step "Installing $pkg..."
    brew install "$pkg"
    ok "$pkg installed"
  fi
}

brew_install gitleaks
brew_install trivy
brew_install osv-scanner

# =============================================================================
# PHASE C: Python Venv + Packages
# =============================================================================
phase "Phase C: Python Venv + Packages"

if [ ! -d ".venv" ]; then
  step "Creating Python venv at .venv/ ..."
  python3 -m venv .venv
fi
ok ".venv exists"

step "Upgrading pip..."
.venv/bin/pip install --quiet --upgrade pip

step "Installing pre-commit, semgrep, pyyaml..."
.venv/bin/pip install --quiet --upgrade pre-commit semgrep pyyaml
ok "pre-commit $(.venv/bin/pre-commit --version | awk '{print $2}')"
ok "semgrep $(.venv/bin/semgrep --version 2>/dev/null | head -1)"

# =============================================================================
# PHASE D: Bun Dependencies
# =============================================================================
phase "Phase D: Bun Dependencies"

step "Running bun install (all workspaces)..."
bun install
ok "Dependencies installed"

# =============================================================================
# PHASE E: Environment + Data Directory
# =============================================================================
phase "Phase E: Environment + Data Directory"

if [ ! -f ".env" ]; then
  step "Creating .env from .env.example..."
  cp .env.example .env
  ok ".env created"
else
  warn ".env already exists — not overwritten"
fi

# backend/.env → ../.env symlink so `bun --cwd backend` finds DATABASE_URL.
# Bun loads .env only from its cwd; it does not traverse parent directories.
# The symlink is not committed (.gitignore covers *.env in subdirs).
if [ ! -e "backend/.env" ]; then
  step "Creating backend/.env → ../.env symlink..."
  ln -sf ../.env backend/.env
  ok "backend/.env symlink created"
else
  ok "backend/.env already exists — not overwritten"
fi

mkdir -p data/
ok "data/ directory ready"

# =============================================================================
# PHASE F: Database Setup
# =============================================================================
phase "Phase F: Database Setup"

step "Applying migrations and generating Prisma client (prisma migrate dev)..."
# migrate dev: applies pending migrations + auto-runs prisma generate.
# Matches the dev workflow the hooks enforce (prisma_migrate_drift.sh checks
# --from-migrations vs schema; migrate dev is what keeps them in sync).
# DATABASE_URL is found via the backend/.env → ../.env symlink created in Phase E.
bun run db:migrate

ok "Database ready"

# =============================================================================
# PHASE G: Playwright Browsers
# =============================================================================
phase "Phase G: Playwright Browsers"

step "Installing Playwright Chromium browser..."
cd e2e && bunx playwright install chromium && cd "$SCRIPT_DIR"
ok "Chromium installed"

# =============================================================================
# PHASE H: Git Reinitialization
# =============================================================================
phase "Phase H: Git Reinitialization"

step "Removing existing git history..."
rm -rf .git

step "Initializing fresh git repository on 'main'..."
if git init --initial-branch=main 2>/dev/null; then
  ok "git init --initial-branch=main"
else
  git init
  git checkout -b main
  ok "git init + checkout -b main (git < 2.28 fallback)"
fi

# =============================================================================
# PHASE I: Pre-commit Hook Installation
# =============================================================================
phase "Phase I: Pre-commit Hook Installation"

# Must run after Phase H (git init) — hooks live in .git/hooks/
step "Installing pre-commit git hook..."
.venv/bin/pre-commit install
ok "pre-commit hook installed in .git/hooks/pre-commit"

# =============================================================================
# PHASE J: Full Verification
# =============================================================================
phase "Phase J: Full Verification"

step "Type checking all workspaces..."
bun run typecheck
ok "typecheck passed"

step "Running unit/integration tests..."
bun run test
ok "tests passed"

step "Starting servers (required for Next.js prerender + e2e)..."
./run.sh
wait_for_port 3501
wait_for_port 3500

step "Building (shared + frontend)..."
# Next.js prerender fetches live backend data at build time; backend must be up.
bun run build
ok "build passed"

E2E_FAILED=false
step "Running e2e tests..."
if (cd e2e && bun run test); then
  ok "e2e tests passed"
else
  E2E_FAILED=true
  err "e2e tests failed"
fi

step "Stopping servers..."
./stop.sh || true
ok "Servers stopped"

if $E2E_FAILED; then
  err "Phase J failed: e2e tests did not pass. Fix failures before continuing."
  exit 1
fi

step "Running pre-commit on all files..."
# Skip the branch-protection hook: it correctly blocks main, but at this point
# we have no commits yet so we can't switch to a feature branch. Phase K uses
# --no-verify for the one-time init commit; the hook fires on all future commits.
SKIP=no-commit-to-branch .venv/bin/pre-commit run --all-files
ok "pre-commit passed on all files"

# =============================================================================
# PHASE K: Initial Commit
# =============================================================================
phase "Phase K: Initial Commit"

git add .
git commit --no-verify -m "$(cat <<'EOF'
chore: initial project setup from template

All pre-commit hook phases verified by mac_setup.sh Phase J.
--no-verify used intentionally for this one-time initialization commit.
EOF
)"
ok "Initial commit created on 'main'"

# =============================================================================
# PHASE L: Success Summary
# =============================================================================
phase "Phase L: Setup Complete"

echo ""
echo -e "${GREEN}${BOLD}Setup complete!${RESET}"
echo ""
echo -e "  Start servers:    ${BOLD}./run.sh${RESET}"
echo -e "  Stop servers:     ${BOLD}./stop.sh${RESET}"
echo -e "  Re-verify:        ${BOLD}./verify.sh${RESET}"
echo -e "  Commit as usual:  ${BOLD}git commit${RESET}  (all hooks run automatically)"
echo ""
