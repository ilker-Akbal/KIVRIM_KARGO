"""Local guard tests. Uses PyYAML, does not contact GitHub, Xcode or Apple."""
import os
import json
import plistlib
import tempfile
from pathlib import Path
import re
import unittest
import uuid
from unittest.mock import Mock, patch

import yaml

from ios_project import (ROOT, bind_scheme, exported_project, godot_version, identities, privacy_summary,
                         simulator_settings, toolchain, validate)
from ios_simulator import CheckError, choose_device, run, screenshot_size, simulate, validate_marker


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
        self.assertEqual(actions[1]["with"]["if-no-files-found"], "error")
        self.assertTrue(actions[1]["with"]["name"].startswith("ios-0.7.0-rc2-"))
        steps = "\n".join(s.get("run", "") for s in job["steps"])
        self.assertEqual(len(re.findall("[a-f0-9]{64}  (?:engine.zip|export.tpz)", steps)), 2)
        self.assertIn("--build --simulate", steps)
        self.assertEqual(steps.count("shasum -a 256 -c -"), 2)
        self.assertLess(steps.rindex("shasum"), steps.index("ditto"))

    def test_godot_version(self):
        official = "4.7.2.stable.official.ed1daf0bf"
        self.assertEqual(godot_version(official), official)
        for bad in ("4.7.2", "4.7.1.stable.official", "4.7.2.stable.custom_build", "4.7.20.stable"):
            with self.assertRaisesRegex(CheckError, "BLOCKED"):
                godot_version(bad)

    @patch("ios_project.platform.system", return_value="Darwin")
    @patch("ios_project.shutil.which", return_value=True)
    def test_sdk_version_gates(self, _which, _system):
        for i in range(3):
            versions = ["Xcode 26.2", "26.0", "26.1"]
            versions[i] = "25.9"
            with patch("ios_project.run", side_effect=versions), self.assertRaisesRegex(CheckError, "BLOCKED"):
                toolchain()

    def test_export_errors_even_when_cli_succeeds(self):
        for label, status, text in (("Godot import", 0, "SCRIPT ERROR: bad script"),
                                    ("Godot iOS export", 0, "\033[31mERROR:\033[0m rejected"),
                                    ("Godot iOS export", 0, "Export failed"),
                                    ("Godot iOS export", 1, "other failure"),
                                    ("Xcode simulator build", 0, "** BUILD FAILED **")):
            private = "internal command text"
            fake = Mock(returncode=status, stdout=private, stderr=text)
            with patch("ios_simulator.subprocess.run", return_value=fake), self.assertRaises(CheckError) as failure:
                run(label, "not-executed")
            self.assertNotIn(private, str(failure.exception))

    def test_missing_xcode_project_is_not_success(self):
        with tempfile.TemporaryDirectory() as tmp, self.assertRaisesRegex(CheckError, "Missing Xcode project"):
            exported_project(Path(tmp), {})

    def test_scheme_binding(self):
        # Project-internal references from the public 4.7.2 template, not Apple identities.
        target = "D0BCFE3318AEBDA2004A7AAE"
        stale = "A340BDFEBCA49239A941883D"
        pbx = f'''{target} /* KivrimKargo */ = {{
            isa = PBXNativeTarget;
            name = "KivrimKargo";
            productType = "com.apple.product-type.application";
        }};'''
        xml = f'''<Scheme><BuildAction>
            <BuildableReference BlueprintIdentifier="{stale}" BlueprintName="KivrimKargo"
              BuildableName="KivrimKargo.app" ReferencedContainer="container:KivrimKargo.xcodeproj" />
            </BuildAction></Scheme>'''.encode()
        repaired, count = bind_scheme(pbx, xml, "KivrimKargo")
        self.assertEqual(count, 1)
        self.assertIn(target.encode(), repaired)
        self.assertEqual(bind_scheme(pbx, repaired, "KivrimKargo"), (repaired, 0))
        for invalid in ("", pbx + "\n" + pbx, pbx + "\n" + stale):
            with self.assertRaises(CheckError):
                bind_scheme(invalid, xml, "KivrimKargo")
        with self.assertRaisesRegex(CheckError, "container"):
            bind_scheme(pbx, xml.replace(b".xcodeproj", b".xcworkspace"), "KivrimKargo")

    def test_resolved_simulator_target(self):
        team, bundle = object(), object()  # No identifiers, only equality semantics.
        settings = {"DEVELOPMENT_TEAM": team, "PRODUCT_BUNDLE_IDENTIFIER": bundle,
                    "PLATFORM_NAME": "iphonesimulator", "CONFIGURATION": "Debug",
                    "WRAPPER_EXTENSION": "app", "CODE_SIGNING_ALLOWED": "NO",
                    "CODE_SIGNING_REQUIRED": "NO", "ARCHS": "arm64"}
        row = {"target": "KivrimKargo", "buildSettings": settings}
        simulator_settings([row], team, bundle)
        for key, wrong in (("DEVELOPMENT_TEAM", None), ("PRODUCT_BUNDLE_IDENTIFIER", None),
                           ("PLATFORM_NAME", "iphoneos"), ("CONFIGURATION", "Release"),
                           ("ARCHS", "x86_64"), ("CODE_SIGNING_ALLOWED", "YES")):
            with self.assertRaises(CheckError):
                simulator_settings([{**row, "buildSettings": {**settings, key: wrong}}], team, bundle)
        with self.assertRaisesRegex(CheckError, "one resolved"):
            simulator_settings([row, row], team, bundle)

    def test_marker_verifies_label_and_renderer(self):
        board = {"engine": "4.7.2", "renderer": "gl_compatibility", "label": "en-xl-054", "language": "en",
                 "checks": 1, "earned": 1, "level": 54, "moves": 0, "text_size": 2, "contrast": True,
                 "safe_width": 720, "safe_height": 1280, "board_width": 600, "min_button": 90}
        validate_marker(board, "en-xl-054")
        for key, wrong in (("engine", "4.7.1"), ("renderer", "mobile"), ("language", "tr"),
                           ("level", 1), ("moves", 1), ("contrast", False), ("board_width", 900)):
            with self.assertRaises(CheckError):
                validate_marker({**board, key: wrong}, "en-xl-054")

    def test_isolation_after_first_model_fails(self):
        models = [{"name": "iPhone 16 Pro Max", "identifier": "phone"},
                  {"name": "iPad Pro 13-inch (M4)", "identifier": "tablet"}]
        inventory = {"devicetypes": models, "runtimes": [
            {"name": "iOS 26", "isAvailable": True, "version": "26.0", "identifier": "runtime"}]}
        first, second = str(uuid.uuid4()), str(uuid.uuid4())
        commands = [json.dumps(inventory), first, "", CheckError("cleanup"), second, "", ""]
        with tempfile.TemporaryDirectory() as tmp, patch("ios_simulator.simctl", side_effect=commands) as cli, \
                patch("ios_simulator.exercise", side_effect=[ValueError("private"), CheckError("second probe")]), \
                patch("builtins.print"):
            out = Path(tmp)
            with self.assertRaisesRegex(CheckError, "incomplete"):
                simulate(None, None, None, out, {"devices": {}})
            one = json.loads((out / "iphone/report.json").read_text())
            two = json.loads((out / "ipad/report.json").read_text())
            self.assertEqual(one["status"], "FAIL: ValueError")
            self.assertIn("cleanup", one)
            self.assertEqual(two["status"], "FAIL: second probe")
            deleted = [c.args[1] for c in cli.call_args_list if c.args[0] == "delete"]
            self.assertEqual(deleted, [first, second])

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
