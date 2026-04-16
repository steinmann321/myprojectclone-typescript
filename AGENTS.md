# myproject

Bun monorepo: Next.js frontend (:3000) + Hono backend (:3001) + Prisma (SQLite) + Zod schemas in shared/.

## Start / Stop

```bash
./run.sh   # starts backend and frontend detached, logs to .pids/*.log
./stop.sh  # stops both processes
```

## Dev (attached, with watch)

```bash
bun run dev   # runs both in parallel with output in terminal
```

## Other commands

```bash
bun test           # unit/integration tests (bun:test)
bun run test:e2e   # real e2e tests via Playwright (auto-starts servers)
bun run typecheck  # typecheck all packages
bun run build      # production build
```

## Pre-commit hooks

The project enforces strict code quality on every commit via a 12-phase pre-commit pipeline (`fail_fast: true`). The hooks collectively guarantee: no secrets or vulnerabilities reach the repo, code is consistently formatted and lint-clean, nothing is unused or duplicated, all types are fully sound (100% type coverage, zero `any`), complexity and architecture boundaries are respected, tests pass with ≥ 90% coverage, the production build succeeds, and e2e tests pass — before a commit is ever created.

**`git commit --no-verify` is never used** unless the user explicitly confirms it in the current conversation. When used, the commit message must clearly state that hooks were bypassed and why. Bypassing hooks is a last resort, not a convenience — every hook exists for a reason.

**Lowering quality rules is not allowed.** Thresholds (coverage, complexity, type coverage, duplication limits, etc.) must never be relaxed to make a check pass. If a hook fails, the code must be fixed — not the rule. Any exception requires an explicit, technically sound justification; convenience or time pressure are not valid reasons.

## Structure

- `backend/` — Hono HTTP server + Prisma (SQLite) DB, runs on :3001
- `frontend/` — Next.js 15 App Router, runs on :3000
- `shared/`   — `@myproject/shared` Zod schemas + inferred TS types (no build step)
- `e2e/`      — Playwright real e2e tests (API + UI, auto-starts servers)
