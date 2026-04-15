# myproject

Bun monorepo: Next.js frontend (:3000) + Bun backend (:3001) + shared TS types.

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

## Structure

- `backend/` — `Bun.serve` HTTP server + `bun:sqlite` DB, runs on :3001
- `frontend/` — Next.js 15 App Router, runs on :3000
- `shared/`   — `@myproject/shared` TypeScript types (no build step)
- `e2e/`      — Playwright real e2e tests (API + UI, auto-starts servers)
