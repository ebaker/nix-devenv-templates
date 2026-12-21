import { chromium } from "playwright";

const browser = await chromium.launch({ channel: "chromium", headless: true });

try {
  const page = await browser.newPage();
  await page.setContent("<title>Playwright automation</title><p>Ready</p>");
  console.log(await page.title());
} finally {
  await browser.close();
}
