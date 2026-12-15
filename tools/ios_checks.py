"""Local guard tests. Uses PyYAML, does not contact GitHub, Xcode or Apple."""
import os
import plistlib
import tempfile
from pathlib import Path
import re
import unittest
from unittest.mock import Mock, patch

import yaml

from ios_project import ROOT, identities, validate, privacy_summary
from ios_simulator import CheckError, choose_device, screenshot_size


class Guards(unittest.TestCase):
    def test_generated_privacy_manifest(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            # Godot omits the collection section when there are no declarations.
            manifest = {"NSPrivacyTracking": False,
                        "NSPrivacyAccessedAPITypes": []}
            path = root / "PrivacyInfo.xcprivacy"
            with self.assertRaisesRegex(CheckError, "Missing"):
                privacy_summary(root)
            path.write_bytes(plistlib.dumps(manifest))
            self.assertEqual(privacy_summary(root)["api_reasons"], {})
            for key, value in (("NSPrivacyTracking", True), ("NSPrivacyCollectedDataTypes", [{}]),
                               ("NSPrivacyAccessedAPITypes", [{}])):
                path.write_bytes(plistlib.dumps({**manifest, key: value}))
                with self.assertRaisesRegex(CheckError, "Review"):
                    privacy_summary(root)

    def test_preset(self):
        validate()

    def test_no_identity_fallback(self):
        with patch.dict(os.environ, {}, clear=True), self.assertRaisesRegex(CheckError, "BLOCKED"):
            identities()

    def test_manual_only(self):
        workflow = yaml.safe_load((ROOT / ".github/workflows/ios-ci.yml").read_text(encoding="utf-8"))
        self.assertEqual(list(workflow["on"]), ["workflow_dispatch"])
        self.assertEqual(workflow["permissions"], {"contents": "read"})
        job = workflow["jobs"]["simulator"]
        self.assertEqual(job["runs-on"], "macos-26")
        self.assertNotIn("env", job)
        actions = [s for s in job["steps"] if "uses" in s]
        self.assertEqual([s["uses"].split("@")[0] for s in actions],
                         ["actions/checkout", "actions/upload-artifact"])
        for step in actions:
            self.assertRegex(step["uses"], r"@[0-9a-f]{40}$")
        self.assertIs(actions[0]["with"]["persist-credentials"], False)
        self.assertEqual(actions[1]["with"]["path"], "build/ios/*/evidence/")
        steps = "\n".join(s.get("run", "") for s in job["steps"])
        self.assertEqual(len(re.findall("[a-f0-9]{64}  (?:engine.zip|export.tpz)", steps)), 2)
        self.assertIn("--build --simulate", steps)

    def test_no_silent_device_substitution(self):
        inventory = {"devicetypes": [{"name": "iPhone 16", "identifier": "other"}],
                     "runtimes": [{"name": "iOS 26", "isAvailable": True, "version": "26.0"}]}
        for kind in ("iphone", "ipad"):
            with self.assertRaisesRegex(CheckError, "BLOCKED"):
                choose_device(inventory, kind)

    def test_inventory_filter(self):
        devices = [{"name": "iPhone 16 Pro Max", "identifier": "phone"},
                   {"name": "iPad Pro 13-inch (M4)", "identifier": "tablet"}]
        inventory = {"devicetypes": devices, "runtimes": [
            {"name": "iOS 26.3", "isAvailable": True, "version": "26.3",
             "supportedDeviceTypes": [devices[1]]},
            {"name": "iOS 26.2", "isAvailable": True, "version": "26.2"},
            {"name": "iOS 27", "isAvailable": False, "version": "27.0"}]}
        self.assertEqual(choose_device(inventory, "iphone")[1]["version"], "26.2")
        self.assertEqual(choose_device(inventory, "ipad")[1]["version"], "26.3")

    def test_png_guard(self):
        icon = ROOT / "assets/brand/ios-1024.png"
        self.assertEqual(screenshot_size(icon), (1024, 1024))
        truncated = Mock(spec=Path)
        truncated.read_bytes.return_value = icon.read_bytes()[:-8]
        with self.assertRaises(CheckError):
            screenshot_size(truncated)
        alpha = ROOT / "assets/brand/foreground.png"
        with self.assertRaisesRegex(CheckError, "alpha"):
            screenshot_size(alpha)


if __name__ == "__main__":
    unittest.main()
