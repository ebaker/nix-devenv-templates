from playwright.sync_api import sync_playwright


def main() -> None:
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(channel="chromium")
        page = browser.new_page()
        page.goto(
            "data:text/html,<title>Automation example</title><p>Browser is ready</p>"
        )
        print(page.title())
        browser.close()


if __name__ == "__main__":
    main()
