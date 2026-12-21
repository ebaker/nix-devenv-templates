import { expect, test } from "@playwright/test";

test("can inspect a page without depending on an external site", async ({ page }) => {
  await page.setContent("<main><h1>Playwright is ready</h1></main>");
  await expect(page.getByRole("heading", { name: "Playwright is ready" })).toBeVisible();
});
