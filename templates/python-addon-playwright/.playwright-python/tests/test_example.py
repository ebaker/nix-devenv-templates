from playwright.sync_api import Page


def test_can_inspect_a_local_page(page: Page) -> None:
    page.goto("data:text/html,<title>Template check</title><h1>Ready</h1>")

    assert page.title() == "Template check"
    assert page.get_by_role("heading", name="Ready").is_visible()
