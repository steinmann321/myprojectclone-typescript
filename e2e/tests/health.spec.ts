import { test, expect } from "@playwright/test";

test.describe("Health page — end-to-end DB fixture flow", () => {
  test("displays status badge and fixture message", async ({ page }) => {
    await page.goto("/health");

    await expect(page.getByRole("heading", { name: "System Health" })).toBeVisible();

    // Status badge from DB
    await expect(page.getByText("OK")).toBeVisible();

    // The exact message inserted by seed.ts and served through the API
    await expect(
      page.getByText("This message was inserted by the database fixture")
    ).toBeVisible();
  });

  test("shows version and timestamp", async ({ page }) => {
    await page.goto("/health");
    await expect(page.getByText("Version: 0.0.1")).toBeVisible();
    await expect(page.getByText(/Checked:/)).toBeVisible();
  });

  test("nav link goes back to home", async ({ page }) => {
    await page.goto("/health");
    await page.getByRole("link", { name: "Home" }).click();
    await expect(page).toHaveURL("/");
  });
});
