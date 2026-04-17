import { ROUTES } from "../constants/routes";
import { expect, test } from "../fixtures";

const CHECKED_REGEX = /Checked:/;

test.describe("Health page — end-to-end DB fixture flow", () => {
  test.beforeEach(async ({ page }) => {
    await page.getByRole("link", { name: "Health" }).click();
  });

  test("displays status badge and fixture message", async ({ page }) => {
    await expect(page.getByRole("heading", { name: "System Health" })).toBeVisible();

    // Status badge from DB
    await expect(page.getByText("OK")).toBeVisible();

    // The exact message inserted by seed.ts and served through the API
    await expect(page.getByText("This message was inserted by the database fixture")).toBeVisible();
  });

  test("shows version and timestamp", async ({ page }) => {
    await expect(page.getByText("Version: 1.0.0")).toBeVisible();
    await expect(page.getByText(CHECKED_REGEX)).toBeVisible();
  });

  test("nav link goes back to home", async ({ page }) => {
    await page.getByRole("link", { name: "Home" }).click();
    await expect(page).toHaveURL(ROUTES.HOME);
  });
});
