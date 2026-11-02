"""SVG -> PNG renderer (headless Chromium via Playwright). Transparent background."""
import base64
from playwright.sync_api import sync_playwright

class Renderer:
    def __init__(self):
        self._pw = sync_playwright().start()
        self._browser = self._pw.chromium.launch()
        self._page = self._browser.new_page()

    def render(self, svg: str, w: int, h: int, path: str):
        html = ('<html><head><style>html,body{margin:0;padding:0;background:transparent}'
                'svg{display:block}</style></head><body>' + svg + '</body></html>')
        self._page.set_viewport_size({"width": w, "height": h})
        self._page.set_content(html)
        self._page.screenshot(path=path, omit_background=True, clip={"x": 0, "y": 0, "width": w, "height": h})

    def close(self):
        self._browser.close()
        self._pw.stop()
