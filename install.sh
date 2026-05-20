#!/usr/bin/env bash
# install.sh — rebrand this template to your project name and bootstrap all tools
#
# Local:  bash install.sh <new-name>
# Remote (safer):
#   curl -fsSL -o install.sh <url>/install.sh
#   bash install.sh <new-name>
#
# Accepts any project name (e.g. "MW SSA App").
# Derives a package-safe slug (e.g. mw-ssa-app) for code/config,
# and uses the original display name in headings and user-visible strings.

set -euo pipefail

TEMPLATE_NAME="myprojectclone-typescript"

NEW=${1:-}

if [[ -z "$NEW" ]]; then
  echo "Usage: bash install.sh <new-name>" >&2
  exit 1
fi

DISPLAY="$NEW"
SLUG=$(echo "$NEW" \
  | tr '[:upper:]' '[:lower:]' \
  | sed 's/[[:space:]]/-/g' \
  | tr -cd 'a-z0-9-' \
  | sed 's/--*/-/g' \
  | sed 's/^-//;s/-$//')

if [[ -z "$SLUG" ]]; then
  echo "Error: '$NEW' produces an empty package slug. Use letters, numbers, or hyphens." >&2
  exit 1
fi

if [[ "$SLUG" == "$TEMPLATE_NAME" ]]; then
  echo "New name is the same as the template name — nothing to do." >&2
  exit 0
fi

echo "Template:  $TEMPLATE_NAME"
echo "Slug:      $SLUG"
echo "Display:   $DISPLAY"
echo ""

# ── Platform detection ────────────────────────────────────────────────────────
OS="$(uname -s)"

# ── Step 1: Install bun (if missing) ─────────────────────────────────────────
echo "==> Checking bun ..."
if ! command -v bun &>/dev/null; then
  echo "    bun not found — installing ..."
  # NOTE: bun is installed via the official vendor-recommended command.
  # We intentionally accept this single curl|bash use; all other tools are
  # installed from pinned releases with checksum verification.
  # See: https://bun.com/docs/installation
  curl -fsSL https://bun.sh/install | bash
  export PATH="$HOME/.bun/bin:$PATH"
fi
echo "    bun $(bun --version)"

# ── Step 2: Check python3 (required, but not auto-installed on Linux) ────────
echo "==> Checking python3 ..."
if ! command -v python3 &>/dev/null; then
  if [[ "$OS" == "Darwin" ]]; then
    echo "    python3 not found — installing via Homebrew ..."
    brew install python3
  elif command -v apt-get &>/dev/null; then
    echo "ERROR: python3 is not installed." >&2
    echo "       On Debian/Ubuntu, run (outside this script):" >&2
    echo "         sudo apt-get update" >&2
    echo "         sudo apt-get install -y python3 python3-venv" >&2
    echo "       Then re-run: bash install.sh \"$NEW\"" >&2
    exit 1
  else
    echo "ERROR: python3 not found and no supported package manager (brew/apt-get) available." >&2
    echo "       Install python3 manually and re-run." >&2
    exit 1
  fi
fi
echo "    $(python3 --version)"

# ── Step 3: Create .venv-precommit/ and install tools ────────────────────────
PRE_COMMIT_VERSION="4.6.0"
SEMGREP_VERSION="1.163.0"
PYYAML_VERSION="6.0.2"

echo "==> Setting up .venv-precommit/ ..."
python3 -m venv .venv-precommit
.venv-precommit/bin/pip install --quiet --upgrade pip
.venv-precommit/bin/pip install --quiet \
  "pre-commit==${PRE_COMMIT_VERSION}" \
  "semgrep==${SEMGREP_VERSION}" \
  "pyyaml==${PYYAML_VERSION}"
echo "    semgrep $(.venv-precommit/bin/semgrep --version 2>&1 | head -1)"
echo "    pre-commit $(.venv-precommit/bin/pre-commit --version)"

# ── Step 4: Install gitleaks (pinned, with checksum verification) ────────────
GITLEAKS_VERSION="8.30.1"

echo "==> Checking gitleaks ..."
if ! command -v gitleaks &>/dev/null; then
  echo "    gitleaks not found — installing v${GITLEAKS_VERSION} ..."
  if [[ "$OS" == "Darwin" ]]; then
    brew install gitleaks
  else
    case "$(uname -m)" in
      x86_64)        GL_ARCH="x64" ;;
      aarch64|arm64) GL_ARCH="arm64" ;;
      *) echo "ERROR: unsupported arch $(uname -m) for gitleaks" >&2; exit 1 ;;
    esac

    GITLEAKS_TGZ="gitleaks_${GITLEAKS_VERSION}_linux_${GL_ARCH}.tar.gz"
    GITLEAKS_URL="https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/${GITLEAKS_TGZ}"
    GITLEAKS_SHA_URL="https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_checksums.txt"

    TMPDIR_GL="$(mktemp -d)"
    trap 'rm -rf "$TMPDIR_GL"' EXIT

    echo "    Downloading gitleaks from ${GITLEAKS_URL} ..."
    curl -fsSL "$GITLEAKS_URL" -o "$TMPDIR_GL/$GITLEAKS_TGZ"
    curl -fsSL "$GITLEAKS_SHA_URL" -o "$TMPDIR_GL/checksums.txt"

    echo "    Verifying gitleaks checksum ..."
    GL_EXPECTED_LINE="$(grep "  $GITLEAKS_TGZ" "$TMPDIR_GL/checksums.txt" || true)"
    if [[ -z "$GL_EXPECTED_LINE" ]]; then
      echo "ERROR: checksum entry for $GITLEAKS_TGZ not found." >&2
      exit 1
    fi
    GL_EXPECTED_HASH="${GL_EXPECTED_LINE%% *}"

    if command -v sha256sum &>/dev/null; then
      echo "${GL_EXPECTED_HASH}  $TMPDIR_GL/$GITLEAKS_TGZ" | sha256sum -c -
    elif command -v shasum &>/dev/null; then
      echo "${GL_EXPECTED_HASH}  $TMPDIR_GL/$GITLEAKS_TGZ" | shasum -a 256 -c -
    else
      echo "ERROR: no sha256 tool (sha256sum or shasum) available for checksum verification." >&2
      exit 1
    fi

    echo "    Extracting gitleaks ..."
    tar -xzf "$TMPDIR_GL/$GITLEAKS_TGZ" -C "$TMPDIR_GL" gitleaks

    mkdir -p "$HOME/.local/bin"
    mv "$TMPDIR_GL/gitleaks" "$HOME/.local/bin/gitleaks"
    chmod +x "$HOME/.local/bin/gitleaks"
  fi
fi
echo "    gitleaks $(gitleaks version 2>/dev/null || gitleaks --version 2>/dev/null || echo "(installed)")"

# ── Step 5: Install osv-scanner (pinned, with checksum verification) ────────
OSV_VERSION="v2.3.8"

echo "==> Checking osv-scanner ..."
if ! command -v osv-scanner &>/dev/null; then
  echo "    osv-scanner not found — installing ${OSV_VERSION} ..."
  if [[ "$OS" == "Darwin" ]]; then
    brew install osv-scanner
  else
    case "$(uname -m)" in
      x86_64)        OSV_ARCH="amd64" ;;
      aarch64|arm64) OSV_ARCH="arm64" ;;
      *) echo "ERROR: unsupported arch $(uname -m) for osv-scanner" >&2; exit 1 ;;
    esac

    OSV_BIN="osv-scanner_linux_${OSV_ARCH}"
    OSV_URL="https://github.com/google/osv-scanner/releases/download/${OSV_VERSION}/${OSV_BIN}"
    OSV_SHA_URL="https://github.com/google/osv-scanner/releases/download/${OSV_VERSION}/osv-scanner_SHA256SUMS"

    TMPDIR_OSV="$(mktemp -d)"
    trap 'rm -rf "$TMPDIR_OSV"' EXIT

    echo "    Downloading osv-scanner from ${OSV_URL} ..."
    curl -fsSL "$OSV_URL" -o "$TMPDIR_OSV/$OSV_BIN"
    curl -fsSL "$OSV_SHA_URL" -o "$TMPDIR_OSV/SHA256SUMS"

    echo "    Verifying osv-scanner checksum ..."
    OSV_EXPECTED_LINE="$(grep "  $OSV_BIN" "$TMPDIR_OSV/SHA256SUMS" || true)"
    if [[ -z "$OSV_EXPECTED_LINE" ]]; then
      echo "ERROR: checksum entry for $OSV_BIN not found." >&2
      exit 1
    fi
    OSV_EXPECTED_HASH="${OSV_EXPECTED_LINE%% *}"

    if command -v sha256sum &>/dev/null; then
      echo "${OSV_EXPECTED_HASH}  $TMPDIR_OSV/$OSV_BIN" | sha256sum -c -
    elif command -v shasum &>/dev/null; then
      echo "${OSV_EXPECTED_HASH}  $TMPDIR_OSV/$OSV_BIN" | shasum -a 256 -c -
    else
      echo "ERROR: no sha256 tool (sha256sum or shasum) available for checksum verification." >&2
      exit 1
    fi

    mkdir -p "$HOME/.local/bin"
    mv "$TMPDIR_OSV/$OSV_BIN" "$HOME/.local/bin/osv-scanner"
    chmod +x "$HOME/.local/bin/osv-scanner"
  fi
fi
echo "    osv-scanner $(osv-scanner --version 2>/dev/null || echo "(installed)")"

# ── Step 6: Install trivy (pinned, with checksum verification) ───────────────
TRIVY_VERSION="0.70.0"

echo "==> Checking trivy ..."
if ! command -v trivy &>/dev/null; then
  echo "    trivy not found — installing v${TRIVY_VERSION} ..."

  case "$OS" in
    Darwin) TRIVY_OS="macOS" ;;
    Linux)  TRIVY_OS="Linux" ;;
    *)
      echo "ERROR: unsupported OS '$OS' for trivy auto-install." >&2
      echo "       Please install trivy manually: https://aquasecurity.github.io/trivy/" >&2
      exit 1
      ;;
  esac

  case "$(uname -m)" in
    x86_64)        TRIVY_ARCH="64bit" ;;
    arm64|aarch64) TRIVY_ARCH="ARM64" ;;
    *)
      echo "ERROR: unsupported arch '$(uname -m)' for trivy auto-install." >&2
      echo "       Please install trivy manually: https://aquasecurity.github.io/trivy/" >&2
      exit 1
      ;;
  esac

  TRIVY_TGZ="trivy_${TRIVY_VERSION}_${TRIVY_OS}-${TRIVY_ARCH}.tar.gz"
  TRIVY_URL="https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/${TRIVY_TGZ}"
  TRIVY_SHA_URL="https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_checksums.txt"

  TMPDIR="$(mktemp -d)"
  trap 'rm -rf "$TMPDIR"' EXIT

  echo "    Downloading trivy from ${TRIVY_URL} ..."
  curl -fsSL "$TRIVY_URL" -o "$TMPDIR/$TRIVY_TGZ"
  curl -fsSL "$TRIVY_SHA_URL" -o "$TMPDIR/checksums.txt"

  echo "    Verifying checksum ..."
  EXPECTED_LINE="$(grep "  $TRIVY_TGZ" "$TMPDIR/checksums.txt" || true)"
  if [[ -z "$EXPECTED_LINE" ]]; then
    echo "ERROR: checksum entry for $TRIVY_TGZ not found." >&2
    exit 1
  fi
  EXPECTED_HASH="${EXPECTED_LINE%% *}"

  if command -v sha256sum &>/dev/null; then
    echo "${EXPECTED_HASH}  $TMPDIR/$TRIVY_TGZ" | sha256sum -c -
  elif command -v shasum &>/dev/null; then
    echo "${EXPECTED_HASH}  $TMPDIR/$TRIVY_TGZ" | shasum -a 256 -c -
  else
    echo "ERROR: no sha256 tool (sha256sum or shasum) available for checksum verification." >&2
    exit 1
  fi

  echo "    Extracting trivy ..."
  tar -xzf "$TMPDIR/$TRIVY_TGZ" -C "$TMPDIR" trivy

  mkdir -p "$HOME/.local/bin"
  mv "$TMPDIR/trivy" "$HOME/.local/bin/trivy"
  chmod +x "$HOME/.local/bin/trivy"

  # Ensure this session can see the new trivy binary
  export PATH="$HOME/.local/bin:$PATH"

  echo "    trivy installed to $HOME/.local/bin/trivy"
fi

echo "    trivy $(trivy --version 2>/dev/null | head -1 || echo "(installed)")"

# On Linux, ensure ~/.local/bin is in PATH for this session
if [[ "$OS" != "Darwin" ]]; then
  export PATH="$HOME/.local/bin:$PATH"
  echo ""
  echo "NOTE: Add the following to your ~/.bashrc or ~/.zshrc so the tools remain available:"
  echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
  echo ""
fi

# ── Detect sed in-place flag (macOS vs GNU) ───────────────────────────────────
if sed --version &>/dev/null 2>&1; then
  SED_INPLACE=(-i)      # GNU sed
else
  SED_INPLACE=(-i '')   # BSD/macOS sed
fi

# ── Helper: escape strings for use in sed replacement ────────────────────────
sed_escape_replacement() {
  # Escape &, |, and \, which are special in sed replacement strings
  printf '%s' "$1" | sed -e 's/[|\&\\]/\\&/g'
}

# ── Guard: ensure we are in the template root before destructive operations ──
ensure_template_root() {
  # Basic structural checks
  local required_paths=(
    "backend" "frontend" "shared" "e2e" \
    "install.sh" "README.md" "QUICKSTART.md" "AGENTS.md"
  )

  for p in "${required_paths[@]}"; do
    if [[ ! -e "$p" ]]; then
      echo "ERROR: install.sh must be run from the template root (missing '$p')." >&2
      echo "       Current directory: $(pwd)" >&2
      exit 1
    fi
  done

  # Extra safety: require that the template name still appears somewhere obvious
  if ! grep -qF "$TEMPLATE_NAME" README.md 2>/dev/null; then
    echo "ERROR: README.md does not mention template name '$TEMPLATE_NAME'." >&2
    echo "       This does not look like a fresh clone of the '$TEMPLATE_NAME' template." >&2
    echo "       Aborting to avoid corrupting the wrong project." >&2
    exit 1
  fi
}

# ── Find all relevant regular files (skip symlinks, node_modules, bun.lock, this script) ──
find_files() {
  find . -type f \
    \( -name "*.ts" -o -name "*.tsx" -o -name "*.json" \
       -o -name "*.md" -o -name "*.yml" -o -name "*.sh" \) \
    ! -path "*/node_modules/*" \
    ! -path "*/.venv-precommit/*" \
    ! -name "bun.lock" \
    ! -name "install.sh" \
    | sort
}

echo ""
ensure_template_root
echo "==> Renaming project files ..."

# Step A: Replace template name with slug everywhere
CHANGED=0
while IFS= read -r f; do
  if grep -qF "$TEMPLATE_NAME" "$f" 2>/dev/null; then
    LC_ALL=C sed "${SED_INPLACE[@]}" "s|${TEMPLATE_NAME}|${SLUG}|g" "$f"
    echo "  updated: $f"
    (( CHANGED++ )) || true
  fi
done < <(find_files)

# Step B: Apply display name in user-visible places (only when it differs from slug)
if [[ "$DISPLAY" != "$SLUG" ]]; then
  echo ""
  echo "Applying display name in headings and messages ..."

  DISPLAY_SED=$(sed_escape_replacement "$DISPLAY")

  # Markdown H1 headings
  while IFS= read -r f; do
    [[ "$f" == *.md ]] || continue
    LC_ALL=C sed "${SED_INPLACE[@]}" "s|^# ${SLUG}$|# ${DISPLAY_SED}|g" "$f"
  done < <(find_files)

  # Frontend page title and description (layout.tsx)
  if [[ -f frontend/app/layout.tsx ]]; then
    sed "${SED_INPLACE[@]}" \
      "s|title: \"${SLUG}\"|title: \"${DISPLAY_SED}\"|g" \
      frontend/app/layout.tsx
    sed "${SED_INPLACE[@]}" \
      "s|description: \"${SLUG} monorepo template\"|description: \"${DISPLAY_SED} monorepo template\"|g" \
      frontend/app/layout.tsx
  fi

  # Seed and fixture messages
  for f in \
    backend/src/seed/seed.service.ts \
    backend/src/health/health.controller.spec.ts
  do
    [[ -f "$f" ]] || continue
    LC_ALL=C sed "${SED_INPLACE[@]}" "s|${SLUG} is running|${DISPLAY_SED} is running|g" "$f"
  done
fi

echo ""
echo "$CHANGED file(s) updated."

# ── Step 7: Install dependencies ─────────────────────────────────────────────
echo ""
echo "==> Running bun install ..."
bun install

# ── Step 8: Set up database ──────────────────────────────────────────────────
echo ""
echo "==> Setting up database ..."
if [[ ! -f backend/.env ]]; then
  printf 'DATABASE_URL="file:./data/dev.db"\n' > backend/.env
  echo "    Created backend/.env (DATABASE_URL=file:./data/dev.db)"
fi
mkdir -p backend/prisma/data
bun run --cwd backend prisma generate
bun run --cwd backend prisma migrate deploy
echo "    Database ready."

# ── Step 9: Install Playwright browsers ──────────────────────────────────────
echo ""
echo "==> Installing Playwright browsers (Chromium only) ..."
if [[ -d e2e ]]; then
  if [[ "$OS" == "Darwin" ]]; then
    (cd e2e && bunx playwright install chromium)
  else
    (cd e2e && bunx playwright install chromium --with-deps)
  fi
else
  echo "    e2e/ directory not found; skipping Playwright install."
fi

# ── Step 10: Initialize fresh git repository ─────────────────────────────────
echo ""
echo "==> Initializing fresh git repository (main) ..."
if command -v git &>/dev/null; then
  if [[ -d .git ]]; then
    rm -rf .git
  fi
  if git init --initial-branch=main >/dev/null 2>&1; then
    :
  else
    git init >/dev/null 2>&1
    git checkout -b main >/dev/null 2>&1 || true
  fi
  git add -A
  git commit -m "chore: initial project scaffolding" >/dev/null 2>&1 || true
else
  echo "    git not found; skipping git reinitialisation."
fi

# ── Step 11: Wire git hooks via pre-commit ───────────────────────────────────
echo ""
echo "==> Installing pre-commit hooks ..."
.venv-precommit/bin/pre-commit install

echo ""
echo "Done. Project renamed to '${DISPLAY}' (slug: ${SLUG})."
echo "All tools are installed, git is initialised, and hooks are wired."

# ── Step 12: Remove installer script from the new project (if present) ──────
if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
  SCRIPT_PATH="${BASH_SOURCE[0]}"
  if [[ -f "$SCRIPT_PATH" ]]; then
    rm -f "$SCRIPT_PATH"
  fi
fi
