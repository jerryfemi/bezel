"""Renders every shot in shots.json to assets/home/<name>.webp (transparent).

Usage, from the repo root:
  python tool/render_shots/render.py
Needs: pip install playwright pillow, then: playwright install chromium
"""
import sys
import asyncio
import base64
import functools
import http.server
import json
import pathlib
import threading
import urllib.parse

from playwright.async_api import async_playwright

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets' / 'home'
if len(sys.argv) > 3: OUT = pathlib.Path(sys.argv[3])
SIZE = 900


def save(png, path):
    """Trims the empty margin and saves a WebP (keeps transparency)."""
    from io import BytesIO
    from PIL import Image
    im = Image.open(BytesIO(png))
    box = im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox()
    if box:
        pad = 20
        im = im.crop((max(0, box[0] - pad), max(0, box[1] - pad),
                      min(im.width, box[2] + pad), min(im.height, box[3] + pad)))
    im.thumbnail((900, 900))
    im.save(path, quality=88)


def serve():
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(ROOT))
    server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server


async def main(executable=None):
    shots = json.loads((ROOT / 'tool/render_shots' / (sys.argv[2] if len(sys.argv) > 2 else 'shots.json')).read_text())
    OUT.mkdir(parents=True, exist_ok=True)
    server = serve()
    port = server.server_address[1]
    async with async_playwright() as p:
        browser = await p.chromium.launch(
            executable_path=executable,
            args=['--no-sandbox', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'])
        page = await browser.new_page(viewport={'width': SIZE, 'height': SIZE}, device_scale_factor=2)
        page.on('console', lambda m: print('  page:', m.text))
        page.on('pageerror', lambda e: print('  error:', e))
        for shot in shots:
            params = urllib.parse.urlencode({k: v for k, v in shot.items() if k != 'name'})
            await page.goto(f'http://127.0.0.1:{port}/tool/render_shots/render.html?{params}')
            await page.wait_for_function('window.shot', timeout=30000)
            data = await page.evaluate('window.shot')
            save(base64.b64decode(data.split(',', 1)[1]), OUT / f"{shot['name']}.webp")
            print('rendered', shot['name'])
        await browser.close()
    server.shutdown()


if __name__ == '__main__':
    import sys
    asyncio.run(main(sys.argv[1] if len(sys.argv) > 1 else None))
