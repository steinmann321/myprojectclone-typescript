# myprojectclone-typescript

---

## Quickstart

### Prerequisites

You need **very little** on your machine:

- OS: **macOS** (with Homebrew) or **Ubuntu/Debian Linux** (with `apt-get`)
- CLI tools: `bash`, `curl`, `git`, `sed`, `tar`, `find`, `grep`
- On Linux: ability to run `apt-get` (via `sudo` or as root)
- On macOS: `brew` available in `PATH`

Everything else (Bun, Python venv, pre-commit tooling, security scanners, Playwright, etc.) is handled by the installer.

### Install command

Run the installer with the project name you want to see in docs and UI:

```bash
curl -fsSL "https://gitlab.maibornwolff.de/department-iss/applications/team-c/bea/templates/myprojectclone-typescript/-/raw/<branch>/install.sh" \
  | bash -s -- "Your Project Name"
```

Replace `<branch>` with the branch, tag, or commit you want to use (for example, `main` or a release tag).

After this finishes, the project is renamed, tools are installed, the SQLite database is set up, Playwright browsers are installed, and pre-commit hooks are wired.

You can now start coding (or point your coding agent at the repo).

---

## Copy & paste for your agent / LLM

Copy the block below into your coding agent as setup context for this template.

```md
You are working in a Bun monorepo template called **myprojectclone-typescript**.

Project layout:
- `backend/`  — NestJS + Fastify HTTP server, Prisma ORM (SQLite), port 3501
- `frontend/` — Next.js 15 App Router, Tailwind CSS + shadcn/ui components, port 3500
- `shared/`   — Zod schemas + inferred TypeScript types (no build step)
- `e2e/`      — Playwright end-to-end tests (Chromium)

Environment assumptions:
- The human has already run `install.sh` with a project name.
- Tools are available: `bun`, Python 3 with `.venv-precommit`, `pre-commit`, `semgrep`, `pyyaml`, `gitleaks`, `osv-scanner`, `trivy`.
- The SQLite dev database is ready (`backend/.env` with `DATABASE_URL`, `backend/prisma/data/dev.db`).
- Playwright browsers are installed.
- Git pre-commit hooks are installed.

Core commands you should use:
- `bun run dev`       — start backend + frontend together in watch mode.
- `bun run test`      — run unit/integration tests (backend, frontend, shared).
- `bun run test:e2e`  — run Playwright e2e tests (auto-starts servers).
- `bun run typecheck` — typecheck all packages.
- `bun run build`     — production build.
- `.venv-precommit/bin/pre-commit run --all-files` — run the full pre-commit quality framework.

Quality rules you must respect:
- **Do not** change or relax any thresholds (coverage, type coverage, duplication, complexity, etc.). Always fix root causes instead.
- **Do not** use `git commit --no-verify` unless the human explicitly tells you to do so in this conversation, and only with a commit message that explains why hooks were bypassed.
- Keep Prisma schema and migrations in sync; do not remove safety checks.
- Treat backend, frontend, shared, and e2e code as first-class: tests, types, and linting apply everywhere.

Database:
- Default database is SQLite for easy local use and CI.
- Do not switch to another database (e.g. Postgres) unless the human explicitly requests it.

Where to look for more details (if needed):
- `AGENTS.md` — detailed guidance for coding agents in this repo.
- `docs/pre-commit-hooks.md` — full description of the pre-commit hook quality framework.
```
