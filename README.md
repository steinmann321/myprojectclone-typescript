# myproject

Bun monorepo: NestJS backend + Next.js frontend + Prisma (SQLite) + Zod schemas in shared/.

## Architecture

| Package | Description | Port |
|---------|-------------|------|
| `backend/` | NestJS + Fastify HTTP server, Prisma ORM (SQLite) | :3501 |
| `frontend/` | Next.js 15 App Router, Tailwind CSS | :3500 |
| `shared/` | `@myproject/shared` — Zod schemas + inferred TS types, no build step | — |
| `e2e/` | Playwright tests (Chromium), auto-starts both servers | — |

---

## Pre-commit hooks

Every `git commit` runs a 12-phase pipeline (`fail_fast: true`). Fix the code, not the threshold — no quality rule may be lowered to make a check pass.

| Phase | Name | Key threshold |
|-------|------|---------------|
| 1 | Syntax + secrets | — |
| 2 | Format + lint + a11y | complexity ≤ 10, lines/fn ≤ 60 |
| 3 | Dead code | — |
| 4 | Vulnerability scan | ≥ moderate (audit), HIGH + CRITICAL (trivy) |
| 5 | File size | ≤ 400 lines (shared ≤ 200) |
| 6 | Constants + security linting | — |
| 7 | Type safety | 100% type coverage |
| 8 | Architecture | no circular deps, layer rules |
| 9 | Duplication | 0% threshold |
| 10 | Build | must compile |
| 11 | Test coverage | ≥ 90% fn + line |
| 12 | E2E | all tests pass |

---

### Phase 1 — Syntax + secrets

Validates file syntax, blocks merge-conflict markers and direct commits to `main`, and scans for secrets.

> **Python requirements:** `check-yaml` needs PyYAML (`pip3 install pyyaml`). `check-toml` uses `tomllib` from the Python standard library, which requires **Python ≥ 3.11**. `check-case-conflict` and `gitleaks` require Python 3 and gitleaks to be installed (`brew install gitleaks`).

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `trailing-whitespace` | pre-commit/pre-commit-hooks v6.0.0 | — |
| `end-of-file-fixer` | pre-commit/pre-commit-hooks v6.0.0 | — |
| `check-json` | `.hooks/check_json.sh` | — |
| `check-yaml` | `.hooks/check_yaml.sh` | — |
| `check-toml` | `.hooks/check_toml.sh` | — |
| `check-merge-conflict` | `.hooks/check_merge_conflict.sh` | — |
| `check-case-conflict` | `.hooks/check_case_conflict.sh` | — |
| `no-commit-to-branch` | `.hooks/no_commit_to_branch.sh` | — |
| `gitleaks` | `.hooks/gitleaks.sh` | `.gitleaks.toml` |
| `check-env-exhaustiveness` | `.hooks/check_env_exhaustiveness.sh` | — |

---

### Phase 2 — Format + lint + a11y

Biome enforces formatting, a strict lint ruleset, and the full `a11y` recommended ruleset (`useAltText`, `useButtonType`, `noStaticElementInteractions`, `useKeyWithClickEvents`, and ~20 more) in a single pass across all workspaces. Prisma schema format is checked when `.prisma` files are staged.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `biome-check` | `.hooks/biome_check.sh` | `biome.json` |
| `prisma-format` | `.hooks/prisma_format.sh` | — |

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
| `backend-trivy` | `.hooks/trivy_audit_backend.sh` | HIGH + CRITICAL |
| `frontend-trivy` | `.hooks/trivy_audit_frontend.sh` | HIGH + CRITICAL |
| `e2e-trivy` | `.hooks/trivy_audit_e2e.sh` | HIGH + CRITICAL |
| `shared-trivy` | `.hooks/trivy_audit_shared.sh` | HIGH + CRITICAL |

---

### Phase 5 — File size

Enforces maximum line counts per source file to prevent monolithic modules.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `max-lines-all` | `.hooks/max-lines_all.sh` | thresholds in script |

Limits: ≤ 400 lines for backend/frontend/e2e, ≤ 200 for shared.

---

### Phase 6 — Constants + security linting

Semgrep enforces no inline magic numbers/strings and no forbidden patterns across **all** TypeScript files, including test files — test code is held to the same standard as production code. Backend rules additionally require `@Post()` handlers to declare `@HttpCode(HTTP_STATUS.CREATED)` and `@Controller()` to carry a version prefix (e.g. `"v1"`). Security rules ban Prisma raw SQL injection vectors and, in the frontend, dangerous Node.js built-ins (`node:net`, `node:os`, `node:dgram`, `node:worker_threads`). `eslint-promises` performs type-aware floating-promise detection that Biome cannot provide. Bypass directives (all packages), CSS, credentials, and Prisma schema are checked separately.

> **Tool requirements:** The five `semgrep-*` hooks need semgrep: `pip install semgrep`. `eslint-promises` uses ESLint installed via `bun install` — no separate setup required.
>
> **`e2e-credentials` behaviour:** `credentials-check.sh` runs `e2e/verify-credentials.cjs` when the file exists. If it is absent the hook exits 0 (skipped). Ensure `verify-credentials.cjs` is present to activate the check.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `semgrep-backend` | `.hooks/semgrep_backend.sh` | `.semgrep/backend.yml` |
| `semgrep-frontend` | `.hooks/semgrep_frontend.sh` | `.semgrep/frontend.yml`, `.semgrep/frontend-testid.yml` |
| `semgrep-e2e` | `.hooks/semgrep_e2e.sh` | `.semgrep/e2e.yml` |
| `semgrep-shared-arch` | `.hooks/semgrep_shared-arch.sh` | `.semgrep/shared-structure.yml`, `.semgrep/shared-consumers.yml` |
| `semgrep-security` | `.hooks/semgrep_security.sh` | `.semgrep/security.yml` |
| `eslint-promises` | `.hooks/eslint_promises.sh` | `eslint.promises.config.mjs` |
| `bypass-directives` | `.hooks/check-bypass-directives.sh` | — |
| `frontend-stylelint` | `.hooks/stylelint.sh` | `frontend/.stylelintrc.json` |
| `e2e-credentials` | `.hooks/credentials-check.sh` | `e2e/verify-credentials.cjs` |
| `prisma-validate` | `.hooks/prisma_validate.sh` | — |

---

### Phase 7 — Type safety

TypeScript compiler and `type-coverage` run across all four packages; 100% means zero untyped nodes.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `type-check-all` | `.hooks/type_check_all.sh` | each package's `tsconfig.json` (extends `tsconfig.base.json`) |
| `backend-type-coverage` | `.hooks/type-coverage_backend.sh` | — |
| `frontend-type-coverage` | `.hooks/type-coverage_frontend.sh` | — |
| `e2e-type-coverage` | `.hooks/type-coverage_e2e.sh` | — |
| `shared-type-coverage` | `.hooks/type-coverage_shared.sh` | — |

---

### Phase 8 — Architecture

dependency-cruiser enforces layer boundaries and blocks circular imports across all four workspaces.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `frontend-depcruise` | `.hooks/depcruise.sh` | `frontend/.dependency-cruiser.cjs` |
| `backend-depcruise` | `.hooks/depcruise_backend.sh` | `backend/.dependency-cruiser.cjs` |
| `shared-depcruise` | `.hooks/depcruise_shared.sh` | `shared/.dependency-cruiser.cjs` |
| `e2e-depcruise` | `.hooks/depcruise_e2e.sh` | `e2e/.dependency-cruiser.cjs` |

---

### Phase 9 — Duplication

jscpd scans all source directories with zero tolerance; extract duplicated logic into a shared utility.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `jscpd-all` | `.hooks/jscpd_all.sh` | `.jscpdrc` |

---

### Phase 10 — Build

Production build must succeed cleanly for both packages. Running build before tests means RSC boundary errors and compile failures abort the pipeline before the expensive coverage run.

| Hook ID | Implementation |
|---------|---------------|
| `backend-build` | `.hooks/build_backend.sh` |
| `frontend-build` | `.hooks/build_frontend.sh` |

---

### Phase 11 — Test coverage

Every non-excluded source file must appear in `lcov.info` **and** reach ≥ 90% function and line coverage. `shared-tests` gates `shared/utils` at 90% lines, functions, and branches.

| Hook ID | Implementation |
|---------|---------------|
| `backend-tests` | `.hooks/test_backend.sh` |
| `frontend-tests` | `.hooks/test_frontend.sh` |
| `shared-tests` | `.hooks/test_shared.sh` |

---

### Phase 12 — E2E

Playwright (Chromium) runs against both servers, which are auto-started if not already running. After each test, `@axe-core/playwright` performs a full accessibility scan of the page and asserts zero violations — catching dynamic a11y issues that static Biome rules cannot detect.

| Hook ID | Implementation | Config |
|---------|---------------|--------|
| `e2e-tests` | `.hooks/e2e_tests.sh` | `e2e/playwright.config.ts` |

---

## Developer commands

```bash
pre-commit install                            # install hooks after cloning
pre-commit run --all-files                   # run full pipeline
pre-commit run <hook-id>                     # run single hook by ID
bunx @biomejs/biome@2.4.12 check --write .  # auto-fix formatting + safe lint issues
```

---

## Common failures

| Failure | Fix |
|---------|-----|
| `biome-ignore lint:` (blanket) | Use `// biome-ignore lint/category/rule: reason` |
| `@ts-ignore` found | Replace with `// @ts-expect-error: <reason>` |
| File not in LCOV | Add a test that imports the file |
| Coverage below 90% | Add tests until function and line coverage reach ≥ 90% |
| Knip unused export | Remove it or add it to the public API surface |
| jscpd duplication | Extract into a shared utility |
| `noMagicNumbers` / semgrep constants | Move to a `constants/` file — this applies to test files too; place test data in the package's `constants/` directory |
| `noExplicitAny` | Replace with a specific type or `unknown` |
| `noReExportAll` | Replace `export * from '…'` with named exports |
| `backend-no-dto-definitions` | Define in `shared/` and import from `@myproject/shared` |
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
| a11y lint violation (`useAltText`, `useButtonType`, etc.) | Fix the inaccessible markup: add `alt` to images, `type` to buttons, keyboard handlers alongside click handlers |
| axe-core violation in e2e | The component passes static Biome checks but has a dynamic a11y issue; fix the underlying markup |
