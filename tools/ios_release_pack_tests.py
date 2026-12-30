"""Local pack acceptance and rejection tests. No Apple tools, identity or network required."""
from pathlib import Path
import struct
import unittest
from unittest.mock import patch

from ios_release_pack import CheckError, _verify, verify_pack


ROOT = Path(__file__).resolve().parent.parent


def fixture():
    settings = {"application/config/name": "KIVRIM KARGO", "application/config/version": "1.0.0",
                "application/run/main_scene": "res://scenes/main.tscn"}
    project = struct.pack("<4sI", b"ECFG", len(settings))
    for name, value in settings.items():
        encoded = struct.pack("<II", 4, len(value)) + value.encode()
        project += struct.pack("<I", len(name)) + name.encode() + struct.pack("<I", len(encoded)) + encoded
    files = {"project.binary": project, ".godot/uid_cache.bin": b"ids",
             ".godot/global_script_class_cache.cfg": b"list=[]"}
    for path in (ROOT / "data/levels").glob("*.json"):
        files[path.relative_to(ROOT).as_posix()] = path.read_bytes()
    for name in ("LICENSE-Godot.txt", "OFL-Nunito.txt", "parcel.svg", "postal_sounds.res"):
        files["assets/" + name] = (ROOT / "assets" / name).read_bytes()

    def add(mapping, target, data):
        files[mapping] = f'[remap]\npath="res://{target}"\n'.encode()
        files[target] = data

    for asset, ext in (("parcel.svg", "ctex"), ("stencils.svg", "ctex"), ("Nunito.ttf", "fontdata")):
        add(f"assets/{asset}.import", f".godot/imported/{asset}-{'a' * 32}.{ext}", b"asset")
    for stem in ("main", "screen"):
        add(f"scenes/{stem}.tscn.remap", f".godot/exported/1/export-{'b' * 32}-{stem}.scn",
            f"res://scripts/{stem}.gd".encode())
    for path in (ROOT / "scripts").rglob("*.gd"):
        name = path.relative_to(ROOT).as_posix()
        add(name + ".remap", name + "c", b"GDSC")
    return files


class ReleasePackTests(unittest.TestCase):
    def test_normal_pack_only(self):
        files = fixture()
        self.assertEqual(_verify(files, ROOT)["levels"], 162)
        for extra in ("ios_smoke.tscn", "scenes/qa.tscn.remap", "tests/fixtures/profile-v5.json",
                      "config.mobileprovision", "tools/debug.gdc", "export_presets.cfg"):
            with self.subTest(extra=extra), self.assertRaisesRegex(CheckError, "PCK entry"):
                _verify({**files, extra: b"unexpected"}, ROOT)

    def test_changed_level_and_scene(self):
        files = fixture()
        with self.assertRaisesRegex(CheckError, "mismatch"):
            _verify({**files, "data/levels/162.json": b"{}"}, ROOT)
        with self.assertRaisesRegex(CheckError, "remap"):
            _verify({**files, "scenes/main.tscn.remap": b'path="res://ios_smoke.tscn"'}, ROOT)
        for before, after in ((b"main.tscn", b"test.tscn"), (b"1.0.0", b"0.7.0")):
            changed = files["project.binary"].replace(before, after)
            with self.assertRaisesRegex(CheckError, "Wrong packed application"):
                _verify({**files, "project.binary": changed}, ROOT)

    def test_parser_errors_never_contain_entry_names(self):
        with patch("ios_release_pack.unpack", side_effect=ValueError("private")), \
                self.assertRaises(CheckError) as failure:
            verify_pack(ROOT / "project.godot", ROOT)
        self.assertNotIn("private", str(failure.exception))


if __name__ == "__main__":
    unittest.main()
