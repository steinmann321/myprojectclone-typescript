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
    baseURL: "http://localhost:3500",
    trace: "on-first-retry",
  },

  projects: [
    { name: "chromium", use: { ...devices["Desktop Chrome"] } },
    { name: "firefox",  use: { ...devices["Desktop Firefox"] } },
  ],

  webServer: [
    {
      // Backend — Bun.serve on :3501
      command: "bun run ../backend/src/index.ts",
      url: "http://localhost:3501/api/health",
      reuseExistingServer: !process.env["CI"],
      timeout: 30_000,
    },
    {
      // Frontend — Next.js dev server on :3500
      command: "bun run --cwd ../frontend next dev --port 3500",
      url: "http://localhost:3500",
      reuseExistingServer: !process.env["CI"],
      timeout: 30_000,
    },
  ],
});
