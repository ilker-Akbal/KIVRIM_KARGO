"""Build and inspect the normal unsigned iOS game. No account, signing or upload operations."""
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import subprocess
import tempfile

from ios_project import (APP_NAME, BUILD, IOS_VERSION, PRESETS, ROOT, TEMPLATES, components,
                         exported_project, godot_version, identities, privacy_summary, stage,
                         validate, validate_template)
from ios_release_pack import verify_pack
from ios_simulator import CheckError, check, run, screenshot_size
from ios_toolchain import toolchain

MINIMUM = "15.0"
TEMPLATE_SHA = "fd3280d10dc75356dded006f6f8813f40a5aebd32d128592b781256d8ffbdff4"
RELEASE_ARM64_SHA = "2b4c924b7cdaa34f1bad45b29e1c3590a02b3d6c2d8943ecf0cf166c96905128"


def digest(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def sdk_name(tools):
    for key in ("Xcode", "iphoneos"):
        version = tools[key]
        check(re.fullmatch(r"\d+(?:\.\d+){0,2}", version) and int(version.split(".")[0]) >= 27,
              "Stable Xcode and iPhoneOS SDK 27+ required")
    return "iphoneos" + tools["iphoneos"]


def device_settings(rows, team, bundle, tools):
    matches = [r["buildSettings"] for r in rows if r.get("target") == APP_NAME]
    check(len(matches) == 1, "Expected one resolved app target")
    settings = matches[0]
    check(settings.get("DEVELOPMENT_TEAM") == team and settings.get("PRODUCT_BUNDLE_IDENTIFIER") == bundle,
          "Resolved team or app identity mismatch")
    expected = {"CONFIGURATION": "Release", "PLATFORM_NAME": "iphoneos", "ARCHS": "arm64",
                "CODE_SIGNING_ALLOWED": "NO", "CODE_SIGNING_REQUIRED": "NO", "WRAPPER_EXTENSION": "app",
                "SDK_NAME": sdk_name(tools), "IPHONEOS_DEPLOYMENT_TARGET": MINIMUM,
                "MARKETING_VERSION": IOS_VERSION, "CURRENT_PROJECT_VERSION": BUILD}
    for field, value in expected.items():
        check(settings.get(field) == value, "Unexpected device build setting " + field)
    return expected


def product_metadata(props, bundle, tools, arch, commands):
    expected = {"DTSDKName": sdk_name(tools), "DTPlatformName": "iphoneos",
                "DTXcodeBuild": tools["Xcode_build"], "MinimumOSVersion": MINIMUM,
                "CFBundleShortVersionString": IOS_VERSION, "CFBundleVersion": BUILD}
    for field, value in expected.items():
        check(props.get(field) == value, "Unexpected device product field " + field)
    check(props.get("CFBundleIdentifier") == bundle and props.get("CFBundleExecutable") == APP_NAME,
          "Wrong device application")
    check(sorted(props.get("UIDeviceFamily", [])) == [1, 2], "Expected iPhone and iPad")
    orientations = props.get("UISupportedInterfaceOrientations", [])
    for key in ("UISupportedInterfaceOrientations~iphone", "UISupportedInterfaceOrientations~ipad"):
        check("UIInterfaceOrientationPortrait" in props.get(key, orientations), "Missing portrait support")
    check(arch.split() == ["arm64"], "Expected arm64 device executable")
    blocks = re.split(r"(?m)^\s*Load command \d+\s*$", commands)
    builds = [block for block in blocks if re.search(r"(?m)^\s*cmd\s+LC_BUILD_VERSION\s*$", block)]
    check(len(builds) == 1, "Expected a single LC_BUILD_VERSION")
    for key, value in (("platform", "IOS"), ("minos", MINIMUM), ("sdk", tools["iphoneos"])):
        values = re.findall(r"(?m)^\s*" + key + r"\s+(\S+)\s*$", builds[0])
        check(values == [value], "Unexpected LC_BUILD_VERSION " + key)
    return {**expected, "identity_match": True, "families": [1, 2], "portrait": True,
            "arch": "arm64", "LC_BUILD_VERSION": {"platform": "IOS", "minos": MINIMUM, "sdk": tools["iphoneos"]}}


def icons(out, app, props):
    iconset = out / APP_NAME / "Images.xcassets/AppIcon.appiconset"
    metadata = json.loads((iconset / "Contents.json").read_bytes())
    sizes = set()
    for entry in metadata["images"]:
        if not entry.get("filename"):
            continue
        icon = iconset / entry["filename"]
        check(icon.parent == iconset, "Invalid icon path")
        w, h = screenshot_size(icon, native=True)
        check(w == h, "Non-square app icon")
        sizes.add(w)
    check({120, 152, 167, 180, 1024} <= sizes, "Missing iPhone, iPad or store icon")
    check((app / "Assets.car").stat().st_size > 0, "Missing compiled assets")
    families = []
    for key in ("CFBundleIcons", "CFBundleIcons~ipad"):
        primary = props.get(key, {}).get("CFBundlePrimaryIcon", {})
        if primary.get("CFBundleIconName") == "AppIcon" or primary.get("CFBundleIconFiles"):
            families.append(key)
    check("CFBundleIcons" in families and (len(families) == 2 or "CFBundleIcons~ipad" not in props),
          "Missing primary icon in compiled app")
    return {"source_sizes": sorted(sizes), "compiled_catalog": True, "primary_icons": families}


def app_files(app):
    # Every game resource must live in the single verified PCK. Other files are Xcode resources.
    count = 0
    for path in app.rglob("*"):
        check(not path.is_symlink(), "Unexpected symlink in app")
        if path.is_dir():
            continue
        name = path.relative_to(app).as_posix()
        check(name in {APP_NAME, APP_NAME + ".pck", "PkgInfo", "Info.plist", "PrivacyInfo.xcprivacy", "Assets.car"}
              or re.fullmatch(r"AppIcon[\w@~.-]*\.png", name)
              or re.fullmatch(r"(?:[\w-]+\.lproj/)?Launch Screen\.storyboardc/[\w. /-]+\.(?:nib|plist)", name)
              or re.fullmatch(r"[\w-]+\.lproj/(?:InfoPlist|Localizable)\.strings", name),
              "Unexpected file outside game PCK or compiled resources")
        count += 1
    return count


def build_command(project, out):
    return ["xcodebuild", "-project", project, "-scheme", APP_NAME, "-configuration", "Release",
            "-sdk", "iphoneos", "-destination", "generic/platform=iOS", "-derivedDataPath", out / "DerivedData",
            "ARCHS=arm64", "ONLY_ACTIVE_ARCH=NO", "SKIP_INSTALL=NO",
            "CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO", "CODE_SIGN_IDENTITY=",
            "PROVISIONING_PROFILE_SPECIFIER=", "PROVISIONING_PROFILE=",
            "DEAD_CODE_STRIPPING=YES", "ENABLE_TESTABILITY=NO", "LD_EXPORT_GLOBAL_SYMBOLS=NO"]


def xcode_action(command, action):
    try:
        result = subprocess.run([*command, "-quiet", action], capture_output=True, text=True,
                                errors="replace", timeout=900)
    except (OSError, subprocess.TimeoutExpired):
        raise CheckError("Xcode " + action + " unavailable or timed out") from None
    if not result.returncode:
        return
    # Only a known diagnostic phrase can leave the temporary build, never a raw log line.
    log = result.stderr + "\n" + result.stdout
    diagnostics = ("Undefined symbols for architecture arm64", "Undefined symbol: _main",
                   "Undefined symbol: _SDL_IsIPad", "Undefined symbol: _SDL_IsAppleTV",
                   "building for iOS, but linking in object file built for iOS Simulator",
                   "library not found", "framework not found", "No space left on device",
                   "Multiple commands produce", "requires a provisioning profile", "requires a development team",
                   "No profiles for", "Command CompileAssetCatalog", "linker command failed",
                   "does not support provisioning profiles", "unable to find a destination",
                   "AppIcon", "Command PhaseScriptExecution failed", "ARCHIVE FAILED", "BUILD FAILED")
    known = [(log.lower().find(text.lower()), text) for text in diagnostics if text.lower() in log.lower()]
    reason = min(known)[1] if known else "no allowlisted diagnostic"
    raise CheckError(f"Xcode {action} failed ({result.returncode}) - {reason}")


def build_app(out, command, report):
    archive = out / (APP_NAME + ".xcarchive")
    try:
        xcode_action([*command, "-archivePath", archive], "archive")
    except CheckError as error:
        report["archive"] = str(error)
        print(report["archive"], flush=True)
    else:
        products = list(archive.glob("Products/Applications/*.app"))
        if len(products) == 1 and (archive / "Info.plist").is_file():
            report["archive"] = "CREATED unsigned"
            return products[0]
        report["archive"] = "Missing archive metadata or unique app"
    # Same local job, same Release settings. Do not sign, export or dispatch a second workflow.
    xcode_action(command, "build")
    products = list(out.glob("DerivedData/Build/Products/Release-iphoneos/*.app"))
    check(len(products) == 1, "Missing Release device app")
    return products[0]


def inspect_product(out, app, bundle, report):
    props = plistlib.loads((app / "Info.plist").read_bytes())
    executable = app / APP_NAME
    arch = run("Device architecture", "xcrun", "lipo", "-archs", executable)
    commands = run("Device Mach-O", "xcrun", "vtool", "-show-build", executable)
    report["product"] = product_metadata(props, bundle, report["tools"], arch, commands)
    report["executable_sha256"] = digest(executable)
    check(not any((app / name).exists() for name in ("_CodeSignature", "embedded.mobileprovision")),
          "Unexpected signing material in device product")
    check(not any(out.glob("*.ipa")), "Unexpected IPA export")
    report["unsigned_device_build"] = "PASS"
    print("PASS arm64 iOS Release binary and SDK", flush=True)
    pck = app / (APP_NAME + ".pck")
    check(digest(pck) == digest(out / pck.name), "Device app and exported PCK differ")
    report["pack"] = verify_pack(pck, ROOT)
    report["privacy"] = privacy_summary(app)
    report["components"] = inventory = components(app, props, executable)
    check(inventory["other_links"] == 0 and inventory["embedded_frameworks"] == 0
          and inventory["privacy_manifests"] == 1, "Review changed SDK or manifest inventory")
    report["icons"] = icons(out, app, props)
    report["app_files_checked"] = app_files(app)
    report["status"] = "PASS unsigned device app checks"


def execute(out, report):
    team, bundle = identities()
    validate()
    # The two existing package presets share the expected application identifier.
    names = re.findall(r'(?m)^package/unique_name="([^"]+)"$', PRESETS.read_text(encoding="utf-8"))
    check(len(names) == 2 and set(names) == {bundle}, "Unexpected game identifier")
    report["tools"] = tools = toolchain()
    godot = os.environ.get("GODOT", "godot")
    tools["Godot"] = godot_version(run("Godot", godot, "--version"))
    template = Path.home() / "Library/Application Support/Godot/export_templates" / TEMPLATES / "ios.zip"
    check(digest(template) == TEMPLATE_SHA, "Expected unmodified official iOS template")
    report["template_sha256"] = TEMPLATE_SHA
    report["template_unresolved_refs"] = validate_template(template)
    with tempfile.TemporaryDirectory(dir=out, prefix="input-") as temp:
        source = Path(temp)
        stage(source, team, bundle, False)
        base = [godot, "--headless", "--path", source]
        run("Godot import", *base, "--import", timeout=180)
        # The validated export_project_only preset stops before xcodebuild, signing or IPA export.
        run("Godot iOS export", *base, "--export-release", "iOS", out / (APP_NAME + ".ipa"), timeout=300)
    project = exported_project(out, report, "Release")
    library = out / (APP_NAME + ".xcframework") / "ios-arm64/libgodot.a"
    check(digest(library) == RELEASE_ARM64_SHA, "Wrong Release arm64 library")
    report["release_arm64_sha256"] = RELEASE_ARM64_SHA
    # Discard the zip directory placeholder in the disposable project only.
    placeholder = out / APP_NAME / "dylibs/empty"
    if placeholder.is_file():
        check(placeholder.read_bytes() == b"Dummy file to make dylibs folder exported\n", "Unknown placeholder")
        placeholder.unlink()
    command = build_command(project, out)
    rows = json.loads(run("Xcode settings", *command, "-showBuildSettings", "-json", timeout=180))
    report["settings"] = device_settings(rows, team, bundle, tools)
    print("PASS official Release template and resolved device settings", flush=True)
    app = build_app(out, command, report)
    report["unsigned_device_build"] = "CREATED"
    inspect_product(out, app, bundle, report)


def main():
    work = ROOT / "build/ios-release"
    evidence = work / "evidence"
    evidence.mkdir(parents=True, exist_ok=True)
    (work.parent / ".gdignore").touch()
    report = {"status": "NOT TESTED", "unsigned_device_build": "NOT TESTED", "archive": "NOT TESTED",
              "signing": "NOT PERFORMED", "ipa": "NOT EXPORTED", "testflight": "NOT UPLOADED",
              "physical_device": "NOT TESTED", "network_capture": "NOT PERFORMED"}
    try:
        if os.environ.get("GITHUB_ACTIONS") == "true":
            sha = os.environ.get("GITHUB_SHA", "")
            check(re.fullmatch("[a-f0-9]{40}", sha) and run("Checkout", "git", "rev-parse", "HEAD") == sha,
                  "Unexpected CI source SHA")
            report["source_sha"] = sha
        with tempfile.TemporaryDirectory(dir=work, prefix="device-") as temp:
            execute(Path(temp), report)
    except Exception as error:
        # Only fixed check messages. Never retain subprocess output, identities, paths or a traceback.
        report["status"] = "FAIL - " + (str(error) if isinstance(error, CheckError) else type(error).__name__)
        raise SystemExit(report["status"]) from None
    finally:
        path = evidence / "report.json"
        path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        (evidence / "SHA256SUMS").write_text(digest(path) + "  report.json\n", encoding="ascii")
    print(report["status"])


if __name__ == "__main__":
    main()
