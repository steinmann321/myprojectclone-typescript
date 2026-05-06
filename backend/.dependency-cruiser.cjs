/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    {
      name: "no-circular",
      severity: "error",
      comment: "Circular dependencies make code harder to understand and test.",
      from: {},
      to: { circular: true },
    },
    {
      name: "no-unresolvable",
      severity: "error",
      comment:
        "Local imports that cannot be resolved indicate broken references. npm package resolution is validated by TypeScript (Phase 7).",
      from: {},
      to: {
        couldNotResolve: true,
        pathNot: [
          "^[^./]", // exclude npm packages — starts without . or / means a package name
        ],
      },
    },
    {
      name: "not-to-test",
      severity: "error",
      comment: "Production code must not import test files.",
      from: { pathNot: ["\\.test\\.", "\\.spec\\."] },
      to: { path: ["\\.test\\.", "\\.spec\\."] },
    },
    {
      name: "services-no-controllers",
      severity: "error",
      comment: "Services must not import controllers — data flows upward only.",
      from: { path: "^src/.*\\.service\\.ts$" },
      to: { path: "^src/.*\\.controller\\.ts$" },
    },
    {
      name: "prisma-no-feature-imports",
      severity: "error",
      comment:
        "Prisma service is infrastructure; must not import any feature module. " +
        "Generic pattern — automatically enforced for all future feature modules without enumeration.",
      from: { path: "^src/prisma/" },
      // Match any subdirectory under src/ except prisma/ and constants/.
      // Root-level files (env.ts, main.ts, app.module.ts) have no trailing slash
      // so they are unaffected and may be imported freely.
      to: { path: "^src/(?!(prisma|constants)/)[^/]+/" },
    },
    {
      name: "no-cross-feature-internals",
      severity: "error",
      comment:
        "NestJS feature module encapsulation: cross-feature access must go through a " +
        "feature's public barrel (index.ts only). Uses dep-cruiser group capture ($1) so " +
        "the rule applies to every feature module automatically — no enumeration required.",
      from: {
        // Capture the feature folder name in $1 (e.g. 'users', 'health').
        // Infrastructure folders (prisma, constants) are excluded: they may be
        // imported by anyone and are not subject to barrel-only access.
        path: "^src/([^/]+)/",
        pathNot: "^src/(prisma|constants)/",
      },
      to: {
        // Target: any internal file of any non-infrastructure feature folder.
        // Root-level files (env.ts, main.ts) are excluded because [^/]+/ requires
        // a directory segment — they resolve as src/<file>.ts with no trailing slash.
        path: "^src/(?!(prisma|constants)/)[^/]+/.+",
        pathNot: [
          "^src/$1/", // same feature — always ok
          "/index\\.ts$", // public barrel of any feature — the only legal cross-feature entry point
        ],
      },
    },
    {
      name: "ts-rest-nest-controllers-only",
      severity: "error",
      comment:
        "@ts-rest/* imports are allowed only in controller files — services, modules, " +
        "and other files must not import ts-rest directly.",
      from: {
        path: "^src/",
        pathNot: ["\\.controller\\.ts$"],
      },
      to: {
        path: "^@ts-rest/",
      },
    },
  ],
  options: {
    doNotFollow: {
      path: "node_modules",
    },
    tsConfig: {
      fileName: "tsconfig.json",
    },
    reporterOptions: {
      text: {
        highlightFocused: true,
      },
    },
  },
};
