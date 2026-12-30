"""Validate Android listing inputs. --stage copies the phone set into build/play/."""
import argparse
from hashlib import sha256
from pathlib import Path
from shutil import copyfile

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
BRAND = ROOT / "assets/brand"
STORE = ROOT / "docs/magaza/android"
SCENES = ("home", "fold", "chain", "preview", "target", "routes",
          "station", "album", "plaques", "result")
PHONE = ("preview", "chain", "target", "fold", "routes", "station", "album", "result")


def stage_listing():
    dest = ROOT / "build/play/0.7.0-rc2"
    files = {Path("icon.png"): BRAND / "play-512.png", Path("feature.png"): STORE / "feature.png"}
    for lang in ("tr", "en"):
        for n, name in enumerate(PHONE, 1):
            src = STORE / lang / f"{SCENES.index(name)+1:02d}-{name}.png"
            files[Path(lang) / "phone" / f"{n:02d}-{name}.png"] = src
    if len(files) != 18 or len(set(files.values())) != 18:
        raise ValueError("Expected 16 unique shots, one icon and one feature graphic")
    unexpected = {p.relative_to(dest) for p in dest.rglob("*") if p.is_file()} - files.keys()
    if unexpected:
        raise ValueError("Unexpected files in the Play listing folder. Review before staging.")
    for rel, src in files.items():
        path = dest / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        if path.exists() and path.read_bytes() != src.read_bytes():
            raise ValueError(f"Refusing to overwrite modified image {rel}")
        if not path.exists():
            copyfile(src, path)
        if path.read_bytes() != src.read_bytes():
            raise ValueError(f"Staging verification failed for {rel}")
    print("PASS: TR + EN, 8 phone screenshots each, shared icon and graphic:", dest)


def check(path, size, mode="RGB"):
    with Image.open(path) as im:
        if im.format != "PNG" or im.size != size or im.mode != mode or im.is_animated:
            raise ValueError(f"{path.name}: {im.format} {im.size} {im.mode}")
        im.verify()
    with Image.open(path) as im:
        im.load()
        return im.copy()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage", action="store_true")
    args = parser.parse_args()
    images = set()
    for lang in ("tr", "en"):
        files = sorted((STORE / lang).glob("*.png"))
        expected = [f"{n:02d}-{name}.png" for n, name in enumerate(SCENES, 1)]
        if [path.name for path in files] != expected:
            raise ValueError(f"Unexpected {lang} screenshot inventory")
        for path in files:
            im = check(path, (1080, 1920))
            if im.getbbox() != (0, 0, *im.size) or max(im.size) > min(im.size)*2.3:
                raise ValueError(f"Check frame: {path.name}")
            if path.stat().st_size > 8 * 1024 * 1024:
                raise ValueError("Oversized frame")
            images.add(sha256(im.tobytes()).digest())
    if len(images) != 20:
        raise ValueError("Duplicate frames, check locale and scene")
    check(STORE / "feature.png", (1024, 500))
    play = BRAND / "play-512.png"
    check(play, (512, 512), "RGBA")
    if play.stat().st_size > 1024*1024:
        raise ValueError("Play icon exceeds 1 MiB")
    check(BRAND / "ios-1024.png", (1024, 1024))
    check(BRAND / "launcher.png", (192, 192))
    check(BRAND / "background.png", (432, 432))
    for name in ("foreground", "monochrome"):
        mark = check(BRAND / (name + ".png"), (432, 432), "RGBA")
        alpha = mark.getchannel("A")
        if alpha.getextrema() != (0, 255):
            raise ValueError(f"Invalid adaptive layer: {name}")
        # 108 dp canvas at 4x with a 66 dp safe circle. Allow only faint
        # antialiasing fringes. An opaque corner would fail even on a square icon.
        extent = max(((x - 215.5)**2 + (y - 215.5)**2)**.5
                     for x in range(432) for y in range(432) if alpha.getpixel((x, y)) > 12)
        if extent > 132:
            raise ValueError(f"Mark exceeds the adaptive icon safe area: {extent}")
        print(name, f"{extent:.2f} / 132 px")
    for size in (32, 48, 64):
        check(BRAND / f"small-{size}.png", (size, size))
    print("PASS: 20 distinct Android frames, 1 feature graphic, 9 icon sources")
    if args.stage:
        stage_listing()
    print("No iOS screenshots checked.")


if __name__ == "__main__":
    main()
