"""Compare local Godot web exports using the same Chromium and canvas size.

Usage: python tools/measure_web_boot.py old_web_dir new_web_dir --runs 3
Requires Playwright for Python and Chromium. Does not modify either export.
"""

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import shutil
import statistics
import threading

from playwright.sync_api import sync_playwright


# Count base-level 2D allocations, including render targets. This is not a GPU
# memory gauge: omitted factors include format, lifetimes, layers and mipmaps.
PROBE = """
(() => {
    const proto = WebGL2RenderingContext.prototype;
    const stats = {firstDrawMs: 0, large: 0, textures: 0, pixels: 0};
    for (const name of ['drawElements', 'drawArrays']) {
        const draw = proto[name];
        proto[name] = function (...args) {
            if (!stats.firstDrawMs) stats.firstDrawMs = Math.round(performance.now());
            return draw.apply(this, args);
        };
    }
    for (const name of ['texImage2D', 'texStorage2D']) {
        const allocate = proto[name];
        proto[name] = function (...args) {
            const pixels = args[3] * args[4];
            if (pixels > 0 && (name === 'texStorage2D' || (args.length >= 9 && args[1] === 0))) {
                stats.textures++;
                stats.pixels += pixels;
                if (pixels >= 500000) stats.large++;
            }
            return allocate.apply(this, args);
        };
    }
    window.bootStats = () => ({...stats});
})();
"""


class QuietServer(SimpleHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass


def measure(chromium, executable, folder):
    handler = partial(QuietServer, directory=str(folder))
    with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            browser = chromium.launch(executable_path=executable, headless=True, args=[
                "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader",
                "--disable-dev-shm-usage",
            ])
            try:
                page = browser.new_page(viewport={"width": 960, "height": 540})
                errors = []
                page.on("pageerror", lambda error: errors.append(str(error)))
                page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
                page.add_init_script(PROBE)
                page.goto(f"http://127.0.0.1:{server.server_port}/")
                page.wait_for_selector("#status", state="detached", timeout=130000)
                result = page.evaluate("bootStats()")
                if errors or not result["firstDrawMs"]:
                    raise RuntimeError(errors or "No WebGL drawing calls")
                return result
            finally:
                browser.close()
        finally:
            server.shutdown()
            thread.join()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exports", type=Path, nargs="+")
    parser.add_argument("--runs", type=int, default=3)
    parser.add_argument("--chromium", default=shutil.which("chromium"))
    args = parser.parse_args()
    if args.runs < 1:
        parser.error("--runs must be positive")
    results = {p.resolve(): [] for p in args.exports}
    for folder in results:
        if not (folder / "index.html").is_file():
            parser.error(f"Missing index.html in {folder}")
    with sync_playwright() as playwright:
        for run in range(args.runs):
            for folder, rows in results.items():
                result = measure(playwright.chromium, args.chromium, folder)
                rows.append(result)
                print(json.dumps({"export": str(folder), "run": run + 1, **result}), flush=True)
    for folder, rows in results.items():
        medians = {key: statistics.median(r[key] for r in rows) for key in rows[0]}
        print(json.dumps({"export": str(folder), "medians": medians}))


if __name__ == "__main__":
    main()
