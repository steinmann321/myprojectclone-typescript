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
