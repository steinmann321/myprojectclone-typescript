import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    globals: false,
    environment: "node",
    include: ["src/utils/**/*.test.ts"],
    coverage: {
      provider: "istanbul",
      reporter: ["text", "lcov"],
      include: ["src/utils/**/*.ts"],
      exclude: ["src/utils/**/*.test.ts"],
      reportsDirectory: "coverage",
      thresholds: { perFile: true, lines: 90, functions: 90, branches: 90 },
    },
  },
});
