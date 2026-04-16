#!/bin/bash
# Hook: Frontend dependency hygiene with depcheck
set -euo pipefail

cd frontend
bunx depcheck --ignores "@tailwindcss/postcss,autoprefixer,dependency-cruiser,depcheck,eslint,eslint-formatter-unix,jscpd,jsdom,knip,postcss,prettier,prettier-plugin-organize-imports,prettier-plugin-tailwindcss,tailwindcss,ts-unused-exports,type-coverage,typescript,jest,@jest/globals,@testing-library/react,@testing-library/jest-dom,@testing-library/user-event,@typescript-eslint/eslint-plugin,@typescript-eslint/parser,@types/node,@types/react,@types/react-dom,eslint-config-next,stylelint,stylelint-config-standard,vitest,@vitest/ui,@biomejs/biome,ultracite,lucide-react,shadcn,tw-animate-css,bun:test"
