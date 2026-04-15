import { defineConfig, devices } from "@playwright/test";

/**
 * Playwright starts the backend and frontend automatically before the test
 * suite and tears them down when done — no need to run ./run.sh first.
 *
 * Run:  bun run --cwd e2e test
 */
export default defineConfig({
  testDir: "./tests",
  fullyParallel: true,
  retries: process.env["CI"] ? 2 : 0,
  reporter: "html",
  use: {
    baseURL: "http://localhost:3000",
    trace: "on-first-retry",
  },

  projects: [
    { name: "chromium", use: { ...devices["Desktop Chrome"] } },
    { name: "firefox",  use: { ...devices["Desktop Firefox"] } },
  ],

  webServer: [
    {
      // Backend — Bun.serve on :3001
      command: "bun run ../backend/src/index.ts",
      url: "http://localhost:3001/api/health",
      reuseExistingServer: !process.env["CI"],
      timeout: 10_000,
    },
    {
      // Frontend — Next.js dev server on :3000
      command: "bun run --cwd ../frontend next dev",
      url: "http://localhost:3000",
      reuseExistingServer: !process.env["CI"],
      timeout: 30_000,
    },
  ],
});
