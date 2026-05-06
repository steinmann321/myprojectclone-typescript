# Quickstart

---

## 1. Architecture at a glance

The repository is a Bun workspace with four packages:

| Package    | Description                                                   | Port |
|-----------|---------------------------------------------------------------|------|
| `backend/`  | NestJS + Fastify HTTP server, Prisma ORM (**SQLite by default**) | :3501 |
| `frontend/` | Next.js 15 App Router, Tailwind CSS + shadcn/ui components   | :3500 |
| `shared/`   | `@<slug>/shared` — Zod schemas + inferred TS types (no build) | —    |
| `e2e/`      | Playwright end‑to‑end tests (Chromium)                       | —    |

---

## 2. First commands you actually need

```bash
bun run dev       # start backend + frontend together in watch mode
bun run test      # unit/integration tests (backend, frontend, shared)
bun run test:e2e  # Playwright e2e tests (auto‑starts servers)
bun run typecheck # typecheck all packages
bun run build     # production build
./run.sh          # start backend + frontend detached, logs to .pids/*.log
./stop.sh         # stop both
```

For detailed information about the hook phases and thresholds, see:

- [Pre‑commit hook quality framework](./docs/pre-commit-hooks.md)

---

## 3. Database: SQLite by default, easy to upgrade

Out of the box the backend uses **SQLite** via Prisma for convenience:

- Connection string: `backend/.env`
  - Default: `DATABASE_URL="file:./data/dev.db"`
- Schema: `backend/prisma/schema.prisma`
- Database file: `backend/prisma/data/dev.db`

For any serious deployment you usually want a real database (e.g. **PostgreSQL**). Typical migration steps:

1. **Choose a new database** (e.g. Postgres on your platform of choice).
2. Update **`backend/.env`**:

   ```env
   DATABASE_URL="postgresql://user:password@host:5432/dbname?schema=public"
   ```

3. Run migrations against the new database:

   ```bash
   bun run --cwd backend prisma migrate deploy
   ```

---

## 4. Styling & theming (frontend)

Frontend stack: **Next.js 15**, **Tailwind CSS v4**, and **shadcn/ui**.

Key files:

- `frontend/app/globals.css`
  - Imports Tailwind, shadcn, and animation CSS:
    ```css
    @import "tailwindcss";
    @import "tw-animate-css";
    @import "shadcn/tailwind.css";
    ```
  - Defines design tokens via CSS variables:
    - Light theme in `:root { ... }`
    - Dark theme overrides in `.dark { ... }`
  - Tokens include:
    - `--background`, `--foreground`
    - `--primary`, `--secondary`, `--accent`, `--muted`, etc.
    - Sidebar tokens: `--sidebar-*`
    - Chart tokens: `--chart-*`
    - Border radius scale: `--radius` and derived sizes
  - Tailwind’s `@theme inline { ... }` maps these to shadcn’s semantic tokens (`--color-primary`, `--color-background`, etc.), so shadcn/ui components pick them up automatically.

- `frontend/app/layout.tsx`
  - Configures the global font via `next/font` (`Geist` by default) and binds it to the `--font-sans` CSS variable:
    ```ts
    const geist = Geist({ subsets: ["latin"], variable: "--font-sans" });
    ```
  - Wrapping `<html>` with this variable makes changing the font a one‑liner.

- `frontend/components.json`
  - shadcn configuration:
    - `style`: base preset (e.g. `"base-nova"`).
    - `tailwind.css`: points to `app/globals.css` so shadcn uses your theme tokens.
    - `aliases`: how components are imported (e.g. `@/components/ui`).

**How to rebrand the UI:**

1. Adjust colors in `frontend/app/globals.css` (`:root` for light, `.dark` for dark).
2. Swap fonts in `frontend/app/layout.tsx` (change the `Geist` import/config).
3. Optionally tweak shadcn style/base color in `frontend/components.json`.

---
