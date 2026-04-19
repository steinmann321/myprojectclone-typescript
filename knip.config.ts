import type { KnipConfig } from "knip";

const config: KnipConfig = {
  workspaces: {
    ".": {
      // eslint.promises.config.mjs is consumed by the CLI via --config, not module-imported
      entry: ["eslint.promises.config.mjs"],
      // semgrep test fixtures are standalone files exercised by direct CLI invocation
      ignore: [".semgrep/test-fixtures/**"],
    },
    backend: {
      // entry: src/main.ts auto-detected; spec files are explicit entries
      entry: ["src/**/*.spec.ts"],
      project: ["src/**/*.ts"],
      // @fastify/cors is used by app.enableCors() via @nestjs/platform-fastify — not imported directly
      ignoreDependencies: ["@fastify/cors"],
    },
    frontend: {
      // Next.js plugin auto-detected via next.config.ts; handles App Router entries
      project: ["**/*.{ts,tsx}", "!.next/**"],
      // tailwindcss + tw-animate-css are CSS-only (not JS-imported);
      // shadcn is a CLI code-generator, not a runtime import
      ignoreDependencies: ["tailwindcss", "tw-animate-css", "shadcn"],
    },
    shared: {
      // entry: src/index.ts auto-detected as package entry
      project: ["src/**/*.ts"],
    },
    e2e: {
      // playwright.config.ts auto-detected by Playwright plugin;
      // spec files are explicit entries
      entry: ["tests/**/*.spec.ts"],
      project: ["**/*.ts"],
    },
  },
};

export default config;
