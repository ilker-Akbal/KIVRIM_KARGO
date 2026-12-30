"""Local guard tests. Uses PyYAML, does not contact GitHub, Xcode or Apple."""
import os
import json
import plistlib
import tempfile
from pathlib import Path
import re
import unittest
import uuid
import zipfile
from unittest.mock import Mock, patch

import yaml

from ios_project import (ROOT, BUILD, GAME_VERSION, IOS_VERSION, bind_scheme, components, exported_project,
                         godot_version, identities, privacy_summary, product_sdk, simulator_settings, stage, validate)
from ios_simulator import CheckError, choose_device, install, run, screenshot_size, simulate, validate_marker
from ios_toolchain_tests import ToolchainTests
from ios_arm64 import combine


class Guards(unittest.TestCase):
    def test_slow_install_requires_matching_container(self):
        with tempfile.TemporaryDirectory() as tmp, patch("builtins.print"):
            root = Path(tmp)
            app, installed = root / "source", root / "installed"
            app.mkdir()
            installed.mkdir()
            (app / "KivrimKargo.pck").write_bytes(b"probe")
            for accepted, contents in ((False, b"game"), (True, b"probe")):
                (installed / "KivrimKargo.pck").write_bytes(contents)
                delays = [CheckError("simctl install timed out after 480s"), str(installed)]
                evidence = {}
                with patch("ios_simulator.simctl", side_effect=delays) as cli:
                    if accepted:
                        install(None, app, None, "probe_install", evidence)
                    else:
                        with self.assertRaisesRegex(CheckError, "PCK mismatch"):
                            install(None, app, None, "probe_install", evidence)
                    self.assertTrue(evidence["probe_install_timeout"])
                    self.assertEqual(cli.call_args_list[0].kwargs["timeout"], 480)
                    self.assertEqual(cli.call_count, 2)
            timeout = CheckError("simctl install timed out after 480s")
            absent = CheckError("simctl get_app_container failed (2) NSPOSIXErrorDomain, code=2")
            with patch("ios_simulator.simctl", side_effect=[timeout, absent, "", str(installed)]):
                install(None, app, None, "game_install", evidence)
                self.assertEqual(evidence["game_install_attempts"], 2)
            with patch("ios_simulator.simctl", side_effect=[timeout, absent] * 2) as cli:
                with self.assertRaisesRegex(CheckError, "NSPOSIXErrorDomain"):
                    install(None, app, None, "game_install", evidence)
                self.assertEqual(cli.call_count, 4)

    def test_arm64_assembly_is_limited_to_simulator_debug(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            (root / "bin").mkdir()
            archive, result = root / "input.zip", root / "output.zip"
            with zipfile.ZipFile(archive, "x") as z:
                for lib in ("libgodot", "libgodot_camera"):
                    (root / "bin" / f"{lib}.ios.template_debug.arm64.simulator.a").write_bytes(b"arm")
                    z.writestr(f"{lib}.ios.debug.xcframework/ios-arm64_x86_64-simulator/{lib}.a", b"intel")
                z.writestr("unchanged", b"original")

            def command(label, *cmd):
                if "-create" in cmd:
                    cmd[-1].write_bytes(cmd[3].read_bytes() + cmd[4].read_bytes())
                    return ""
                return {b"arm": "arm64", b"intel": "x86_64", b"intelarm": "arm64 x86_64"}[cmd[-1].read_bytes()]

            with patch("ios_arm64.run", side_effect=command), patch("builtins.print"):
                combine(root, archive, result)
                with self.assertRaises(FileExistsError):
                    combine(root, archive, result)
            with zipfile.ZipFile(result) as z:
                self.assertEqual([z.read(f) for f in z.namelist()], [b"intelarm", b"intelarm", b"original"])

    def test_link_failure_redaction(self):
        fake = Mock(returncode=65, stdout="", stderr="Undefined symbols for architecture arm64: private")
        with patch("ios_simulator.subprocess.run", return_value=fake), self.assertRaises(CheckError) as failure:
            run("Xcode simulator build", "not-executed")
        self.assertIn("architecture arm64", str(failure.exception))
        self.assertNotIn("private", str(failure.exception))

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

    def test_version_isolation(self):
        self.assertEqual((GAME_VERSION, IOS_VERSION, BUILD), ("0.7.0", "1.0.0", "7"))
        original = (ROOT / "project.godot").read_bytes()
        presets = (ROOT / "export_presets.cfg").read_bytes()
        self.assertIn(b'config/version="0.7.0"', original)
        self.assertEqual(presets.count(b'version/name="0.7.0"'), 2)
        self.assertEqual(presets.count(b'version/code=8'), 2)
        self.assertIn(b'application/file_version="0.7.0.0"', presets)
        for probe in (False, True):
            with tempfile.TemporaryDirectory() as tmp:
                path = Path(tmp)
                stage(path, "", "", probe)
                project = (path / "project.godot").read_text(encoding="utf-8")
                self.assertIn('config/version="1.0.0"', project)
                self.assertNotIn('config/version="0.7.0"', project)
                self.assertEqual('res://ios_smoke.tscn' in project, probe)
                self.assertEqual('res://scenes/main.tscn' in project, not probe)
                for name in ("ios_smoke.tscn", "ios_smoke.gd"):
                    self.assertEqual((path / name).is_file(), probe)
                self.assertFalse((path / "tools").exists())
                self.assertEqual(len(list((path / "data/levels").glob("*.json"))), 162)
                self.assertIn(b'application/short_version="1.0.0"', (path / "export_presets.cfg").read_bytes())
        self.assertEqual(original, (ROOT / "project.godot").read_bytes())
        self.assertEqual(presets, (ROOT / "export_presets.cfg").read_bytes())

    def test_no_identity_fallback(self):
        with patch.dict(os.environ, {}, clear=True), self.assertRaisesRegex(CheckError, "BLOCKED"):
            identities()

    def test_manual_only(self):
        workflow = yaml.safe_load((ROOT / ".github/workflows/ios-ci.yml").read_text(encoding="utf-8"))
        self.assertEqual(list(workflow["on"]), ["workflow_dispatch"])
        self.assertEqual(workflow["permissions"], {"contents": "read"})
        job = workflow["jobs"]["simulator"]
        self.assertEqual(job["runs-on"], "xcode-27")
        self.assertEqual(job["timeout-minutes"], 60)
        self.assertNotIn("env", job)
        actions = [s for s in job["steps"] if "uses" in s]
        self.assertEqual([s["uses"].split("@")[0] for s in actions],
                         ["actions/checkout", "actions/upload-artifact"])
        for step in actions:
            self.assertRegex(step["uses"], r"@[0-9a-f]{40}$")
        self.assertIs(actions[0]["with"]["persist-credentials"], False)
        self.assertEqual(actions[1]["with"]["path"], "build/ios/*/evidence/")
        self.assertEqual(actions[1]["with"]["if-no-files-found"], "error")
        self.assertEqual(actions[1]["with"]["name"], f"ios-{IOS_VERSION}-{BUILD}-" +
                         "${{ github.run_id }}-${{ github.run_attempt }}")
        for step in job["steps"]:
            if "ios_project.py" in step.get("run", ""):
                self.assertEqual(set(step["env"]), {"KK_APPLE_TEAM_ID", "KK_IOS_BUNDLE_ID"})
            else:
                self.assertNotIn("secrets.", str(step))
        steps = "\n".join(s.get("run", "") for s in job["steps"])
        self.assertEqual(len(re.findall("[a-f0-9]{64}  (?:engine.zip|export.tpz)", steps)), 2)
        self.assertIn("--build --simulate", steps)
        self.assertEqual(steps.count("shasum -a 256 -c -"), 4)
        self.assertLess(steps.rindex("shasum"), steps.index("tar -xf"))
        self.assertIn("ios_arm64.py", steps)
        self.assertLess(steps.index("export.tpz' | shasum"), steps.index("ditto"))

    def test_godot_version(self):
        official = "4.7.2.stable.official.ed1daf0bf"
        self.assertEqual(godot_version(official), official)
        for bad in ("4.7.2", "4.7.1.stable.official", "4.7.2.stable.custom_build", "4.7.20.stable"):
            with self.assertRaisesRegex(CheckError, "BLOCKED"):
                godot_version(bad)

    def test_privacy_inventory_does_not_export_local_paths(self):
        with tempfile.TemporaryDirectory() as tmp, patch("ios_project.run", return_value=(
                "/private/test:\n\t/usr/lib/libobjc.A.dylib (compatibility version 1.0.0)\n"
                "\t@rpath/NonSystem (compatibility version 1.0.0)")):
            result = components(Path(tmp), {}, None)
            self.assertEqual(result["system_libraries"], ["libobjc.A.dylib"])
            self.assertEqual(result["other_links"], 1)
            self.assertNotIn("private", str(result))
            for props in ({"NSMicrophoneUsageDescription": "description"},
                          {"NSAppTransportSecurity": {"NSAllowsArbitraryLoads": True}}):
                with self.assertRaisesRegex(CheckError, "permissions"):
                    components(Path(tmp), props, None)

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
                    "CODE_SIGNING_REQUIRED": "NO", "ARCHS": "arm64",
                    "MARKETING_VERSION": "1.0.0", "CURRENT_PROJECT_VERSION": "7",
                    "IPHONEOS_DEPLOYMENT_TARGET": "13.0", "SDK_NAME": "iphonesimulator27.2"}
        tools = {"iphonesimulator": "27.2"}
        row = {"target": "KivrimKargo", "buildSettings": settings}
        result = simulator_settings([row], team, bundle, tools)
        self.assertNotIn("DEVELOPMENT_TEAM", result)
        self.assertNotIn("PRODUCT_BUNDLE_IDENTIFIER", result)
        for key, wrong in (("DEVELOPMENT_TEAM", None), ("PRODUCT_BUNDLE_IDENTIFIER", None),
                           ("PLATFORM_NAME", "iphoneos"), ("CONFIGURATION", "Release"),
                           ("MARKETING_VERSION", "0.7.0"), ("CURRENT_PROJECT_VERSION", "8"),
                           ("SDK_NAME", "iphonesimulator26.4"), ("IPHONEOS_DEPLOYMENT_TARGET", "27.0"),
                           ("ARCHS", "x86_64"), ("CODE_SIGNING_ALLOWED", "YES")):
            with self.assertRaises(CheckError):
                simulator_settings([{**row, "buildSettings": {**settings, key: wrong}}], team, bundle, tools)
        with self.assertRaisesRegex(CheckError, "one resolved"):
            simulator_settings([row, row], team, bundle, tools)

    def test_built_product_sdk(self):
        tools = {"iphonesimulator": "27.2", "Xcode_build": "27B52"}
        settings = {"SDK_NAME": "iphonesimulator27.2", "IPHONEOS_DEPLOYMENT_TARGET": "13.0"}
        plist = {"DTSDKName": "iphonesimulator27.2", "DTXcodeBuild": "27B52", "MinimumOSVersion": "13.0"}
        commands = "Load command 7\n  cmd LC_BUILD_VERSION\n platform IOSSIMULATOR\n   minos 13.0\n sdk 27.2"
        self.assertEqual(product_sdk(plist, settings, tools, commands)["mach_o_sdk"], "27.2")
        for field, value in (("DTSDKName", "iphonesimulator26.3"), ("DTXcodeBuild", "other"),
                             ("MinimumOSVersion", "27.0")):
            with self.assertRaises(CheckError):
                product_sdk({**plist, field: value}, settings, tools, commands)
        for bad in ("", commands.replace("27.2", "26.3"), commands.replace("IOSSIMULATOR", "IOS")):
            with self.assertRaises(CheckError):
                product_sdk(plist, settings, tools, bad)

    def test_marker_verifies_label_and_renderer(self):
        board = {"engine": "4.7.2", "renderer": "gl_compatibility", "label": "en-xl-054", "language": "en",
                 "app_version": "1.0.0", "animations": False, "arch": "arm64",
                 "checks": 1, "earned": 1, "level": 54, "moves": 0, "text_size": 2, "contrast": True,
                 "safe_width": 720, "safe_height": 1280, "board_width": 600, "min_button": 90}
        validate_marker(board, "en-xl-054")
        for key, wrong in (("engine", "4.7.1"), ("renderer", "mobile"), ("language", "tr"),
                           ("app_version", "0.7.0"), ("animations", True), ("arch", "x86_64"),
                           ("level", 1), ("moves", 1), ("contrast", False), ("board_width", 900)):
            with self.assertRaises(CheckError):
                validate_marker({**board, key: wrong}, "en-xl-054")

    def test_isolation_after_first_model_fails(self):
        models = [{"name": "iPhone 16 Pro Max", "identifier": "phone"},
                  {"name": "iPad Pro 13-inch (M4)", "identifier": "tablet"}]
        inventory = {"devicetypes": models, "runtimes": [
            {"name": "iOS 27", "isAvailable": True, "version": "27.0", "identifier": "runtime"}]}
        first, second = str(uuid.uuid4()), str(uuid.uuid4())
        commands = [json.dumps(inventory), first, "", CheckError("cleanup"), second, "", ""]
        with tempfile.TemporaryDirectory() as tmp, patch("ios_simulator.simctl", side_effect=commands) as cli, \
                patch("ios_simulator.exercise", side_effect=[ValueError("private"), CheckError("second probe")]), \
                patch("builtins.print"):
            out = Path(tmp)
            with self.assertRaisesRegex(CheckError, "incomplete"):
                simulate(None, None, None, out, {"devices": {}})
            one = json.loads((out / "ipad/report.json").read_text())
            two = json.loads((out / "iphone/report.json").read_text())
            self.assertEqual(one["status"], "FAIL: ValueError")
            self.assertIn("cleanup", one)
            self.assertEqual(two["status"], "FAIL: second probe")
            deleted = [c.args[1] for c in cli.call_args_list if c.args[0] == "delete"]
            self.assertEqual(deleted, [first, second])

    def test_no_silent_device_substitution(self):
        inventory = {"devicetypes": [{"name": "iPhone 16", "identifier": "other"}],
                     "runtimes": [{"name": "iOS 27", "isAvailable": True, "version": "27.0"}]}
        for kind in ("iphone", "ipad"):
            with self.assertRaisesRegex(CheckError, "BLOCKED"):
                choose_device(inventory, kind)

    def test_inventory_filter(self):
        devices = [{"name": "iPhone 18 Pro Max", "identifier": "phone"},
                   {"name": "iPad Pro 13-inch (M5)", "identifier": "tablet"},
                   {"name": "iPhone 18 Pro", "identifier": "other"}]
        inventory = {"devicetypes": devices, "runtimes": [
            {"name": "iOS 27.2", "isAvailable": True, "version": "27.2",
             "supportedDeviceTypes": [devices[1]]},
            {"name": "iOS 27.0", "isAvailable": True, "version": "27.0"},
            {"name": "iOS 27.3", "isAvailable": False, "version": "27.3"}]}
        self.assertEqual(choose_device(inventory, "iphone"), (devices[0], inventory["runtimes"][1]))
        self.assertEqual(choose_device(inventory, "ipad"), (devices[1], inventory["runtimes"][0]))
        inventory["runtimes"] = [{"name": "iOS 26", "isAvailable": True, "version": "26.0"}]
        with self.assertRaisesRegex(CheckError, "BLOCKED"):
            choose_device(inventory, "iphone")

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
