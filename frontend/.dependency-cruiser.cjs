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
      name: "lib-no-app-import",
      severity: "error",
      comment: "lib/ is a utility layer — it must not import from app/ or components/.",
      from: { path: "^lib/" },
      to: { path: "^(app|components)/" },
    },
    {
      name: "components-no-app-import",
      severity: "error",
      comment: "components/ must not import from app/ (app is the consumer, not a library).",
      from: { path: "^components/" },
      to: { path: "^app/" },
    },
    {
      name: "ts-rest-client-single-location",
      severity: "error",
      comment:
        "Only lib/api-client.ts may import @ts-rest/* — all other code must use the shared apiClient singleton.",
      from: {
        pathNot: ["^lib/api-client\\.ts$"],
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
