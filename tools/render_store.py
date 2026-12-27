"""Render listing assets and local web icons from the app's own artwork.

Run: uv run --no-project --with playwright python tools/render_store.py store
Use --web to also refresh the 192 px and 512 px PNGs in the static website.
"""

import argparse
import base64
import pathlib
import shutil

from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parents[1]


def main():
    """Render the feature graphic and square launcher icons in Chromium."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=pathlib.Path)
    parser.add_argument("--web", action="store_true")
    args = parser.parse_args()
    args.output.mkdir(exist_ok=True, parents=True)
    with sync_playwright() as pw:
        browser = pw.chromium.launch(
            executable_path=shutil.which("google-chrome")
            or shutil.which("chromium")
        )
        page = browser.new_page(viewport={"width": 1024, "height": 500})
        page.goto((ROOT / "tools/store_art.html").as_uri())
        page.evaluate("document.fonts.ready.then(() => true)")
        if page.locator("#board b").count() != 81:
            raise SystemExit("Game failed to load.")
        page.screenshot(path=args.output / "feature-1024x500.png")
        for size in (192, 512):
            raw = page.evaluate("size => appIcon(size)", size)
            icon = base64.b64decode(raw.split(",")[1])
            if size == 512:
                (args.output / "icon-512.png").write_bytes(icon)
            if args.web:
                (ROOT / f"web/icon-{size}.png").write_bytes(icon)
        browser.close()


if __name__ == "__main__":
    main()
