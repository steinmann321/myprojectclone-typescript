/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    // -----------------------------------------------------------------------
    // General rules
    // -----------------------------------------------------------------------
    {
      name: "no-circular",
      severity: "error",
      comment: "Circular imports are forbidden",
      from: {},
      to: {
        circular: true,
      },
    },
    {
      name: "not-to-test",
      severity: "error",
      comment: "Production code must not import test files",
      from: {
        pathNot: "\\.(spec|test)\\.[cm]?[jt]sx?$",
      },
      to: {
        path: "\\.(spec|test)\\.[cm]?[jt]sx?$",
      },
    },
    {
      name: "no-framework-imports",
      severity: "error",
      comment: "shared/ must not import framework packages (React, Next, NestJS, Fastify, node:*)",
      from: {
        path: "^src/",
      },
      to: {
        path: "^(react|next|@nestjs|fastify|node:)",
      },
    },

    // -----------------------------------------------------------------------
    // Layer DAG rules
    // -----------------------------------------------------------------------
    {
      name: "constants-no-siblings",
      severity: "error",
      comment: "constants/ must not import from any other shared layer",
      from: {
        path: "^src/constants/",
      },
      to: {
        path: "^src/(errors|utils|types|models|dtos|events)/",
      },
    },
    {
      name: "errors-layer-dag",
      severity: "error",
      comment: "errors/ may only import from constants/ (not utils/ types/ models/ dtos/ events/)",
      from: {
        path: "^src/errors/",
      },
      to: {
        path: "^src/(utils|types|models|dtos|events)/",
      },
    },
    {
      name: "utils-layer-dag",
      severity: "error",
      comment:
        "utils/ may only import from constants/ and errors/ (not types/ models/ dtos/ events/)",
      from: {
        path: "^src/utils/",
      },
      to: {
        path: "^src/(types|models|dtos|events)/",
      },
    },
    {
      name: "types-layer-dag",
      severity: "error",
      comment: "types/ may only import from constants/ errors/ utils/ (not models/ dtos/ events/)",
      from: {
        path: "^src/types/",
      },
      to: {
        path: "^src/(models|dtos|events)/",
      },
    },
    {
      name: "models-layer-dag",
      severity: "error",
      comment: "models/ may only import from constants/ errors/ utils/ types/ (not dtos/ events/)",
      from: {
        path: "^src/models/",
      },
      to: {
        path: "^src/(dtos|events)/",
      },
    },
    {
      name: "dtos-layer-dag",
      severity: "error",
      comment: "dtos/ may only import from constants/ errors/ types/ models/ (not utils/ events/)",
      from: {
        path: "^src/dtos/",
      },
      to: {
        path: "^src/(utils|events)/",
      },
    },
    {
      name: "events-layer-dag",
      severity: "error",
      comment: "events/ may only import from constants/ errors/ types/ models/ dtos/ (not utils/)",
      from: {
        path: "^src/events/",
      },
      to: {
        path: "^src/utils/",
      },
    },
    {
      name: "contracts-layer-dag",
      severity: "error",
      comment:
        "contracts/ may only import from models/ dtos/ types/ errors/ constants/ — not utils/ or events/",
      from: {
        path: "^src/contracts/",
      },
      to: {
        path: "^src/",
        pathNot: [
          "^src/contracts/",
          "^src/models/",
          "^src/dtos/",
          "^src/types/",
          "^src/errors/",
          "^src/constants/",
        ],
      },
    },
    {
      name: "no-import-from-contracts",
      severity: "error",
      comment:
        "Only src/index.ts may re-export from contracts/ — nothing else should import it directly",
      from: {
        path: "^src/",
        pathNot: ["^src/contracts/", "^src/index\\.ts$"],
      },
      to: {
        path: "^src/contracts/",
      },
    },
  ],

  options: {
    doNotFollow: {
      path: "node_modules",
    },
    tsPreCompilationDeps: true,
    enhancedResolveOptions: {
      exportsFields: ["exports"],
      conditionNames: ["import", "require", "node", "default"],
    },
    reporterOptions: {
      text: {
        highlightFocused: true,
      },
    },
  },
};
