"""Select an installed Xcode for this Python process and its children only."""
import os
from pathlib import Path
import platform
import plistlib
import re
from xml.parsers.expat import ExpatError

from ios_simulator import CheckError, check, run

MIN_MAJOR = 27
SDKS = ("iphoneos", "iphonesimulator")
VERSION = r"[0-9]+(?:\.[0-9]+){0,2}"
PRERELEASE = re.compile(r"beta|preview|release[\W_]*candidate|rc(?=[^a-z]|$)|seed", re.I)


def _inventory(override):
    paths = [Path(override)] if override else []
    try:
        paths.append(Path(run("Xcode selection", "xcode-select", "-p")))
    except CheckError:
        pass  # A standard installation can work without a system default.
    paths.extend(sorted(Path("/Applications").glob("Xcode*.app")))
    seen = set()
    for path in paths:
        app = path.parent.parent if path.name == "Developer" else path
        if app.suffix != ".app" or PRERELEASE.search(app.name):
            continue
        try:
            # Version aliases on runners may point to a release candidate.
            app = app.resolve(strict=True)
            if app in seen or PRERELEASE.search(app.name):
                continue
            seen.add(app)
            info = plistlib.loads((app / "Contents/Info.plist").read_bytes())
        except (OSError, RuntimeError, ValueError, plistlib.InvalidFileException, ExpatError):
            continue
        if (isinstance(info, dict) and info.get("CFBundleIdentifier") == "com.apple.dt.Xcode"
                and not any(PRERELEASE.search(str(info.get(key, ""))) for key in
                            ("CFBundleName", "CFBundleDisplayName", "CFBundleShortVersionString"))):
            yield app / "Contents/Developer"


def _probe():
    match = re.fullmatch(rf"Xcode ({VERSION})\nBuild version ([0-9]+[A-Z][0-9]+[a-z]?)",
                         run("Xcode", "xcodebuild", "-version"))
    check(match and int(match[1].split(".")[0]) >= MIN_MAJOR, "stable Xcode 27+ required")
    result = {"Xcode": match[1], "Xcode_build": match[2]}
    for sdk in SDKS:
        version = run(sdk, "xcrun", "--sdk", sdk, "--show-sdk-version")
        check(re.fullmatch(VERSION, version) and int(version.split(".")[0]) >= MIN_MAJOR,
              f"{sdk} SDK 27+ required")
        result[sdk] = version
    return result


def toolchain():
    check(platform.system() == "Darwin", "BLOCKED: macOS and Xcode required")
    original = os.environ.pop("DEVELOPER_DIR", None)
    eligible = []
    try:
        for developer in _inventory(original):
            os.environ["DEVELOPER_DIR"] = str(developer)
            try:
                tools = _probe()
            except CheckError as error:
                print("Skipped Xcode installation:", error)
                continue
            rank = tuple(tuple(map(int, tools[key].split("."))) for key in ("Xcode", *SDKS))
            eligible.append((rank, developer, tools))
    finally:
        if original is None:
            os.environ.pop("DEVELOPER_DIR", None)
        else:
            os.environ["DEVELOPER_DIR"] = original
    check(eligible, "BLOCKED: need stable Xcode, iPhoneOS and iPhoneSimulator SDKs, all 27+")
    _, developer, tools = max(eligible, key=lambda item: item[0])
    os.environ["DEVELOPER_DIR"] = str(developer)
    print("PASS toolchain", tools)
    return tools
