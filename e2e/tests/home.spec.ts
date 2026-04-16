import { expect, test } from "@playwright/test";

test.describe("Home page — user list", () => {
  test("renders seeded users from DB", async ({ page }) => {
    await page.goto("/");

    await expect(page.getByRole("heading", { name: "Users" })).toBeVisible();
    await expect(page.getByText("Alice", { exact: true })).toBeVisible();
    await expect(page.getByText("alice@example.com")).toBeVisible();
    await expect(page.getByText("Bob", { exact: true })).toBeVisible();
  });

  test("shows role badges", async ({ page }) => {
    await page.goto("/");
    await expect(page.getByText("admin")).toBeVisible();
    await expect(page.getByText("member")).toBeVisible();
  });

  test("nav links are present", async ({ page }) => {
    await page.goto("/");
    await expect(page.getByRole("link", { name: "Home" })).toBeVisible();
    await expect(page.getByRole("link", { name: "Health" })).toBeVisible();
  });
});
