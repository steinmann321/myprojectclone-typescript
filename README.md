# myprojectclone-typescript

---

## Quickstart

```bash
curl -fsSL "https://gitlab.maibornwolff.de/department-iss/applications/team-c/bea/templates/myprojectclone-typescript/-/raw/<branch>/install.sh" \
  | bash -s -- "Your Project Name"
```

Replace `<branch>` with the branch, tag, or commit you want to use.

---

## Copy & paste for your agent / LLM

```md
Project layout:
- backend/  — NestJS + Fastify + Prisma (SQLite), port 3501
- frontend/ — Next.js 15 App Router + Tailwind CSS + shadcn/ui, port 3500
- shared/   — Zod schemas + inferred TypeScript types
- e2e/      — Playwright end-to-end tests

Commands:
- bun run dev
- bun run test
- bun run test:e2e
- bun run typecheck
- bun run build
- .venv-precommit/bin/pre-commit run --all-files

Rules:
- do not relax quality thresholds
- do not use `git commit --no-verify` unless explicitly requested

Docs:
- AGENTS.md
- docs/pre-commit-hooks.md
```
