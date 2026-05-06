# myprojectclone-typescript

Bun monorepo template with:

- **backend/** — NestJS + Fastify + Prisma (SQLite)
- **frontend/** — Next.js 15 App Router + Tailwind CSS + shadcn/ui-based components
- **shared/** — Zod schemas + inferred TS types (no build step)
- **e2e/** — Playwright end-to-end tests

This README focuses on **installing** the template and **rebranding** it to your own project.

For a detailed description of the **pre-commit pipeline and quality gates**, see:

- [Pre-commit hook pipeline](./docs/pre-commit-hooks.md)

---

## 1. One-time installation & rebranding

Before running the installer, ensure your machine has:

- A supported OS: **macOS** (with Homebrew) or **Ubuntu/Debian Linux** (with `apt-get`)
- Basic CLI tools: `bash`, `curl`, `git`, `sed`, `tar`, `find`, `grep`
- On Linux: ability to run `apt-get` (via `sudo` or as root)
- On macOS: `brew` available in `PATH`

Everything else (Bun, Python venv, pre-commit tooling, security scanners, Playwright, etc.) is handled by the script.

The project ships with an `install.sh` script that:

1. Renames the template (`myprojectclone-typescript`) to your own project name
2. Installs all required tooling (bun, Python + venv, semgrep, pre-commit, gitleaks, osv-scanner, trivy)
3. Sets up the database and Playwright browsers
4. Wires the pre-commit hook that enforces the full quality pipeline

The script supports both **local** usage and **remote** bootstrap via `curl`.

### 1.1. Choose your project name

Pick the **display name** you want to see in docs and UI, for example:

- `"Customer Portal"`
- `"MW SSA App"`
- `"Acme Analytics"`

From this, `install.sh` derives a **slug** by:

- Lowercasing
- Replacing spaces with `-`
- Keeping only `[a-z0-9-]`
- Collapsing repeated `-`
- Trimming leading/trailing `-`

Examples:

- `"MW SSA App"` → `mw-ssa-app`
- `"Customer Portal"` → `customer-portal`

The slug is used for package names and internal identifiers; the original string is kept as the human-facing display name.

If the slug would be empty (e.g. name contains no letters/digits) the script aborts with an error.

### 1.2. Remote install via curl

If you host this template somewhere (e.g. GitHub) and want a **single command** bootstrap, you can pipe the script directly into `bash` and pass the project name via `-s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/<org>/<repo>/<rev>/install.sh | bash -s -- "My Project Name"
```

This behaves exactly like the local invocation, just without cloning first. Typically you would:

1. Create a new empty directory
2. `cd` into it
3. Run the `curl | bash` command above

Adapt the URL to where you host `install.sh`.

---

## 2. What install.sh guarantees

After a successful run of the installer, for example:

```bash
curl -fsSL https://raw.githubusercontent.com/<org>/<repo>/<rev>/install.sh | bash -s -- "My Project Name"
```

you can rely on the following guarantees:

### 2.1. Tools in place

- `bun` is installed and available
- A local Python venv `.venv-precommit` exists with:
  - `python` ≥ 3.11
  - `pre-commit`
  - `semgrep`
  - `pyyaml`
- Security tools are installed and in `PATH`:
  - `gitleaks`
  - `osv-scanner`
  - `trivy`

### 2.2. Project renamed

- All internal references to `myprojectclone-typescript` in code and config are replaced by your slug
- User-visible names (README title, page titles, seed messages) use your chosen display name

### 2.3. Runtime ready

- `backend/.env` exists with a working `DATABASE_URL`
- Prisma client is generated and migrations are applied
- SQLite file `backend/prisma/data/dev.db` exists
- Playwright browsers are installed into the user cache (e.g. `~/.cache/ms-playwright`)

### 2.4. Git hooks wired

- `.git/hooks/pre-commit` is installed and executable
- Running `git commit` triggers the complete multi-phase quality pipeline described in [Pre-commit hook pipeline](./docs/pre-commit-hooks.md)

---

## 3. Verifying install.sh in a clean container

This repository includes a helper script to **validate the install process end-to-end in a fresh Ubuntu container** (using Docker; on macOS you typically run Docker through Colima or Docker Desktop):

```bash
bash test-install.sh
```

`test-install.sh` will:

1. Archive the working tree (excluding `.git`, `node_modules`, `.venv-precommit`)
2. Start an `ubuntu:24.04` container
3. Extract the repo into `/repo` inside the container
4. Run `install.sh "Test Project"` in `/repo`
5. Assert that:
   - All tools (bun, Python venv, semgrep, pre-commit, gitleaks, osv-scanner, trivy) are installed and usable
   - The project was correctly renamed to slug `test-project` with display name `Test Project`
   - `backend/.env` and the Prisma SQLite DB exist
   - Playwright browsers are installed
   - `bun run test` passes
   - The backend server starts and `/api/v1/health` responds

If anything fails, the script exits non-zero and prints a summary.

This script is suitable for CI to prove that `install.sh` can bootstrap a brand new environment.

---

## 4. Daily developer commands

Once `install.sh` has run successfully, you typically use these commands during development:

```bash
bun run dev       # start backend + frontend in watch mode
bun run test      # unit/integration tests (backend, frontend, shared)
bun run test:e2e  # Playwright e2e tests (auto-starts servers)
bun run typecheck # typecheck all packages
bun run build     # production build
```

To (re)run the pre-commit pipeline manually:

```bash
.venv-precommit/bin/pre-commit run --all-files
```

For detailed information about each hook and quality gate, see:

- [Pre-commit hook pipeline](./docs/pre-commit-hooks.md)
