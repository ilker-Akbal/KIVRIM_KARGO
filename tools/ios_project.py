"""Check iOS input on any host, optionally export a local project and simulator build on macOS."""
import argparse
import configparser
import os
from pathlib import Path
import platform
import re
import shutil
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
PRESETS = ROOT / "export_presets.cfg"


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def validate():
    cfg = configparser.RawConfigParser(strict=True)
    cfg.read(PRESETS, encoding="utf-8")
    ios = next(key for key in cfg.sections() if cfg[key].get("platform") == '"iOS"')
    settings = cfg[ios + ".options"]
    expected = {"application/export_project_only": "true",
                "application/targeted_device_family": "2",
                "application/short_version": '"0.6.0"', "application/version": '"6"',
                "application/app_store_team_id": '""', "application/bundle_identifier": '""',
                "privacy/tracking_enabled": "false",
                "privacy/camera_usage_description": '""', "privacy/microphone_usage_description": '""',
                "privacy/photolibrary_usage_description": '""'}
    for key, value in expected.items():
        require(settings.get(key) == value, f"Check preset option {key}")
    for key in ["icons/icon_1024x1024", "icons/app_store_1024x1024"]:
        path = ROOT / settings[key].strip('"').removeprefix("res://")
        raw = path.read_bytes()
        require(raw[:8] == b"\x89PNG\r\n\x1a\n" and
                struct.unpack(">IIBB", raw[16:26]) == (1024, 1024, 8, 2), "Check opaque iOS icon")
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    for setting in ('window/handheld/orientation=1', 'config/version="0.6.0"',
                    'renderer/rendering_method.mobile="gl_compatibility"'):
        require(setting in project, "Missing " + setting)
    print("PASS local inputs: iPhone + iPad, portrait, Compatibility, 0.6.0 (6), opaque icon")


def output(*args):
    return subprocess.check_output(args, text=True, cwd=ROOT).strip()


def build():
    require(platform.system() == "Darwin", "iOS BUILD BLOCKED: macOS and Xcode required")
    team = os.environ.get("KK_APPLE_TEAM_ID", "")
    bundle = os.environ.get("KK_IOS_BUNDLE_ID", "")
    require(re.fullmatch("[A-Z0-9]{10}", team) and
            re.fullmatch(r"[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+", bundle),
            "iOS BUILD BLOCKED: verified KK_APPLE_TEAM_ID and KK_IOS_BUNDLE_ID required")
    godot = os.environ.get("GODOT", "godot")
    require(shutil.which(godot) and output(godot, "--version").startswith("4.7.2.stable"), "Use Godot 4.7.2")
    require(int(output("xcodebuild", "-version").split()[1].split(".")[0]) >= 26, "Xcode 26+ required")
    for sdk in ("iphoneos", "iphonesimulator"):
        require(int(output("xcrun", "--sdk", sdk, "--show-sdk-version").split(".")[0]) >= 26, "SDK 26+ required")
    work = ROOT / "build" / "ios"
    work.mkdir(parents=True, exist_ok=True)
    (work.parent / ".gdignore").touch()
    out = Path(tempfile.mkdtemp(dir=work, prefix="sim-"))
    subprocess.run([godot, "--headless", "--path", ROOT, "--import"], cwd=ROOT, check=True)
    source = PRESETS.read_bytes()
    patched = source
    for key, value in [("app_store_team_id", team), ("bundle_identifier", bundle)]:
        old = f'application/{key}=""'.encode()
        require(patched.count(old) == 1, "Ambiguous preset")
        patched = patched.replace(old, f'application/{key}="{value}"'.encode())
    try:
        PRESETS.write_bytes(patched)
        subprocess.run([godot, "--headless", "--path", ROOT, "--export-debug", "iOS",
                        out / "KivrimKargo.ipa"], cwd=ROOT, check=True)
    finally:
        require(PRESETS.read_bytes() == patched, "Preset changed during export. Inspect the local file before staging.")
        PRESETS.write_bytes(source)
    project = out / "KivrimKargo.xcodeproj"
    require(project.is_dir(), "Missing Xcode project")
    subprocess.run(["xcodebuild", "-project", project, "-scheme", "KivrimKargo",
                    "-configuration", "Debug", "-destination", "generic/platform=iOS Simulator",
                    "-sdk", "iphonesimulator", "-derivedDataPath", out / "DerivedData",
                    "CODE_SIGNING_ALLOWED=NO", "build"], cwd=out, check=True)
    apps = list(out.glob("DerivedData/Build/Products/Debug-iphonesimulator/*.app"))
    require(len(apps) == 1, "Missing simulator app")
    print("Simulator app built. Device launch still required.", apps[0])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", action="store_true", help="Use a clean macOS checkout. No signing or upload.")
    args = parser.parse_args()
    validate()
    if args.build:
        build()
    else:
        print("No Xcode build was run.")
