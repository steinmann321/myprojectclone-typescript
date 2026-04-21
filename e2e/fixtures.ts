import AxeBuilder from "@axe-core/playwright";
import { test as base, expect } from "@playwright/test";

export const test = base.extend({
  page: async ({ page, baseURL }, use) => {
    if (baseURL === undefined) {
      throw new Error("baseURL is not configured in Playwright config");
    }
    await page.goto(baseURL);
    await use(page);
    const accessibilityScanResults = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResults.violations).toEqual([]);
  },
});

export { expect };
