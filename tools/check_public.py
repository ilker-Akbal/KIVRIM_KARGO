"""Serve the static help pages on loopback and check them with headless Playwright."""

import argparse
import threading
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urljoin

from playwright.sync_api import sync_playwright


ROOT = Path(__file__).resolve().parents[1] / "public"
PAGES = [f"/{lang}/{kind}/" for lang in ("tr", "en") for kind in ("privacy", "support")]
SIZES = [(320, 568), (390, 844), (844, 390), (768, 1024), (1280, 900)]


class Handler(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


# These probes run through the testing API. Page scripts stay disabled.
LAYOUT = """
() => {
    const root = document.documentElement;
    const faults = [];
    if (root.scrollWidth > root.clientWidth) faults.push('horizontal scroll');
    const links = [...document.querySelectorAll('a:not(.skip)')];
    const boxes = links.map(a => a.getBoundingClientRect());
    for (const [i, r] of boxes.entries()) {
        if (r.height < 44 || r.width < 44 || r.left < 0 || r.right > root.clientWidth + 1)
            faults.push('target size: ' + links[i].textContent);
        for (const other of boxes.slice(0, i))
            if (other.left < r.right && other.right > r.left && other.top < r.bottom && other.bottom > r.top)
                faults.push('overlapping links: ' + links[i].textContent);
    }
    for (const el of document.querySelectorAll('p,li,h1,h2,nav,footer,header')) {
        if (el.scrollWidth > el.clientWidth + 1) faults.push('overflow: ' + el.tagName);
    }
    return faults;
}
"""

CONTRAST = r"""
() => {
    const light = rgb => rgb.match(/\d+/g).slice(0, 3).map(x => x / 255)
        .map(x => x <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4)
        .reduce((sum, value, i) => sum + value * [0.2126, 0.7152, 0.0722][i], 0);
    let result = 21;
    for (const node of document.querySelectorAll('body *')) {
        if (![...node.childNodes].some(n => n.nodeType === 3 && n.textContent.trim())) continue;
        let back = node;
        while (back.parentElement && getComputedStyle(back).backgroundColor === 'rgba(0, 0, 0, 0)')
            back = back.parentElement;
        const fg = light(getComputedStyle(node).color);
        const bg = light(getComputedStyle(back).backgroundColor);
        result = Math.min(result, (Math.max(fg, bg) + 0.05) / (Math.min(fg, bg) + 0.05));
    }
    return result;
}
"""


def check_page(page, base, path, keyboard):
    lang, kind = path.strip("/").split("/")
    opposite = "en" if lang == "tr" else "tr"
    neighbour = "privacy" if kind == "support" else "support"
    url = base + path
    response = page.goto(url)
    require(response.status == 200 and "text/html" in response.headers["content-type"], path)
    require(page.locator("html").get_attribute("lang") == lang, path + " language")
    require(page.title().endswith("KIVRIM KARGO"), path + " title")
    require(page.locator("meta[name=viewport]").count() == 1, path + " viewport")
    require(page.locator("script, iframe, form, object, [onclick], [onload]").count() == 0,
            path + " unexpected interactive content")
    require(page.locator("img").evaluate_all(
        "images => images.length && images.every(i => i.hasAttribute('alt') && i.naturalWidth > 0)"
    ), path + " image not loaded or missing alt")
    require(page.get_by_role("main").count() == 1 and page.get_by_role("heading", level=1).count() == 1,
            path + " main landmark and title")
    require(page.locator("nav:not([aria-label])").count() == 0, path + " unnamed navigation")
    require(page.locator("body").aria_snapshot().count("heading ") == 6, path + " heading tree")
    alt = page.locator("a[hreflang]")
    require(alt.get_attribute("lang") == alt.get_attribute("hreflang") == opposite and
            urljoin(url, alt.get_attribute("href")) == f"{base}/{opposite}/{kind}/index.html",
            path + " language switch")
    require(urljoin(url, page.locator("header a").first.get_attribute("href")) ==
            f"{base}/{lang}/{neighbour}/index.html", path + " related page")
    ids = page.locator("[id]").evaluate_all("nodes => nodes.map(n => n.id)")
    require(len(set(ids)) == len(ids), path + " duplicate anchors")
    links = page.locator("a").all()
    require(len(links) == page.get_by_role("link").count(), path + " inaccessible link")
    for anchor in links:
        href = anchor.get_attribute("href")
        require(href and anchor.inner_text().strip(), path + " unnamed link")
        if href.startswith("#"):
            require(href[1:] in ids, path + " bad fragment: " + href)
        else:
            dest = urljoin(url, href)
            require(dest in {base + p + "index.html" for p in PAGES} and page.request.get(dest).status == 200,
                    path + " broken link: " + href)
    contrast = page.evaluate(CONTRAST)
    require(contrast >= 4.5, f"{path} text contrast {contrast:.2f}")
    for width, height in SIZES:
        page.set_viewport_size({"width": width, "height": height})
        for scale in (100, 200):
            page.evaluate("s => document.documentElement.style.fontSize = s + '%'", scale)
            require(page.evaluate("parseFloat(getComputedStyle(document.documentElement).fontSize)") >= scale * .16,
                    path + " text resize")
            errors = page.evaluate(LAYOUT)
            require(not errors, f"{path} {width}x{height} {scale}%: {errors}")
    if keyboard:
        page.set_viewport_size({"width": 320, "height": 568})
        page.reload()
        for anchor in links:
            page.keyboard.press("Tab")
            require(anchor.evaluate("""a => a === document.activeElement &&
                getComputedStyle(a).outlineStyle === 'solid' && parseFloat(getComputedStyle(a).outlineWidth) >= 3"""),
                path + " missing or invisible tab focus: " + anchor.inner_text())
        page.reload()
        page.keyboard.press("Tab")
        page.keyboard.press("Enter")
        page.wait_for_url(url + "#content")
        require(page.locator("main").evaluate("m => m === document.activeElement"), path + " skip link")
    return len(links), contrast


def run(playwright, engine, base):
    browser = getattr(playwright, engine).launch(headless=True)
    try:
        context = browser.new_context(java_script_enabled=False, service_workers="block")
        errors = []

        def local_only(route):
            if route.request.url.startswith(base + "/"):
                route.continue_()
            else:
                errors.append("off-origin request")
                route.abort()

        context.route("**/*", local_only)
        page = context.new_page()
        page.set_default_timeout(5000)
        page.on("response", lambda resp: errors.append(resp.status) if resp.status >= 400 else None)
        page.on("requestfailed", lambda req: errors.append(req.failure))
        pages = [check_page(page, base, path, engine == "chromium") for path in PAGES]
        require(not errors and not context.cookies(), f"{engine}: failures {errors} or cookies")
        print(f"PASS {engine} {browser.version}: {len(pages)} pages, "
              f"{len(pages) * len(SIZES) * 2} layouts, {sum(n for n, _ in pages)} links, "
              f"minimum text contrast {min(c for _, c in pages):.2f}:1", flush=True)
    finally:
        browser.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--all", action="store_true", help="also run WebKit and Firefox")
    args = parser.parse_args()
    engines = ("chromium", "webkit", "firefox") if args.all else ("chromium",)
    with ThreadingHTTPServer(("127.0.0.1", 0), partial(Handler, directory=str(ROOT))) as server:
        worker = threading.Thread(target=server.serve_forever, daemon=True)
        worker.start()
        try:
            with sync_playwright() as automation:
                for name in engines:
                    run(automation, name, f"http://127.0.0.1:{server.server_port}")
        finally:
            server.shutdown()
            worker.join()
