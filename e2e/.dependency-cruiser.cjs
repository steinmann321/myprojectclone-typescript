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
        pathNot: ["^[^./]"], // exclude npm packages
      },
    },
    {
      name: "constants-no-tests",
      severity: "error",
      comment: "constants/ is a leaf layer — it must not import from tests/ or fixtures.",
      from: { path: "^constants/" },
      to: { path: "^(tests/|fixtures\\.)" },
    },
    {
      name: "fixtures-no-tests",
      severity: "error",
      comment:
        "fixtures are consumed by tests, not the other way around — fixtures must not import from test specs.",
      from: { path: "^fixtures\\." },
      to: { path: "^tests/" },
    },
  ],
  options: {
    doNotFollow: { path: "node_modules" },
    tsConfig: { fileName: "tsconfig.json" },
    reporterOptions: { text: { highlightFocused: true } },
  },
};
