"""Seed only a NEW install on an explicitly selected, dedicated test device."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = "com.kivrimkargo.game"
APK = "android/KivrimKargo-debug.apk"
FIXTURES = {"107": "profile-v4-107.json", "161": "profile-v5-161.json"}


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--serial", required=True)
    parser.add_argument("--completed", choices=FIXTURES, required=True)
    parser.add_argument("--dedicated-test-device", action="store_true",
                        help="I have permission to install a new debug build on this test device.")
    options = parser.parse_args()
    require(options.dedicated_test_device, "No changes made. Confirm a dedicated test device.")
    require(re.fullmatch(r"[a-zA-Z0-9_.:-]+", options.serial), "Invalid adb serial")

    def adb(*args, data=None):
        result = subprocess.run(["adb", "-s", options.serial, *args], input=data, capture_output=True,
                                timeout=120)
        require(result.returncode == 0, f"ADB {args[0]} failed. No data removed.")
        return result.stdout.decode().strip()

    listing = (ROOT / "build/SHA256-0.7.0-rc1.txt").read_text(encoding="ascii").splitlines()
    apk = ROOT / "build" / APK
    sha = hashlib.sha256(apk.read_bytes()).hexdigest()
    require(sha + "  " + APK in listing, "RC1 APK digest mismatch")
    fixture = (ROOT / "tests/fixtures" / FIXTURES[options.completed]).read_bytes()
    require(json.loads(fixture)["completed"] == list(range(1, int(options.completed)+1)), "Unexpected fixture")
    require(adb("get-state") == "device", "No authorized device")
    # Include retained packages and data. Never overwrite an installed package.
    inventory = adb("shell", "pm", "list", "packages", "-u")
    require("package:android" in inventory.splitlines(), "Package inventory unavailable")
    require("package:" + PACKAGE not in inventory.splitlines(), "Existing game or data. Use another test device.")
    require("Success" in adb("install", "-t", "--no-streaming", str(apk)), "Clean install failed")
    path = adb("shell", "pm", "path", PACKAGE)
    require(re.fullmatch(r"package:/data/app/[\w./=+~-]+/base.apk", path), "Unexpected install path")
    require(adb("shell", "sha256sum", path[8:]).split()[0] == sha, "Installed APK mismatch")
    # No overwrite, no fixture stored in shared storage. Publish only a complete file.
    command = (f"run-as {PACKAGE} sh -c 'set -eC; mkdir -p files; cd files; "
               "test ! -e profile.json; test ! -e profile.json.bak; test ! -e profile.json.tmp; "
               "cat > session.fixture'")
    adb("shell", "-T", command, data=fixture)
    staged = adb("shell", "run-as", PACKAGE, "sha256sum", "files/session.fixture")
    require(staged.split()[0] == hashlib.sha256(fixture).hexdigest(), "Incomplete fixture")
    # Android may deny hard links in the app sandbox. Use a no-clobber rename.
    adb("shell", "run-as", PACKAGE, "mv", "-n", "files/session.fixture", "files/profile.json")
    check = adb("exec-out", "run-as", PACKAGE, "cat", "files/profile.json")
    require(json.loads(check) == json.loads(fixture), "Check failed. Use another test device.")
    print("Prepared one fresh test installation. Completed:", options.completed)


if __name__ == "__main__":
    main()
