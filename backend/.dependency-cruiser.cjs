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
      comment: "Prisma service is infrastructure; must not import feature modules.",
      from: { path: "^src/prisma/" },
      to: { path: "^src/(health|users|seed)/" },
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
