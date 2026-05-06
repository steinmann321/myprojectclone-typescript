import swc from "unplugin-swc";
import { defineConfig } from "vitest/config";

export default defineConfig({
  plugins: [
    swc.vite({
      jsc: {
        parser: { syntax: "typescript", decorators: true },
        transform: { legacyDecorator: true, decoratorMetadata: true },
      },
    }),
  ],
  // unplugin-swc sets esbuild:false (old API); vitest 4.x uses oxc instead,
  // so we must disable oxc to prevent double-transformation of TypeScript files.
  oxc: false,
  // zod 3.25 uses a namespace re-export (`import * as z …; export { z }`) that
  // vitest's SSR module runner resolves as undefined on Linux/bun.
  // noExternal forces vite to inline-bundle zod so the export is correct.
  ssr: { noExternal: ["zod"] },
  test: {
    globals: false,
    environment: "node",
    include: ["src/**/*.spec.ts"],
    coverage: {
      provider: "v8",
      reporter: ["text", "lcov"],
      include: ["src/**/*.ts"],
      exclude: [
        "src/**/*.spec.ts",
        "src/main.ts",
        "src/env.ts",
        "src/constants/**",
        // AppModule is purely NestJS wiring (no business logic). Excluding it from
        // coverage avoids a Babel+decorators instrumentation bug in Istanbul without
        // lowering any thresholds for actual units.
        "src/app.module.ts",
      ],
      reportsDirectory: "coverage",
      thresholds: { perFile: true, lines: 90, functions: 90, branches: 90 },
    },
  },
});
