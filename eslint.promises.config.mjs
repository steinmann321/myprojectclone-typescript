// Minimal ESLint config for type-aware floating-promise detection.
// Biome handles all other linting; this file exists solely for the two
// rules that require TypeScript's type checker, which Biome cannot perform:
//   - no-floating-promises  — unhandled Promise return values
//   - no-misused-promises   — async callbacks passed where sync is expected
import tseslint from "typescript-eslint";

export default tseslint.config({
  files: ["backend/src/**/*.ts", "frontend/**/*.ts", "frontend/**/*.tsx"],
  languageOptions: {
    parser: tseslint.parser,
    parserOptions: {
      projectService: true,
      tsconfigRootDir: import.meta.dirname,
    },
  },
  plugins: {
    "@typescript-eslint": tseslint.plugin,
  },
  rules: {
    "@typescript-eslint/no-floating-promises": "error",
    "@typescript-eslint/no-misused-promises": "error",
  },
});
