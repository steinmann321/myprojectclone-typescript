import { defineConfig, devices } from "@playwright/test";

const CI_RETRY_COUNT = 2;
const SERVER_START_TIMEOUT_MS = 30_000;

/**
 * Playwright starts the backend and frontend automatically before the test
 * suite and tears them down when done — no need to run ./run.sh first.
 *
 * Run:  bun run --cwd e2e test
 */
export default defineConfig({
  testDir: "./tests",
  fullyParallel: true,
  retries: process.env.CI ? CI_RETRY_COUNT : 0,
  reporter: "html",
  use: {
    // BYPASS-JUSTIFICATION: baseURL is a Playwright config API property name; it cannot be renamed without breaking Playwright's config parsing — no camelCase alternative exists in the Playwright API.
    // biome-ignore lint/style/useNamingConvention: property name defined by Playwright's API
    baseURL: "http://localhost:3500",
    trace: "on-first-retry",
  },

  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],

  webServer: [
    {
      // Backend — NestJS on :3501
      command: "bun run --cwd ../backend start",
      url: "http://localhost:3501/api/v1/health",
      reuseExistingServer: !process.env.CI,
      timeout: SERVER_START_TIMEOUT_MS,
    },
    {
      // Frontend — Next.js dev server on :3500
      command: "bun run --cwd ../frontend next dev --port 3500",
      url: "http://localhost:3500",
      reuseExistingServer: !process.env.CI,
      timeout: SERVER_START_TIMEOUT_MS,
    },
  ],
});
