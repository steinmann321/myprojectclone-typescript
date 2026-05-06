# Pre-commit hook quality framework

Bun monorepo: NestJS backend + Next.js frontend + Prisma (SQLite) + Zod schemas in shared/.

## Architecture

| Package | Description | Port |
|---------|-------------|------|
| `backend/` | NestJS + Fastify HTTP server, Prisma ORM (SQLite) | :3501 |
| `frontend/` | Next.js 15 App Router, Tailwind CSS | :3500 |
| `shared/` | `@myprojectclone-typescript/shared` — Zod schemas + inferred TS types, no build step | — |
| `e2e/` | Playwright tests (Chromium), auto-starts both servers | — |

---

## Pre-commit hooks

Every `git commit` runs a 10-phase pipeline (`fail_fast: true`). Fix the code, not the threshold — no quality rule may be lowered to make a check pass.

| Phase | Name | Key threshold |
|-------|------|---------------|
| 1 | Safety & Syntax | — |
| 2 | Formatting & Schema | — |
| 3 | Dead code | — |
| 4 | Vulnerability scan | ≥ moderate (audit), MEDIUM + HIGH + CRITICAL (trivy) |
| 5 | Static analysis | ≤ 400 lines (shared ≤ 200), no magic numbers/strings, no security violations |
| 6 | Type safety | 100% type coverage |
| 7 | Module architecture | no circular deps, layer rules, 0% duplication |
| 8 | Build | must compile |
| 9 | Tests | ≥ 90% lines, functions, branches (vitest + Istanbul) |
| 10 | E2E | all tests pass |

---

### Phase 1 — Safety & Syntax

Validates file syntax, blocks merge-conflict markers and direct commits to `main`, bans TODO/FIXME/HACK/XXX comment markers (open a tracked issue instead), and scans for secrets.

> **Python requirements:** `check-yaml` needs PyYAML (`pip3 install pyyaml`). `check-toml` uses `tomllib` from the Python standard library, which requires **Python ≥ 3.11**. `check-case-conflict` requires Python 3. `gitleaks` requires `brew install gitleaks`.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `trailing-whitespace` | pre-commit/pre-commit-hooks v6.0.0 | — |
| `end-of-file-fixer` | pre-commit/pre-commit-hooks v6.0.0 | — |
| `check-json` | `.hooks/check_json.sh` | — |
| `check-yaml` | `.hooks/check_yaml.sh` | — |
| `check-toml` | `.hooks/check_toml.sh` | — |
| `check-merge-conflict` | `.hooks/check_merge_conflict.sh` | — |
| `check-case-conflict` | `.hooks/check_case_conflict.sh` | — |
| `check-no-todos` | `.hooks/check_no_todos.sh` | — |
| `no-commit-to-branch` | `.hooks/no_commit_to_branch.sh` | — |
| `gitleaks` | `.hooks/gitleaks.sh` | `.gitleaks.toml` |

---

### Phase 2 — Formatting & Schema

Biome enforces formatting, a strict lint ruleset, and the full `a11y` recommended ruleset (`useAltText`, `useButtonType`, `noStaticElementInteractions`, `useKeyWithClickEvents`, and ~20 more) in a single pass across all workspaces. Both Prisma schema hooks run together when `.prisma` files are staged — format is checked before validation so the schema is normalised first. `prisma-migrate-drift` runs on every commit and fails if the Prisma schema has diverged from the existing migrations (i.e. a schema change was made without generating a migration).

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `biome-check` | `.hooks/biome_check.sh` | `biome.json` |
| `prisma-format` | `.hooks/prisma_format.sh` | — |
| `prisma-validate` | `.hooks/prisma_validate.sh` | — |
| `prisma-migrate-drift` | `.hooks/prisma_migrate_drift.sh` | — |

Auto-fix: `bunx @biomejs/biome@2.4.12 check --write .`

---

### Phase 3 — Dead code

Knip scans all four workspaces for unused files, exports, and dependencies.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `knip-all` | `.hooks/knip.sh` | `knip.config.ts` |

---

### Phase 4 — Vulnerability scan

Lockfile integrity and license compliance are checked first; then three independent scanners check every workspace for known CVEs and advisory database matches.

> **Tool requirements:** `osv-scan` needs `brew install osv-scanner`. The four `trivy` hooks need `brew install trivy`.

| Hook ID | Implementation | Threshold |
|---------|---------------|-----------|
| `check-lockfile` | `.hooks/check_lockfile.sh` | bun.lock in sync with package.json |
| `license-check` | `.hooks/license_check.sh` | no copyleft (GPL/AGPL/LGPL/MPL…) |
| `backend-npm-audit` | `.hooks/npm_audit_backend.sh` | ≥ moderate |
| `frontend-npm-audit` | `.hooks/npm_audit_frontend.sh` | ≥ moderate |
| `e2e-npm-audit` | `.hooks/npm_audit_e2e.sh` | ≥ moderate |
| `shared-npm-audit` | `.hooks/npm_audit_shared.sh` | ≥ moderate |
| `osv-scan` | `.hooks/osv_scan.sh` | any GHSA/NVD match |
| `backend-trivy` | `.hooks/trivy_audit_backend.sh` | MEDIUM + HIGH + CRITICAL |
| `frontend-trivy` | `.hooks/trivy_audit_frontend.sh` | MEDIUM + HIGH + CRITICAL |
| `e2e-trivy` | `.hooks/trivy_audit_e2e.sh` | MEDIUM + HIGH + CRITICAL |
| `shared-trivy` | `.hooks/trivy_audit_shared.sh` | MEDIUM + HIGH + CRITICAL |

---

### Phase 5 — Static analysis

File-size limits, configuration exhaustiveness, and pattern enforcement run together. Semgrep enforces no inline magic numbers/strings across **all** TypeScript files, including test files — test code is held to the same standard as production code. Backend rules additionally require `@Post()` handlers to declare `@HttpCode(HTTP_STATUS.CREATED)` and `@Controller()` to carry a version prefix (e.g. `"v1"`). The ts-rest ruleset enforces contract discipline in the backend: raw NestJS HTTP method decorators (`@Get`/`@Post` etc.) are forbidden in controllers — `@TsRestHandler` owns routing; `TsRestModule.register()` must explicitly set `validateRequestBody: true`, `validateRequestQuery: true`, and `validateResponses: true` (the last defaults to `false` — a silent security gap). `contract-completeness` cross-checks every route key in `shared/src/contracts/api.ts` against `@TsRestHandler` implementations in all controller files — no orphaned routes are allowed. Security rules ban Prisma raw SQL injection vectors and, in the frontend, dangerous Node.js built-ins (`node:net`, `node:os`, `node:dgram`, `node:worker_threads`). `eslint-promises` performs type-aware floating-promise detection that Biome cannot provide.

> **Tool requirements:** The six `semgrep-*` hooks need semgrep: `pip install semgrep`. `eslint-promises` uses ESLint installed via `bun install` — no separate setup required.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `max-lines-all` | `.hooks/max-lines_all.sh` | thresholds in script (≤ 400 prod/test/e2e, ≤ 200 shared) |
| `check-env-exhaustiveness` | `.hooks/check_env_exhaustiveness.sh` | — |
| `semgrep-backend` | `.hooks/semgrep_backend.sh` | `.semgrep/backend.yml`, `.semgrep/ts-rest.yml` |
| `semgrep-frontend` | `.hooks/semgrep_frontend.sh` | `.semgrep/frontend.yml`, `.semgrep/frontend-testid.yml` |
| `semgrep-e2e` | `.hooks/semgrep_e2e.sh` | `.semgrep/e2e.yml` |
| `semgrep-shared-arch` | `.hooks/semgrep_shared-arch.sh` | `.semgrep/shared-structure.yml`, `.semgrep/shared-consumers.yml` |
| `semgrep-security` | `.hooks/semgrep_security.sh` | `.semgrep/security.yml` |
| `semgrep-arch` | `.hooks/semgrep_arch.sh` | `.semgrep/arch.yml` |
| `contract-completeness` | `.hooks/check-contract-completeness.sh` | — |
| `eslint-promises` | `.hooks/eslint_promises.sh` | `eslint.promises.config.mjs` |
| `bypass-directives` | `.hooks/check-bypass-directives.sh` | — |
| `frontend-stylelint` | `.hooks/stylelint.sh` | `frontend/.stylelintrc.json` |

---

### Phase 6 — Type safety

TypeScript compiler and `type-coverage` run across all four packages; 100% means zero untyped nodes.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `type-check-all` | `.hooks/type_check_all.sh` | each package's `tsconfig.json` (extends `tsconfig.base.json`) |
| `backend-type-coverage` | `.hooks/type-coverage_backend.sh` | — |
| `frontend-type-coverage` | `.hooks/type-coverage_frontend.sh` | — |
| `e2e-type-coverage` | `.hooks/type-coverage_e2e.sh` | — |
| `shared-type-coverage` | `.hooks/type-coverage_shared.sh` | — |

---

### Phase 7 — Module architecture

dependency-cruiser enforces layer boundaries and blocks circular imports across all four workspaces. The backend config uses dep-cruiser's group-capture feature (`$1`) to enforce NestJS feature module encapsulation without enumerating feature names: any cross-feature import must go through the target feature's `index.ts` barrel — internal files are unreachable from outside the feature. This rule and the generic `prisma-no-feature-imports` rule apply automatically to every feature module added in the future. jscpd scans all source directories for duplicate code with zero tolerance; extract duplicated logic into a shared utility.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `frontend-depcruise` | `.hooks/depcruise.sh` | `frontend/.dependency-cruiser.cjs` |
| `backend-depcruise` | `.hooks/depcruise_backend.sh` | `backend/.dependency-cruiser.cjs` |
| `shared-depcruise` | `.hooks/depcruise_shared.sh` | `shared/.dependency-cruiser.cjs` |
| `e2e-depcruise` | `.hooks/depcruise_e2e.sh` | `e2e/.dependency-cruiser.cjs` |
| `jscpd-all` | `.hooks/jscpd_all.sh` | `.jscpdrc` |

---

### Phase 8 — Build

Production build must succeed cleanly for both packages. Running build before tests means RSC boundary errors and compile failures abort the pipeline before the expensive coverage run. The Prisma client generated here is reused by Phase 9 — no regeneration needed.

| Hook ID | Implementation |
|---------|---------------|
| `backend-build` | `.hooks/build_backend.sh` |
| `frontend-build` | `.hooks/build_frontend.sh` |

---

### Phase 9 — Tests

vitest runs with Istanbul coverage. `coverage.include` in each `vitest.config.ts` instruments every source file unconditionally, so untested files appear at 0% and are caught by the 90% threshold on lines, functions, and branches.

| Hook ID | Implementation |
|---------|---------------|
| `backend-tests` | `.hooks/test_backend.sh` |
| `frontend-tests` | `.hooks/test_frontend.sh` |
| `shared-tests` | `.hooks/test_shared.sh` |

---

### Phase 10 — E2E

Playwright (Chromium) runs against both servers, which are auto-started if not already running. After each test, `@axe-core/playwright` performs a full accessibility scan of the page and asserts zero violations — catching dynamic a11y issues that static Biome rules cannot detect.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `e2e-tests` | `.hooks/e2e_tests.sh` | `e2e/playwright.config.ts` |

---

## Developer commands

```bash
./setup.sh                                   # macOS: one-time setup (tools, env, db, hooks, initial commit)
./verify.sh                                  # re-verify environment at any time after setup
pre-commit run --all-files                   # run full hook pipeline manually
pre-commit run <hook-id>                     # run single hook by ID
bunx @biomejs/biome@2.4.12 check --write .  # auto-fix formatting + safe lint issues
```

---

## Common failures

| Failure | Fix |
|---------|-----|
| `biome-ignore lint:` (blanket) | Use `// biome-ignore lint/category/rule: reason` |
| `@ts-ignore` / `@ts-expect-error` found | Fix the type error directly; no TypeScript suppression directives are permitted |
| Coverage below 90% | Add tests until function and line coverage reach ≥ 90% |
| Knip unused export | Remove it or add it to the public API surface |
| jscpd duplication | Extract into a shared utility |
| `noMagicNumbers` / semgrep constants | Move to a `constants/` file — this applies to test files too; place test data in the package's `constants/` directory |
| `noExplicitAny` | Replace with a specific type or `unknown` |
| `noReExportAll` | Replace `export * from '…'` with named exports |
| `backend-no-dto-definitions` | Define in `shared/` and import from `@myprojectclone-typescript/shared` |
| `no-circular` (depcruise) | Restructure imports to break the cycle |
| `services-no-controllers` (depcruise) | Remove the controller import from the service |
| File exceeds line limit | Split into smaller modules |
| `no-floating-promises` | `await` the call, or prefix with `void` if intentionally fire-and-forget |
| `no-misused-promises` | Don't pass async callbacks to `forEach`/`map`; use `for...of` with `await` instead |
| `backend-prisma-raw-unsafe` | Replace `$queryRawUnsafe`/`$executeRawUnsafe` with the `Prisma.sql` tagged template |
| `backend-prisma-raw-plain-string` | Replace untagged template/string with `Prisma.sql`: `prisma.$queryRaw(Prisma.sql\`...\`)` |
| `check-env-exhaustiveness`: key in code but not in `.env.example` | Add the variable to `.env.example` with a placeholder value |
| `check-env-exhaustiveness`: key in `.env.example` but not consumed | Add it to `backend/src/env.ts` or `frontend/lib/env.ts`, or remove from `.env.example` |
| `backend-post-requires-http-code` | Add `@HttpCode(HTTP_STATUS.CREATED)` decorator to the `@Post()` handler |
| `backend-controller-requires-version` | Add version string (e.g. `"v1"`) to `@Controller()` — `@Controller("v1")` or `@Controller("v1/resource")` |
| `check-no-todos`: TODO/FIXME/HACK/XXX marker found | Remove the marker and open a tracked issue instead; do not leave stale comment debt in the codebase |
| `prisma-migrate-drift`: schema differs from migrations | Run `bunx prisma migrate dev --name <description>` to generate a migration, stage the new files, and re-commit |
| `contract-completeness`: unimplemented contract route | Add a `@TsRestHandler(contract.<router>.<route>)` handler in the appropriate controller for every route listed |
| `tsrest-module-requires-validateRequestBody` / `validateRequestQuery` / `validateResponses` | Add all three flags explicitly to `TsRestModule.register({..., validateRequestBody: true, validateRequestQuery: true, validateResponses: true})` — `validateResponses` defaults to `false` |
| a11y lint violation (`useAltText`, `useButtonType`, etc.) | Fix the inaccessible markup: add `alt` to images, `type` to buttons, keyboard handlers alongside click handlers |
| axe-core violation in e2e | The component passes static Biome checks but has a dynamic a11y issue; fix the underlying markup |
