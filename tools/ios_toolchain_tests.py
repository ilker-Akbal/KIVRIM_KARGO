"""Simulated command output only. These tests never invoke Apple tools."""
import os
from pathlib import Path
import plistlib
import unittest
from unittest.mock import patch

from ios_simulator import CheckError
from ios_toolchain import _inventory, toolchain


class ToolchainTests(unittest.TestCase):
    def setUp(self):
        for guard in (patch.dict(os.environ, {"DEVELOPER_DIR": "original"}),
                      patch("ios_toolchain.platform.system", return_value="Darwin"),
                      patch("builtins.print")):
            guard.start()
            self.addCleanup(guard.stop)

    def test_sdk_version_gates(self):
        good = ["Xcode 27.2\nBuild version 27B52", "27.2", "27.2"]
        for position, value in [(0, "Xcode 26.4\nBuild version 17E100"),
                                (0, "Xcode 28 beta\nBuild version 28A1"),
                                (0, "Xcode 27.3 RC\nBuild version 27C47"),
                                (1, "26.9"), (2, "26.9"), (2, "27.3beta")]:
            versions = good.copy()
            versions[position] = value
            with self.subTest(position=position, value=value), \
                    patch("ios_toolchain._inventory", return_value=["candidate"]), \
                    patch("ios_toolchain.run", side_effect=versions), \
                    self.assertRaisesRegex(CheckError, "BLOCKED"):
                toolchain()
            self.assertEqual(os.environ["DEVELOPER_DIR"], "original")

    def test_rank_actual_versions_and_bind_both_sdks_to_one_install(self):
        versions = {"broken": [CheckError("Xcode unavailable")],
                    "new": ["Xcode 27.10\nBuild version 27H42a", "27.5", "27.5"],
                    "old": ["Xcode 27.2\nBuild version 27B52", "27.2", "27.2"],
                    "mixed": ["Xcode 28.0\nBuild version 28A42", "28.0", "26.0"]}

        def command(_label, *args):
            self.assertIn(args, [("xcodebuild", "-version"),
                                 ("xcrun", "--sdk", "iphoneos", "--show-sdk-version"),
                                 ("xcrun", "--sdk", "iphonesimulator", "--show-sdk-version")])
            value = versions[os.environ["DEVELOPER_DIR"]].pop(0)
            if isinstance(value, Exception):
                raise value
            return value

        with patch("ios_toolchain._inventory", return_value=list(versions)), \
                patch("ios_toolchain.run", side_effect=command):
            self.assertEqual(toolchain(), {"Xcode": "27.10", "Xcode_build": "27H42a",
                                          "iphoneos": "27.5", "iphonesimulator": "27.5"})
        self.assertEqual(os.environ["DEVELOPER_DIR"], "new")

    def test_skip_prerelease_aliases_and_duplicates(self):
        active = Path("Xcode.app/Contents/Developer")
        other = Path("Xcode_27.2.app/Contents/Developer")
        alias = Path("Xcode_27.3.app")
        apps = [alias, Path("Xcode-beta.app"), other.parent.parent, Path("Xcode.app")]
        info = plistlib.dumps({"CFBundleIdentifier": "com.apple.dt.Xcode"})

        def resolve(app, strict):
            return Path("Xcode_27.3_Release_Candidate.app") if app == alias else app

        with patch("ios_toolchain.run", return_value=str(active)) as command, \
                patch.object(Path, "glob", return_value=apps), \
                patch.object(Path, "resolve", resolve), \
                patch.object(Path, "read_bytes", return_value=info):
            self.assertEqual(list(_inventory(str(other))), [other, active])
        command.assert_called_once_with("Xcode selection", "xcode-select", "-p")

    def test_no_candidate_restores_unset_override(self):
        os.environ.pop("DEVELOPER_DIR")
        with patch("ios_toolchain._inventory", return_value=["candidate"]), \
                patch("ios_toolchain.run", side_effect=CheckError("Xcode unavailable")), \
                self.assertRaisesRegex(CheckError, "BLOCKED"):
            toolchain()
        self.assertNotIn("DEVELOPER_DIR", os.environ)


if __name__ == "__main__":
    unittest.main()
