import path from "node:path";
import { defineConfig } from "vitest/config";

export default defineConfig({
  resolve: {
    alias: {
      "@": path.resolve(import.meta.dirname, "."),
    },
  },
  test: {
    globals: false,
    environment: "node",
    include: ["lib/**/*.test.ts"],
    coverage: {
      provider: "istanbul",
      reporter: ["text", "lcov"],
      include: ["lib/**/*.ts"],
      exclude: ["lib/**/*.test.ts", "lib/env.ts"],
      reportsDirectory: "coverage",
      thresholds: { perFile: true, lines: 90, functions: 90, branches: 90 },
    },
  },
});
