"""Check one full simulator evidence directory and create a private offline review page."""
import argparse
from base64 import b64encode
from hashlib import sha256
import json
import math
from pathlib import Path
import re

from PIL import Image

from ios_project import BUILD, IOS_VERSION
from ios_simulator import CheckError, DEVICES, LABELS, check, screenshot_size
from ios_toolchain import MIN_MAJOR, SDKS, VERSION

MODELS = {"iphone": "iPhone Pro Max", "ipad": "iPad Pro 13″"}
SOURCES = ("Simülatör", "Oyun içi")


def pairs(kind):
    yield "normal-app", [f"{kind}/native/normal-app.png"]
    for lang in ("tr", "en"):
        for label in LABELS:
            if label.startswith(lang + "-"):
                group = "accessibility" if "-xl-" in label else "candidates"
                yield label, [f"{kind}/native/{label}.png", f"{kind}/{group}/{label}.png"]


def check_reports(folder):
    report = json.loads((folder / "report.json").read_bytes())
    check((report["version"], report["build_number"]) == (IOS_VERSION, BUILD), "iOS sürümü veya yapı numarası")
    check(report["status"] == "PASS simulator checks" and report["build"] == "PASS unsigned simulator",
          "Tam simülatör testi başarıyla tamamlanmadı")
    for tool in ("Xcode", *SDKS):
        version = report["tools"][tool]
        check(re.fullmatch(VERSION, version) and int(version.split(".")[0]) >= MIN_MAJOR,
              f"{tool} sürümü geçersiz")
    for target in ("game", "probe"):
        build = report[target]
        check(all(build.get(k) == "PASS" for k in ("import", "project", "resolved_target"))
              and build.get("app") == "PASS unsigned simulator", f"{target} derlemesi eksik")
        sdk = report["tools"]["iphonesimulator"]
        check(build["product"]["mach_o_sdk"] == sdk
              and build["product"]["DTSDKName"] == build["settings"]["SDK_NAME"] == "iphonesimulator" + sdk
              and build["product"]["DTXcodeBuild"] == report["tools"]["Xcode_build"],
              f"{target} derlemesinde araç sürümleri uyuşmuyor")
    for kind in MODELS:
        item = json.loads((folder / kind / "report.json").read_bytes())
        check(item == report["devices"][kind], f"{kind} raporları farklı")
        check(item["status"] == "PASS simulator automation" and item["normal_app"] == "launched"
              and item["renderer"] == "gl_compatibility" and item["engine"] == "4.7.2"
              and item["app_version"] == IOS_VERSION and re.fullmatch(DEVICES[kind][0], item["model"])
              and re.fullmatch(VERSION, item["runtime"]) and int(item["runtime"].split(".")[0]) >= MIN_MAJOR
              and item["first_win"] == "PASS undo, hint and save"
              and item["arch"] == "arm64" and item["restart"] == "PASS"
              and item["relaunch"] == "PASS progress restored and 002 opened"
              and item["checks"] > 0 and "cleanup" not in item, f"{kind} senaryosu eksik")
        check(set(item["shots"]) == set(LABELS), f"{kind} çekim listesi farklı")
        for shot in item["shots"].values():
            check(all(math.isfinite(shot[k]) and shot[k] > 0 for k in
                      ("safe_width", "safe_height", "board_width", "min_button"))
                  and shot["board_width"] <= shot["safe_width"] + 1, f"{kind} yerleşimi geçersiz")


def inspect_frame(path, size, native, seen):
    width, height = screenshot_size(path, native)
    check((width, height) == size, f"Boyut {width}×{height}, beklenen {size[0]}×{size[1]}")
    with Image.open(path, formats=["PNG"]) as image:
        check(not image.is_animated, "Hareketli PNG")
        rgb = image.convert("RGB")
        if "A" in image.getbands():
            rgb.paste("black", mask=image.getchannel("A").point(lambda a: 255 - a))
    # A status bar or home indicator can make an otherwise empty screen look nonuniform.
    center = rgb.crop((0, height // 10, width, height - height // 10))
    sample = center.resize((64, 64), Image.Resampling.BOX)
    check(max(high for _, high in sample.getextrema()) > 12, "Siyah ekran")
    check(sample.getcolors(11) is None, "Boş veya çok az renkli ekran")
    digest = sha256(rgb.tobytes()).digest()
    previous = seen.setdefault((native, digest), path.name)
    check(previous == path.name, f"Tekrar eden kare · {previous}")


def audit(folder):
    """Only inspect the fixed evidence layout. Never follow a path supplied by SHA256SUMS."""
    images = [name for kind in MODELS for _, row in pairs(kind) for name in row]
    names = ["report.json", "iphone/report.json", "ipad/report.json", *images]
    check(len(set(images)) == len(images) == 74, "Çekim listesi değişti")
    check(folder.is_dir() and (folder / "report.json").is_file(), "Tam çalışmanın evidence klasörünü seçin")
    files = set()
    for path in folder.rglob("*"):
        check(not path.is_symlink() and path.resolve().is_relative_to(folder.resolve()), "Kanıtta bağlantı")
        if path.is_file():
            files.add(path.relative_to(folder).as_posix())
    issues = {}
    if files - set(names) - {"SHA256SUMS"}:
        issues["evidence"] = "Beklenmeyen ek dosya"
    sums = {}
    manifest = folder / "SHA256SUMS"
    if manifest.is_file() and manifest.stat().st_size < 65536:
        for line in manifest.read_bytes().splitlines():
            digest, _, name = line.partition(b"  ")
            name = name.decode("ascii", "replace")
            if name in sums or name not in names:
                issues["SHA256SUMS"] = "Çift veya beklenmeyen özet kaydı"
            sums[name] = digest
    else:
        issues["SHA256SUMS"] = "Özet listesi bulunamadı veya çok büyük"
    verified = {}
    seen = {kind: {} for kind in MODELS}
    for name in names:
        path = folder / name
        png = name.endswith(".png")
        if name not in files or path.stat().st_size > (48 if png else 2) * 1024**2:
            issues[name] = "Eksik veya çok büyük dosya"
            continue
        digest = sha256(path.read_bytes()).hexdigest()
        if sums.get(name) != digest.encode("ascii"):
            issues[name] = "SHA-256 eşleşmedi"
            continue
        if png:
            kind = name.split("/")[0]
            try:
                inspect_frame(path, DEVICES[kind][1], "/native/" in name, seen[kind])
            except CheckError as error:
                issues[name] = str(error)
            except (OSError, ValueError, SyntaxError):
                issues[name] = "PNG okunamadı"
            else:
                verified[name] = digest
    if not any(name.endswith(".json") for name in issues):
        try:
            check_reports(folder)
        except CheckError as error:
            issues["report.json"] = str(error)
        except (ValueError, TypeError, KeyError, AttributeError):
            issues["report.json"] = "Rapor biçimi geçersiz"
    return verified, issues


HEADER = """<!doctype html><html lang="tr"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; style-src 'unsafe-inline'">
<title>Kıvrım Kargo · iOS incelemesi</title>
<style>
body{margin:auto;padding:1rem;max-width:1180px;background:#fbf7ed;color:#112f3e;font:1rem/1.55 system-ui}
h1,h2,h3{line-height:1.2}h2{border-top:3px solid #116f70;padding-top:1rem;margin-top:3rem}
a{color:#085b60;margin-right:1rem}b{color:#9e311c}code{overflow-wrap:anywhere;font-size:.78rem}
section{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:.8rem}
details{background:white;padding:.8rem;border-radius:.6rem}summary{cursor:zoom-in}
img{display:block;max-height:76vh;max-width:100%;margin:.7rem auto}
details[open]{grid-column:1/-1;overflow:auto}details[open] img{max-width:none;max-height:none}
details[open] summary{cursor:zoom-out}@media(max-width:580px){section{display:block}details{margin:.5rem 0}}
</style>"""
GUIDE = """
<p>Görsel inceleme bekliyor. İlk açılışta ana menüyü, güvenli alanı, düğmeleri, metinleri,
ok ve yıldızları denetleyin. Gerçek boyutu görmek için görsele tıklayın.</p>"""


def render(folder, verified, issues):
    # Keep the HTML outside the hashed directory. No report text, external assets or scripts.
    with (folder.parent / "ios-review.html").open("x", encoding="utf-8") as page:
        page.write(HEADER + f"<h1>Kıvrım Kargo · iOS {IOS_VERSION} ({BUILD})</h1>" + GUIDE)
        page.write(f"<p>Otomatik denetim · {'FAIL' if issues else 'PASS'} · {len(verified)}/74 PNG</p>")
        for name, issue in issues.items():
            page.write(f"<p><b>{name} · {issue}</b></p>")
        for kind, title in MODELS.items():
            for lang in ("", "tr", "en"):
                page.write(f'<a href="#{kind}{lang}">{title} {lang.upper()}</a>')
        for kind, title in MODELS.items():
            w, h = DEVICES[kind][1]
            page.write(f'<h2 id="{kind}">{title} · {w}×{h}</h2>')
            for label, row in pairs(kind):
                lang = label[:2]
                if label in ("tr-001", "en-001"):
                    page.write(f'<h2 id="{kind}{lang}">{title} · {lang.upper()}</h2>')
                heading = "Normal oyun · İlk açılış" if label == "normal-app" else label.upper()
                if "-xl-" in label:
                    heading += " · En büyük metin, yüksek kontrast, hareket kapalı"
                page.write(f"<h3>{heading}</h3><section>")
                for source, name in zip(SOURCES, row):
                    if name in issues:
                        page.write(f"<b>{source} · {issues[name]}</b>")
                        continue
                    data = (folder / name).read_bytes()
                    check(sha256(data).hexdigest() == verified[name], "Denetimden sonra dosya değişti")
                    page.write(f'<details><summary>{source}<img alt="{title} · {heading} · {source}" '
                               f'loading="lazy" src="data:image/png;base64,{b64encode(data).decode()}">'
                               f'</summary><code>SHA-256 · {verified[name]}</code></details>')
                page.write("</section>")
        page.write("</html>")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("evidence", type=Path)
    folder = parser.parse_args().evidence.resolve()
    try:
        verified, issues = audit(folder)
        render(folder, verified, issues)
    except CheckError as error:
        raise SystemExit(f"FAIL · {error}") from None
    except FileExistsError:
        raise SystemExit("FAIL · ios-review.html zaten var, üzerine yazılmadı") from None
    except OSError:
        raise SystemExit("FAIL · Kanıt okunamadı veya sayfa yazılamadı") from None
    for name, issue in issues.items():
        print(f"FAIL · {name} · {issue}")
    print(f"{len(verified)}/74 PNG · ios-review.html · Görsel inceleme bekliyor")
    return int(bool(issues))


if __name__ == "__main__":
    raise SystemExit(main())
