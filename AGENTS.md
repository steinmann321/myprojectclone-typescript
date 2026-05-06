# myprojectclone-typescript

Bun monorepo: Next.js frontend (:3500) + NestJS/Fastify backend (:3501) + Prisma (SQLite) + Zod schemas in shared/.

## Commands

```bash
./run.sh          # start backend + frontend detached (logs to .pids/*.log)
./stop.sh         # stop both
```

## Structure

- `backend/`  — NestJS + Fastify HTTP server, Prisma ORM (SQLite), :3501
- `frontend/` — Next.js 15 App Router, Tailwind CSS, :3500
- `shared/`   — `@myprojectclone-typescript/shared` Zod schemas + inferred TS types (no build step)
- `e2e/`      — Playwright real e2e tests (auto-starts servers)

## Pre-commit hooks

Every `git commit` runs a strict 10-phase **quality framework**.

**`git commit --no-verify` is never used** unless the user explicitly confirms it in the current conversation. When used, the commit message must clearly state that hooks were bypassed and why.

**Lowering quality rules is not allowed.** Thresholds (coverage, complexity, type coverage, duplication limits, etc.) must never be relaxed to make a check pass. Fix the code, not the rule.
