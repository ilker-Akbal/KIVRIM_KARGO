"""Check local publication inputs, optionally preview in browsers or package offline."""

import argparse
import hashlib
import io
import re
import threading
from functools import partial
from html.parser import HTMLParser
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urljoin, urlsplit
from xml.etree import ElementTree
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


ROOT = Path(__file__).resolve().parents[1] / "public"
PAGES = [f"/{lang}/{kind}/" for lang in ("tr", "en") for kind in ("privacy", "support")]
SIZES = [(320, 568), (390, 844), (844, 390), (768, 1024), (1280, 900)]
FILES = {"post.css", "parcel.svg", *(path[1:] + "index.html" for path in PAGES)}
POLICY = "default-src 'none'; style-src 'self'; img-src 'self'; base-uri 'none'; form-action 'none'"
HEADERS = {
    "Content-Security-Policy": POLICY + "; frame-ancestors 'none'; connect-src 'none'",
    "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "no-referrer",
    "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
}


class Handler(SimpleHTTPRequestHandler):
    def end_headers(self):
        for name, value in HEADERS.items():
            self.send_header(name, value)
        super().end_headers()

    def log_message(self, *args):
        pass


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def public_name(host):
    """A shape check only. No DNS, live mailbox or ownership verification."""
    host = host.lower()
    return (re.fullmatch(r"(?:[a-z0-9][a-z0-9-]*\.)+[a-z][a-z0-9-]+", host)
            and host.split(".")[-1] not in {"example", "invalid", "localhost", "local", "test"}
            and host not in {"example.org", "example.net", "example.com"})


def https_address(url):
    parts = urlsplit(url)
    return (parts.scheme == "https" and public_name(parts.netloc)
            and not parts.query and not parts.fragment and not re.search(r"[\s\\]", url))


class Markup(HTMLParser):
    """Small allowlist for these pages. Collect missing fields without logging contacts."""

    def __init__(self):
        super().__init__()
        self.tags = []
        self.text = []
        self.in_contact = False
        self.contact = []

    def handle_starttag(self, tag, attrs):
        allowed = ("html head meta title link body header footer img div main nav a time "
                   "section h1 h2 p ul ol li strong code address span").split()
        require(tag in allowed, "unexpected HTML element")
        values = dict(attrs)
        require(len(values) == len(attrs) and not any(
            key.startswith("on") or key in {"style", "ping", "srcset", "background", "target"}
            for key in values), "unexpected HTML attribute")
        if tag == "section":
            self.in_contact = values.get("id") == "contact"
        self.tags.append((tag, values, self.in_contact))

    def handle_endtag(self, tag):
        if tag == "section":
            self.in_contact = False

    def handle_data(self, data):
        self.text.append(data)
        if self.in_contact:
            self.contact.append(data)


def inspect_page(path, html):
    lang, kind = path.strip("/").split("/")
    other = "tr" if lang == "en" else "en"
    alt = f"../../{other}/{kind}/index.html"
    related = "../support/index.html" if kind == "privacy" else "../privacy/index.html"
    doc = Markup()
    doc.feed(html)
    doc.close()
    ids = [attrs["id"] for _, attrs, _ in doc.tags if "id" in attrs]
    require(len(set(ids)) == len(ids) and "contact" in ids, path + " anchors")
    publisher = canonical = ""
    channel = False
    targets = set()
    for tag, attrs, contact in doc.tags:
        href = attrs.get("href", "")
        if tag == "html":
            require(attrs.get("lang") == lang, path + " language")
            targets.add("lang")
        if "http-equiv" in attrs:
            require(attrs["http-equiv"] == "Content-Security-Policy" and attrs.get("content") == POLICY,
                    path + " unsafe policy or redirect")
            targets.add("policy")
        if tag == "meta" and attrs.get("name") == "author":
            publisher = attrs.get("content", "").strip()
        if "src" in attrs:
            require(tag == "img" and attrs["src"] == "../../parcel.svg", path + " image")
        if tag == "link":
            rel = attrs.get("rel")
            if rel == "canonical":
                require(https_address(href) and not canonical and
                        urlsplit(href).path.endswith((path, path + "index.html")), path + " canonical URL")
                canonical = href
            else:
                require(href and href == {"alternate": alt, "icon": "../../parcel.svg",
                                           "stylesheet": "../../post.css"}.get(rel), path + " resource link")
                if rel == "alternate":
                    require(attrs.get("hreflang") == other, path + " alternate language")
                targets.add(rel)
        if tag == "a":
            email = re.fullmatch(r"mailto:[\w.+-]+@([\w.-]+)", href)
            if contact and ((email and public_name(email[1])) or (kind == "privacy" and https_address(href))):
                channel = True
            elif href == alt:
                require(attrs.get("lang") == attrs.get("hreflang") == other, path + " switch")
                targets.add("switch")
            elif href == related:
                targets.add("related")
            else:
                require(href.startswith("#") and href[1:] in ids, path + " bad link or fragment")
    require(targets == {"lang", "policy", "alternate", "icon", "stylesheet", "switch", "related"},
            path + " missing resource or navigation")
    text = " ".join(doc.text)
    terms = (("profile.json.bak", "profile.json.tmp", "profile.json.bak.tmp",
              "Android kimli" if lang == "tr" else "Android ID")
             if kind == "privacy" else ("İpucu", "Geri al") if lang == "tr" else ("Hint", "Undo"))
    require(all(term in text for term in terms), path + " missing offline guidance")
    status = {
        "PUBLISHER": publisher and publisher in " ".join(doc.contact),
        "SUPPORT CONTACT" if kind == "support" else "PRIVACY CONTACT": channel,
        "PUBLIC URL": canonical,
        "DRAFT REMOVAL": not any(note in text for note in (
            "Yayın öncesi notu", "Destek kanalı henüz açık değil",
            "Before publication", "Support is not yet open")),
    }
    return [key for key, ok in status.items() if not ok], canonical


def preflight():
    """Read only the six approved static files. Never fetch public addresses."""
    allowed = FILES | {".gdignore"}
    entries = list(ROOT.rglob("*"))
    require(not ROOT.is_symlink() and all(not p.is_symlink() and p.resolve().is_relative_to(ROOT.resolve())
            for p in entries), "links outside static root")
    require({p.relative_to(ROOT).as_posix() for p in entries if p.is_file()} == allowed,
            "unexpected or missing file in public/")
    files = {name: (ROOT / name).read_bytes() for name in sorted(FILES)}
    icon = files["parcel.svg"].decode("utf-8").splitlines()
    require(icon == (ROOT.parent / "assets/parcel.svg").read_text(encoding="utf-8").splitlines(),
            "unexpected web icon")
    for part in ElementTree.fromstring(files["parcel.svg"]).iter():
        require(part.tag.split("}")[-1] in {"svg", "g", "path", "rect", "circle"} and not any(
            key.lower().startswith("on") or key.endswith("href") or "url(" in value.lower()
            for key, value in part.attrib.items()), "active or external web icon content")
    require(not re.search(rb"@import|url\s*\(|image-set\s*\(|https?://", files["post.css"], re.I),
            "external resource or import in stylesheet")
    missing = {}
    canonicals = []
    for path in PAGES:
        problems, url = inspect_page(path, files[path[1:] + "index.html"].decode("utf-8"))
        for field in problems:
            missing.setdefault(field, []).append(path)
        if url:
            canonicals.append(url)
    require(len(set(canonicals)) == len(canonicals), "duplicate canonical URL")
    print("PASS local static checks: 4 pages, 2 shared assets, language links and resources")
    for field, paths in missing.items():
        print(f"{field} BLOCKED: {', '.join(paths)}")
    print("Contact ownership and public HTTPS reachability NOT VERIFIED")
    return files, missing


def preview(files):
    """Build a deterministic local review copy, with optional static-host header rules."""
    rules = "/*\n" + "".join(f"  {key}: {value}\n" for key, value in HEADERS.items())
    content = {**files, "_headers": rules.encode("ascii")}
    data = io.BytesIO()
    with ZipFile(data, "w") as archive:
        for name, body in sorted(content.items()):
            archive.writestr(ZipInfo(name), body, compress_type=ZIP_DEFLATED)
    with ZipFile(data) as check:
        require(check.testzip() is None and set(check.namelist()) == FILES | {"_headers"}
                and all(check.read(n) == content[n] for n in content), "preview integrity")
    output = ROOT.parent / "build/web/KivrimKargo-0.7.0-rc2-PREVIEW-ONLY.zip"
    output.parent.mkdir(parents=True, exist_ok=True)
    if not output.exists():
        with output.open("xb") as target:
            target.write(data.getvalue())
    require(output.read_bytes() == data.getvalue(), "preview mismatch or different preview already exists")
    print(f"Local preview: {output.name}, SHA-256 {hashlib.sha256(data.getvalue()).hexdigest()}")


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
    require(all(response.headers.get(k.lower()) == v for k, v in HEADERS.items()), path + " headers")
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
        elif href.startswith("mailto:") or https_address(href):
            continue  # Validated by preflight. Never contact a remote server in a loopback test.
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
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--all", action="store_true", help="also run WebKit and Firefox")
    mode.add_argument("--static", action="store_true", help="offline checks only, no Playwright needed")
    mode.add_argument("--preview", action="store_true", help="build a local preview ZIP without publishing")
    mode.add_argument("--require-metadata", action="store_true", help="exit 2 for missing publication data")
    args = parser.parse_args()
    assets, blocked = preflight()
    if args.preview:
        preview(assets)
    if args.static or args.preview or args.require_metadata:
        raise SystemExit(2 if blocked and args.require_metadata else 0)
    from playwright.sync_api import sync_playwright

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
