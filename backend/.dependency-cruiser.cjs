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
      from: { pathNot: ["\\.test\\."] },
      to: { path: ["\\.test\\."] },
    },
    {
      name: "infrastructure-no-routes",
      severity: "error",
      comment:
        "Infrastructure modules (db, env, constants) must not import from routes/ — they are foundational layers with no knowledge of the application layer above them.",
      from: { path: "^src/((db|env)\\.ts$|constants/)" },
      to: { path: "^src/routes/" },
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
