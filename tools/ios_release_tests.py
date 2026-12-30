"""Offline device Release tests. No Apple account, Xcode, secrets or network required."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import Mock, patch

import yaml

from ios_project import APP_NAME, ROOT
from ios_release import app_files, build_command, device_settings, product_metadata, xcode_action
from ios_release_pack_tests import ReleasePackTests
from ios_simulator import CheckError


class DeviceReleaseTests(unittest.TestCase):
    def setUp(self):
        self.team = "DUMMY00000"
        self.bundle = "invalid.example.game"
        self.tools = {"Xcode": "27.2", "Xcode_build": "27B52", "iphoneos": "27.2"}
        self.commands = ("Load command 7\n      cmd LC_BUILD_VERSION\n  cmdsize 32\n"
                         " platform IOS\n    minos 15.0\n      sdk 27.2\n   ntools 1\n")
        self.props = {
            "CFBundleExecutable": APP_NAME, "CFBundleIdentifier": self.bundle,
            "CFBundleShortVersionString": "1.0.0", "CFBundleVersion": "7",
            "DTPlatformName": "iphoneos", "DTSDKName": "iphoneos27.2",
            "DTXcodeBuild": "27B52", "MinimumOSVersion": "15.0", "UIDeviceFamily": [1, 2],
            "UISupportedInterfaceOrientations": ["UIInterfaceOrientationPortrait"],
            "UISupportedInterfaceOrientations~ipad": ["UIInterfaceOrientationPortrait"],
        }

    def assert_redacted(self, result):
        self.assertNotIn(self.team, str(result))
        self.assertNotIn(self.bundle, str(result))

    def test_device_settings(self):
        settings = {
            "DEVELOPMENT_TEAM": self.team, "PRODUCT_BUNDLE_IDENTIFIER": self.bundle,
            "PLATFORM_NAME": "iphoneos", "CONFIGURATION": "Release", "WRAPPER_EXTENSION": "app",
            "ARCHS": "arm64", "SDK_NAME": "iphoneos27.2", "IPHONEOS_DEPLOYMENT_TARGET": "15.0",
            "CODE_SIGNING_ALLOWED": "NO", "CODE_SIGNING_REQUIRED": "NO",
            "MARKETING_VERSION": "1.0.0", "CURRENT_PROJECT_VERSION": "7",
            "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
        }
        row = {"target": APP_NAME, "buildSettings": settings}
        self.assert_redacted(device_settings([row], self.team, self.bundle, self.tools))
        for rows in ([], [row, row], [{**row, "target": "Other"}]):
            with self.assertRaises(CheckError):
                device_settings(rows, self.team, self.bundle, self.tools)
        for key, value in (("DEVELOPMENT_TEAM", "OTHER"), ("PRODUCT_BUNDLE_IDENTIFIER", "invalid.other"),
                           ("PLATFORM_NAME", "iphonesimulator"), ("CONFIGURATION", "Debug"),
                           ("ARCHS", "x86_64"), ("SDK_NAME", "iphoneos26.4"),
                           ("IPHONEOS_DEPLOYMENT_TARGET", "16.0"), ("CODE_SIGNING_ALLOWED", "YES"),
                           ("CODE_SIGNING_REQUIRED", "YES"), ("MARKETING_VERSION", "0.7.0"),
                           ("CURRENT_PROJECT_VERSION", "8")):
            altered = {**row, "buildSettings": {**settings, key: value}}
            with self.subTest(key=key), self.assertRaises(CheckError):
                device_settings([altered], self.team, self.bundle, self.tools)

    def test_device_plist(self):
        self.assert_redacted(product_metadata(self.props, self.bundle, self.tools, "arm64", self.commands))
        for key, value in (("CFBundleIdentifier", "invalid.other"), ("CFBundleVersion", "8"),
                           ("CFBundleExecutable", "Unrelated"),
                           ("CFBundleShortVersionString", "0.7.0"), ("DTPlatformName", "iphonesimulator"),
                           ("DTSDKName", "iphoneos26.4"), ("DTSDKName", "iphoneos27.1"),
                           ("DTXcodeBuild", "OTHER"), ("MinimumOSVersion", "16.0"),
                           ("UIDeviceFamily", [1]), ("UIDeviceFamily", [2]),
                           ("UISupportedInterfaceOrientations", []),
                           ("UISupportedInterfaceOrientations~ipad", [])):
            with self.subTest(key=key, value=value), self.assertRaises(CheckError):
                product_metadata({**self.props, key: value}, self.bundle, self.tools, "arm64", self.commands)

    def test_device_mach_o(self):
        for before, after in (("IOS", "IOSSIMULATOR"), ("IOS", "MACOS"), ("15.0", "16.0"),
                              ("27.2", "26.4"), ("27.2", "27.1"), ("LC_BUILD_VERSION", "OTHER")):
            with self.subTest(value=after), self.assertRaises(CheckError):
                product_metadata(self.props, self.bundle, self.tools, "arm64", self.commands.replace(before, after))
        for arch in ("x86_64", "arm64 x86_64"):
            with self.subTest(arch=arch), self.assertRaises(CheckError):
                product_metadata(self.props, self.bundle, self.tools, arch, self.commands)

    def test_sdk_26_rejected_even_when_all_sources_agree(self):
        tools = {**self.tools, "iphoneos": "26.4"}
        props = {**self.props, "DTSDKName": "iphoneos26.4"}
        with self.assertRaises(CheckError):
            product_metadata(props, self.bundle, tools, "arm64", self.commands.replace("27.2", "26.4"))
        for version in ("26.4", "27.3 beta", "27.3 RC"):
            with self.subTest(version=version), self.assertRaises(CheckError):
                product_metadata(self.props, self.bundle, {**self.tools, "Xcode": version}, "arm64", self.commands)

    def test_unsigned_release_command_and_diagnostic(self):
        cmd = build_command(Path("sample.xcodeproj"), Path("out"))
        for flag, expected in (("-scheme", APP_NAME), ("-configuration", "Release"),
                               ("-sdk", "iphoneos"), ("-destination", "generic/platform=iOS")):
            self.assertEqual(cmd[cmd.index(flag) + 1], expected)
        for flag in ("ARCHS=arm64", "CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO",
                     "CODE_SIGN_IDENTITY=", "PROVISIONING_PROFILE=", "PROVISIONING_PROFILE_SPECIFIER="):
            self.assertIn(flag, cmd)
        self.assertNotIn("-allowProvisioningUpdates", cmd)
        error = Mock(returncode=65, stdout=self.bundle, stderr="Undefined symbol: _main " + self.team)
        with patch("ios_release.subprocess.run", return_value=error), self.assertRaises(CheckError) as failure:
            xcode_action(cmd, "archive")
        self.assertIn("_main", str(failure.exception))
        self.assert_redacted(failure.exception)

    def test_files_outside_the_pack(self):
        with TemporaryDirectory() as tmp:
            app = Path(tmp)
            (app / (APP_NAME + ".pck")).touch()
            for filename in ("embedded.mobileprovision", "private.p12", "fixture.json", "ios_smoke.tscn",
                             "unrelated.pck", "export_presets.cfg", "tool.py", "project.godot"):
                with self.subTest(filename=filename):
                    (app / filename).touch()
                    with self.assertRaises(CheckError):
                        app_files(app)
                    (app / filename).unlink()

    def test_manual_device_workflow(self):
        workflow = yaml.safe_load((ROOT / ".github/workflows/ios-ci.yml").read_text(encoding="utf-8"))
        self.assertEqual(list(workflow["on"]), ["workflow_dispatch"])
        self.assertEqual(workflow["permissions"], {"contents": "read"})
        self.assertNotIn("env", workflow)
        jobs = workflow["jobs"]
        self.assertEqual(set(jobs), {"device", "simulator"})
        self.assertEqual(jobs["simulator"]["if"], "github.ref != 'refs/heads/ios/phase11-release'")
        job = jobs["device"]
        self.assertEqual(job["if"], "github.ref == 'refs/heads/ios/phase11-release'")
        self.assertEqual(job["runs-on"], "xcode-27")
        for option in ("env", "permissions", "strategy"):
            self.assertNotIn(option, job)
        actions = [step for step in job["steps"] if "uses" in step]
        self.assertEqual([step["uses"].split("@")[0] for step in actions],
                         ["actions/checkout", "actions/upload-artifact"])
        for step in actions:
            self.assertRegex(step["uses"], r"@[a-f0-9]{40}$")
        self.assertIs(actions[0]["with"]["persist-credentials"], False)
        upload = actions[1]["with"]
        self.assertEqual(upload["path"].splitlines(), ["build/ios-release/evidence/report.json",
                                                       "build/ios-release/evidence/SHA256SUMS"])
        self.assertEqual(upload["if-no-files-found"], "error")
        self.assertIs(upload["include-hidden-files"], False)
        commands = "\n".join(step.get("run", "") for step in job["steps"])
        self.assertNotIn("ios_arm64.py", commands)
        self.assertEqual(commands.count("ios_release.py"), 1)
        download = next(step for step in jobs["simulator"]["steps"] if "export.tpz" in step.get("run", ""))
        self.assertIn(download, job["steps"])
        for step in job["steps"]:
            if "ios_release.py" in step.get("run", ""):
                self.assertEqual(step["env"], {key: "${{ secrets." + key + " }}"
                                               for key in ("KK_APPLE_TEAM_ID", "KK_IOS_BUNDLE_ID")})
            else:
                self.assertNotIn("secrets.", str(step))


if __name__ == "__main__":
    unittest.main()
