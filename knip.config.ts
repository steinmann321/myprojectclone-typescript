import type { KnipConfig } from "knip";

const config: KnipConfig = {
  workspaces: {
    "backend": {
      // entry: src/index.ts auto-detected; test files are explicit entries
      entry: ["src/**/*.test.ts"],
      project: ["src/**/*.ts"],
    },
    "frontend": {
      // Next.js plugin auto-detected via next.config.ts; handles App Router entries
      project: ["**/*.{ts,tsx}", "!.next/**"],
      // tailwindcss + tw-animate-css are CSS-only (not JS-imported);
      // shadcn is a CLI code-generator, not a runtime import
      ignoreDependencies: ["tailwindcss", "tw-animate-css", "shadcn"],
    },
    "shared": {
      // entry: src/index.ts auto-detected as package entry
      project: ["src/**/*.ts"],
    },
    "e2e": {
      // playwright.config.ts auto-detected by Playwright plugin;
      // spec files are explicit entries
      entry: ["tests/**/*.spec.ts"],
      project: ["**/*.ts"],
    },
  },
};

export default config;
