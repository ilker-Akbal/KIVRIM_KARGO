"""Validate the paste-ready blocks in docs/MAGAZA_METINLERI.md using Python 3."""

import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
COPY = ROOT / "docs" / "MAGAZA_METINLERI.md"
# Common limits use the stricter store. Support is copy for a web page.
FIELDS = {
    "1": ("name", 30),
    "2": ("subtitle", 30),
    "3": ("short", 80),
    "4": ("description", 4000),
    "5": ("promo", 170),
    "6": ("keywords", 100),
    "7": ("support", None),
    "8": ("notes", 500),
}
BLOCK = re.compile(r"^### (\d+) · [^\n]+\n\n```text\n(.*?)\n```$", re.M | re.S)
FEATURES = {
    # These short stems allow Turkish suffixes and common English inflections.
    "TR": ("162 farklı bulmaca", "18 posta rotası", "18 kart", "6 istasyon",
           "6 altın plaka", "ipucu", "ücretsiz", "geri al", "baştan başla",
           "internet bağlantısı veya hesap gerekmez", "türkçe", "ingilizce"),
    "EN": ("162 different puzzles", "18 mail routes", "18 illustrated cards", "6 stations",
           "6 gold plaques", "hints", "free", "undo", "restart", "offline", "turkish", "english"),
}


def check(markdown: str) -> list[str]:
    errors = []
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    name = re.search(r'^config/name="([^"]+)"$', project, re.M)
    version = re.search(r'^config/version="([^"]+)"$', project, re.M)
    if not name or not version or not markdown.partition("\n")[0].endswith(" · " + version[1]):
        errors.append("missing project metadata or outdated copy version")
    parts = re.split(r"^## (TR|EN) · [^\n]+$", markdown, flags=re.M)
    if sorted(parts[1::2]) != ["EN", "TR"]:
        return ["expected exactly one TR and one EN section"]
    for language, section in zip(parts[1::2], parts[2::2]):
        blocks = BLOCK.findall(section)
        if (sorted(n for n, _ in blocks) != sorted(FIELDS)
                or section.count("```") != 2 * len(FIELDS)):
            errors.append(f"{language}: expected one text block for each field 1-8")
            continue
        for number, value in blocks:
            key, limit = FIELDS[number]
            tag = f"{language}.{key}"
            length = len(value)
            unit = "chars"
            if not value.strip() or value != value.strip():
                errors.append(f"{tag}: empty or padded text")
            if key not in {"description", "support", "notes"} and "\n" in value:
                errors.append(f"{tag}: expected a single line")
            if key == "name" and length < 2:
                errors.append(f"{tag}: name must contain at least 2 characters")
            if key == "name" and name and value != name[1]:
                errors.append(f"{tag}: differs from project name")
            if key == "description":
                normalized = value.replace("İ", "i").casefold()
                for feature in FEATURES[language]:
                    if feature not in normalized:
                        errors.append(f"{tag}: review missing feature {feature!r}")
            if key == "keywords":
                # App Store Connect counts bytes, including separators.
                length = len(value.encode("utf-8"))
                unit = "UTF-8 bytes"
                terms = value.split(",")
                if any(t.strip() != t or len(t) < 3 for t in terms):
                    errors.append(f"{tag}: empty, short or padded keyword")
                if len({t.casefold() for t in terms}) != len(terms):
                    errors.append(f"{tag}: repeated keyword")
            if limit and length > limit:
                errors.append(f"{tag}: exceeds {limit} {unit} by {length - limit}")
            print(f"{tag:16} {length:4}/{limit or '-'} {unit}")
    return errors


if __name__ == "__main__":
    problems = check(COPY.read_text(encoding="utf-8"))
    if problems:
        sys.exit("\n".join(problems))
    print("PASS: 16 store texts (TR, EN), lengths, names and feature mentions")
    print("Public support and privacy URLs are outside this local check.")
