"""Offline gallery guards. Tiny synthetic fixtures are isolated from simulator evidence."""
import json
import os
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from PIL import Image

from ios_gallery import DEVICES, LABELS, MODELS, audit, pairs, render
from ios_simulator import write_report


class GalleryTests(unittest.TestCase):
    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.folder = Path(temp.name) / "fixture"
        self.enter_patch(patch.dict(os.environ, {"GITHUB_STEP_SUMMARY": ""}))
        self.enter_patch(patch.dict(DEVICES, {"iphone": (DEVICES["iphone"][0], (24, 48)),
                                             "ipad": (DEVICES["ipad"][0], (30, 40))}))
        build = dict.fromkeys(("import", "project", "resolved_target"), "PASS")
        build["app"] = "PASS unsigned simulator"
        tools = dict(Xcode="27.0", Xcode_build="27A266a", iphoneos="27.0", iphonesimulator="27.0")
        build["settings"] = {"SDK_NAME": "iphonesimulator27.0"}
        build["product"] = dict(mach_o_sdk="27.0", DTSDKName="iphonesimulator27.0", DTXcodeBuild="27A266a")
        self.report = dict(status="PASS simulator checks", build=build["app"], game=build, probe=build.copy(), tools=tools,
                           version="1.0.0", build_number="7", devices={})
        geometry = dict(safe_width=20, safe_height=30, board_width=15, min_button=4)
        for kind in MODELS:
            evidence = self.report["devices"][kind] = dict(
                status="PASS simulator automation", normal_app="launched", engine="4.7.2",
                app_version="1.0.0", runtime="27.0", arch="arm64", restart="PASS",
                model="iPhone 18 Pro Max" if kind == "iphone" else "iPad Pro 13-inch (M5)",
                renderer="gl_compatibility", checks=1, first_win="PASS undo, hint and save",
                relaunch="PASS progress restored and 002 opened", shots=dict.fromkeys(LABELS, geometry))
            for index, (_, names) in enumerate(pairs(kind)):
                # Corresponding native and game frames may have exactly the same pixels.
                image = Image.new("RGB", DEVICES[kind][1])
                image.putdata([(x * 8, y * 5, index) for y in range(image.height) for x in range(image.width)])
                for name in names:
                    path = self.folder / name
                    path.parent.mkdir(parents=True, exist_ok=True)
                    image.save(path)
            (self.folder / kind / "report.json").write_text(json.dumps(evidence))
        write_report(self.folder, self.report)

    def enter_patch(self, patcher):
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_review_pairs_and_no_overwrite(self):
        images, issues = audit(self.folder)
        self.assertEqual(issues, {})
        self.assertEqual(len(images), 74)
        render(self.folder, images, issues)
        page = (self.folder.parent / "ios-review.html").read_text(encoding="utf-8")
        self.assertEqual(page.count("data:image/png;base64,"), 74)
        self.assertIn("iPhone Pro Max · TR", page)
        self.assertIn("iPad Pro 13″ · EN", page)
        self.assertNotIn(str(self.folder), page)
        with self.assertRaises(FileExistsError):
            render(self.folder, images, issues)

    def test_malformed_and_missing_frames(self):
        normal = self.folder / "iphone/native/normal-app.png"
        Image.new("RGB", (24, 48), "black").save(normal)
        Image.new("RGB", (30, 40), "white").save(self.folder / "ipad/native/normal-app.png")
        (self.folder / "ipad/candidates/en-001.png").write_bytes(b"corrupt")
        (self.folder / "ipad/native/tr-006.png").unlink()
        Image.new("RGB", (30, 41)).save(self.folder / "ipad/native/tr-054.png")
        Image.new("RGBA", (30, 40)).save(self.folder / "ipad/accessibility/en-xl-054.png")
        write_report(self.folder, self.report)
        images, issues = audit(self.folder)
        self.assertEqual(len(images), 68)
        self.assertIn("Siyah", issues["iphone/native/normal-app.png"])
        self.assertIn("Boş", issues["ipad/native/normal-app.png"])
        self.assertIn("Boyut", issues["ipad/native/tr-054.png"])
        self.assertIn("Eksik", issues["ipad/native/tr-006.png"])
        self.assertIn("ipad/candidates/en-001.png", issues)
        self.assertIn("ipad/accessibility/en-xl-054.png", issues)
        render(self.folder, images, issues)

    def test_duplicate_pixels_with_different_encoding(self):
        source = self.folder / "iphone/candidates/tr-001.png"
        with Image.open(source) as frame:
            frame.save(source.with_name("en-001.png"), compress_level=0)
            frame.convert("RGBA").save(self.folder / "iphone/native/en-006.png")
        write_report(self.folder, self.report)
        _, issues = audit(self.folder)
        self.assertIn("Tekrar", issues["iphone/candidates/en-001.png"])
        self.assertIn("Tekrar", issues["iphone/native/en-006.png"])

    def test_integrity_and_unknown_files(self):
        name = "ipad/native/tr-153.png"
        (self.folder / name).write_bytes(b"changed")
        (self.folder / "private.txt").write_text("hidden")
        sums = self.folder / "SHA256SUMS"
        with sums.open("ab") as fp:
            fp.write(sums.read_bytes().splitlines()[0] + b"\n")
        images, issues = audit(self.folder)
        self.assertEqual(set(issues), {name, "SHA256SUMS", "evidence"})
        self.assertNotIn(name, images)
        render(self.folder, images, issues)
        self.assertNotIn("private.txt", (self.folder.parent / "ios-review.html").read_text(encoding="utf-8"))

    def test_no_preflight_or_mixed_reports(self):
        old_sdk = dict(self.report["tools"], iphonesimulator="26.5")
        for change in ({"version": "0.7.0"}, {"status": "Preflight only"}, {"game": {}}, {"probe": {}},
                       {"tools": old_sdk}):
            write_report(self.folder, {**self.report, **change})
            self.assertIn("report.json", audit(self.folder)[1])
        self.report["devices"]["iphone"]["normal_app"] = "NOT TESTED"
        write_report(self.folder, self.report)
        self.assertIn("raporları farklı", audit(self.folder)[1]["report.json"])


if __name__ == "__main__":
    unittest.main()
