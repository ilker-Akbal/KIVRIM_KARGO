"""Validate the paste-ready blocks in docs/MAGAZA_METINLERI.md using Python 3."""

import re
import sys
from pathlib import Path


COPY = Path(__file__).resolve().parents[1] / "docs" / "MAGAZA_METINLERI.md"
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


def check(markdown: str) -> list[str]:
    errors = []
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
    print("PASS: store text lengths and structure (TR, EN)")
