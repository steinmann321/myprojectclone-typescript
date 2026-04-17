import { test as base } from "@playwright/test";

export const test = base.extend({
  page: async ({ page, baseURL }, use) => {
    if (baseURL === undefined) {
      throw new Error("baseURL is not configured in Playwright config");
    }
    await page.goto(baseURL);
    await use(page);
  },
});

export { expect } from "@playwright/test";
