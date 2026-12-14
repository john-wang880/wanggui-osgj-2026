"""Compare local Godot web exports using the same Chromium and canvas size.

Usage: python tools/measure_web_boot.py old_web_dir new_web_dir --runs 3
Pass --fishing to time the rod at rest in "石阶垂钓".
Pass --street to measure the "钩住旧灯" chapter after warmup instead.
Pass --crossing to time a walk across the bridge in "放飞纸燕".
Pass --loft DIR to walk the dye loft and save proof frames in a new directory.
Check the frames for the right room and a moving player before comparing runs.
Pass --door to trace the lamp texture from the title to the first walk outside.
Add --compact to the walk to measure the optional 704 x 396 mode.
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
    const stats = {firstDrawMs: 0, large: 0, textures: 0, pixels: 0, lamp: 0};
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
                // Dimensions of the full-resolution lamp_float.png in this export.
                if (args[3] === 1815 && args[4] === 867) stats.lamp++;
                if (pixels >= 500000) stats.large++;
            }
            return allocate.apply(this, args);
        };
    }
    window.bootStats = () => ({...stats});
})();
"""


# Count calls between browser callbacks instead of forcing a GPU readback.
# A frame here means a requestAnimationFrame interval with at least one draw.
STREET_PROBE = """
(() => {
    let calls = 0;
    const proto = WebGL2RenderingContext.prototype;
    for (const name of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced']) {
        const draw = proto[name];
        proto[name] = function (...args) {
            calls++;
            return draw.apply(this, args);
        };
    }
    window.framesDrawn = [];
    function frame() {
        if (calls) window.framesDrawn.push([calls, performance.now()]);
        calls = 0;
        requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
})();
"""


def movement_summary(rows):
    if len(rows) < 3:
        raise RuntimeError("Too few rendered frames while walking")
    durations = [b[1] - a[1] for a, b in zip(rows, rows[1:])]
    return {
        "medianCalls": statistics.median(row[0] for row in rows),
        "medianIntervalMs": round(statistics.median(durations), 1),
        "p90IntervalMs": round(sorted(durations)[(9 * len(durations) - 1) // 10], 1),
        "fps": round(1000 * len(durations) / sum(durations), 1),
    }


COMPACT_PROBE = """
(() => {
    const proto = WebGL2RenderingContext.prototype;
    const viewport = proto.viewport;
    proto.viewport = function (x, y, width, height) {
        if (width === 704 && height === 396) window.sawSmallViewport = true;
        return viewport.call(this, x, y, width, height);
    };
})();
"""


def measure_crossing(page, compact=False):
    # This sample starts with A-Cheng holding a kite at the west rail.
    # Let the map settle before starting the eastward crossing.
    page.wait_for_timeout(1600)
    for key in ("s", "Enter", *("ArrowRight",) * 3, *("ArrowDown",) * 3, "Enter"):
        page.keyboard.press(key)
        page.wait_for_timeout(330)
    page.wait_for_timeout(1400)
    page.keyboard.press("Escape")
    page.wait_for_function("window.framesDrawn.length >= 36", timeout=60000)
    page.wait_for_timeout(1700)
    if compact:
        for key in ("Escape", "ArrowUp", "f", "Escape"):
            page.keyboard.press(key)
            page.wait_for_timeout(350)
        page.wait_for_function("window.sawSmallViewport === true", timeout=10000)
        page.wait_for_timeout(1200)
    return movement_summary(walk_frames(page, "ArrowRight", 1600))


def walk_frames(page, key, duration_ms):
    # Timestamp the input in the browser, so launching the driver or
    # reading back a screenshot cannot count as part of a frame.
    page.evaluate("""() => {
        window.startWalk = null;
        window.addEventListener('keydown', () => {
            window.startWalk = performance.now();
            window.framesDrawn = [];
        }, {capture: true, once: true});
    }""")
    page.keyboard.down(key)
    try:
        page.wait_for_function(
            "ms => startWalk !== null && performance.now() - startWalk >= ms",
            arg=duration_ms, timeout=25000)
    finally:
        page.keyboard.up(key)
    return page.evaluate(
        "ms => framesDrawn.filter(row => row[1] <= startWalk + ms)", duration_ms)


def measure_loft(page, proof):
    # Use the same route through the street, market, and front stairs in
    # every build. Take stills outside the timed window, including each
    # doorway so a slow load or an interrupted walk can be spotted.
    proof.mkdir()
    page.wait_for_function("framesDrawn.length >= 30", timeout=80000)
    page.keyboard.press("Enter")
    page.wait_for_timeout(1750)
    page.keyboard.press("g")
    page.wait_for_timeout(860)
    page.mouse.click(75, 340)
    page.wait_for_timeout(740)
    for name, travel_ms in (("home", 8000), ("street", 15600), ("market", 17500)):
        page.keyboard.press("o")
        page.wait_for_timeout(travel_ms)
        page.screenshot(path=proof / f"{name}.png")
        page.keyboard.press("e")
        page.wait_for_timeout(2900)
    page.screenshot(path=proof / "before.png")
    page.wait_for_timeout(850)
    # Exclude the initial turn, then sample before the window is reached.
    rows = walk_frames(page, "o", 2250)
    start = page.evaluate("startWalk")
    page.screenshot(path=proof / "after.png")
    moving = [[calls, t - start] for calls, t in rows if t >= start + 750]
    (proof / "walk.json").write_text(json.dumps(moving))
    return movement_summary(moving)


def measure_door(page):
    page.wait_for_function("window.framesDrawn.length >= 16", timeout=60000)
    title = page.evaluate("bootStats()")
    page.keyboard.press("Enter")
    # Give idle prefetch time for the street painting and the moving tray.
    page.wait_for_timeout(3100)
    home = page.evaluate("bootStats()")
    rows = walk_frames(page, "ArrowDown", 2900)
    result = movement_summary(rows)
    page.wait_for_timeout(850)
    street = page.evaluate("bootStats()")
    return {
        "firstDrawMs": title["firstDrawMs"],
        "titlePx": title["pixels"],
        "titleLamp": title["lamp"],
        "homeLamp": home["lamp"],
        "streetLamp": street["lamp"],
        "peakMs": round(max(b[1] - a[1] for a, b in zip(rows, rows[1:])), 1),
        **result,
    }


def measure_fishing(page):
    # Flip the fourth chapter and sit down. Wait for the water painting
    # before counting frames so entering the chapter is outside the sample.
    page.wait_for_timeout(1800)
    for key in ("s", "Enter", *("ArrowDown",) * 3, "f"):
        page.keyboard.press(key)
        page.wait_for_timeout(430)
    page.wait_for_timeout(800)
    page.keyboard.press("e")
    page.wait_for_timeout(2300)
    page.evaluate("window.framesDrawn = []")
    page.wait_for_function("window.framesDrawn.length >= 58", timeout=60000)
    return movement_summary(page.evaluate("window.framesDrawn.slice(8, 58)"))


def measure_street(page):
    page.wait_for_timeout(1600)
    for key in ("s", "Enter", "ArrowRight", "s", "s", "Enter"):
        page.keyboard.press(key)
        page.wait_for_timeout(285)
    page.wait_for_timeout(1500)
    page.evaluate("window.framesDrawn = []")
    page.wait_for_function("window.framesDrawn.length >= 56", timeout=60000)
    rows = page.evaluate("window.framesDrawn.slice(-26)")
    return movement_summary(rows)


class QuietServer(SimpleHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass


def measure(chromium, executable, folder, street=False, crossing=False, compact=False, door=False,
            fishing=False, loft=None):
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
                sampling = street or crossing or door or fishing or loft is not None
                if door:
                    page.add_init_script(PROBE + STREET_PROBE)
                else:
                    page.add_init_script(STREET_PROBE if sampling else PROBE)
                if compact:
                    page.add_init_script(COMPACT_PROBE)
                page.goto(f"http://127.0.0.1:{server.server_port}/")
                page.wait_for_selector("#status", state="detached", timeout=130000)
                if loft is not None:
                    result = measure_loft(page, loft)
                elif door:
                    result = measure_door(page)
                elif crossing:
                    result = measure_crossing(page, compact)
                elif fishing:
                    result = measure_fishing(page)
                elif street:
                    result = measure_street(page)
                else:
                    result = page.evaluate("bootStats()")
                if errors or not result["medianCalls" if sampling else "firstDrawMs"]:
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
    samples = parser.add_mutually_exclusive_group()
    samples.add_argument("--crossing", action="store_true", help="walk east with the kite")
    samples.add_argument("--fishing", action="store_true", help="sample WebGL at the rod")
    samples.add_argument("--street", action="store_true", help="sample WebGL at the west steps")
    samples.add_argument("--loft", type=Path, metavar="DIR", help="walk the dye loft and save proof frames")
    samples.add_argument("--door", action="store_true", help="start at home and walk outside")
    parser.add_argument("--compact", action="store_true", help="select 704 x 396 for --crossing")
    parser.add_argument("--chromium", default=shutil.which("chromium"))
    args = parser.parse_args()
    if args.compact and not args.crossing:
        parser.error("--compact requires --crossing")
    if args.runs < 1:
        parser.error("--runs must be positive")
    results = {p.resolve(): [] for p in args.exports}
    for folder in results:
        if not (folder / "index.html").is_file():
            parser.error(f"Missing index.html in {folder}")
    if args.loft is not None:
        if args.loft.exists():
            parser.error("--loft needs a new directory for proof frames")
        args.loft.mkdir(parents=True)
    with sync_playwright() as playwright:
        for run in range(args.runs):
            order = list(enumerate(results.items(), 1))
            if args.loft is not None and run % 2:
                order.reverse()
            for index, (folder, rows) in order:
                proof = None
                if args.loft is not None:
                    proof = args.loft / f"run-{run + 1}-export-{index}"
                    print(json.dumps({"export": str(folder), "proof": str(proof)}), flush=True)
                result = measure(playwright.chromium, args.chromium, folder, args.street,
                                 args.crossing, args.compact, args.door, args.fishing, proof)
                rows.append(result)
                print(json.dumps({"export": str(folder), "run": run + 1, **result}), flush=True)
    for folder, rows in results.items():
        medians = {key: statistics.median(r[key] for r in rows) for key in rows[0]}
        print(json.dumps({"export": str(folder), "medians": medians}))


if __name__ == "__main__":
    main()
