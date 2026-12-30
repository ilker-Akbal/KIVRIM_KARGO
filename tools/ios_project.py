"""Validate locally. On a Mac build only unsigned simulator products, never upload."""
import argparse
import configparser
import json
import os
from pathlib import Path
import platform
import plistlib
import re
import shutil
import tempfile
import xml.etree.ElementTree as ET
import zipfile

from ios_simulator import CheckError, check, run, screenshot_size, simulate, write_report

ROOT = Path(__file__).resolve().parent.parent
PRESETS = ROOT / "export_presets.cfg"
VERSION, BUILD = "0.7.0", "7"
TEMPLATES = "4.7.2.stable"
APP_NAME = "KivrimKargo"


def validate():
    cfg = configparser.RawConfigParser(strict=True)
    cfg.read(PRESETS, encoding="utf-8")
    names = [key for key in cfg.sections() if cfg[key].get("platform") == '"iOS"']
    check(len(names) == 1, "Expected exactly one iOS preset")
    preset = cfg[names[0]]
    check(preset.get("name") == '"iOS"' and "tools/*" in preset.get("exclude_filter", "")
          and "tests/*" in preset.get("exclude_filter", "")
          and "data/levels/*.json" in preset.get("include_filter", ""), "iOS resource filters")
    settings = cfg[names[0] + ".options"]
    expected = {"application/export_project_only": "true",
                "application/targeted_device_family": "2",
                "application/short_version": f'"{VERSION}"', "application/version": f'"{BUILD}"',
                "application/app_store_team_id": '""', "application/bundle_identifier": '""',
                "privacy/tracking_enabled": "false",
                "privacy/camera_usage_description": '""', "privacy/microphone_usage_description": '""',
                "privacy/photolibrary_usage_description": '""'}
    for key, value in expected.items():
        check(settings.get(key) == value, f"Check preset option {key}")
    for key in ["icons/icon_1024x1024", "icons/app_store_1024x1024"]:
        path = ROOT / settings[key].strip('"').removeprefix("res://")
        check(screenshot_size(path) == (1024, 1024), "Check opaque iOS icon")
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    for setting in ('window/handheld/orientation=1', f'config/version="{VERSION}"',
                    'renderer/rendering_method="gl_compatibility"',
                    'renderer/rendering_method.mobile="gl_compatibility"',
                    'run/main_scene="res://scenes/main.tscn"'):
        check(setting in project, "Missing " + setting)
    print(f"PASS local inputs: iPhone + iPad, portrait, Compatibility, {VERSION} ({BUILD}), opaque icon")


def bind_scheme(pbx, scheme, name):
    """Reconnect dangling IDs in one exported app scheme, never guess among targets."""
    native = re.findall(
        r'(?ms)^\s*([0-9A-F]{24})\s*(?:/\*[^\n]*?\*/\s*)?=\s*\{\s*isa\s*=\s*PBXNativeTarget;'
        r'(.*?)^\s*\};', pbx)
    targets = [identifier for identifier, body in native
               if re.search(r'(?m)^\s*name\s*=\s*"' + re.escape(name) + r'"\s*;', body)
               and 'productType = "com.apple.product-type.application";' in body]
    check(len(targets) == 1, "Missing or ambiguous Xcode app target")
    root = ET.fromstring(scheme)
    check(root.find("./BuildAction//BuildableReference") is not None, "Missing scheme build action")
    changes = 0
    for ref in root.iter("BuildableReference"):
        check(ref.get("BlueprintName") == name and ref.get("BuildableName") == name + ".app"
              and ref.get("ReferencedContainer") == f"container:{name}.xcodeproj",
              "Unexpected scheme product or container")
        old = ref.get("BlueprintIdentifier", "")
        if old == targets[0]:
            continue
        check(re.fullmatch("[0-9A-F]{24}", old) and old not in pbx, "Conflicting Xcode scheme reference")
        ref.set("BlueprintIdentifier", targets[0])
        changes += 1
    if not changes:
        return scheme, 0
    return ET.tostring(root, encoding="utf-8", xml_declaration=True), changes


def validate_template(template):
    check(template.is_file(), "BLOCKED: matching ios.zip required")
    with zipfile.ZipFile(template) as archive:
        prefix = "godot_apple_embedded.xcodeproj/"
        pbx = archive.read(prefix + "project.pbxproj").decode("utf-8")
        scheme = archive.read(prefix + "xcshareddata/xcschemes/godot_apple_embedded.xcscheme")
        fixed, changes = bind_scheme(pbx, scheme, "$binary")
        check(bind_scheme(pbx, fixed, "$binary")[1] == 0, "Scheme repair is not stable")
        print("Template scheme references requiring rebinding:", changes)
        for kind in ("debug", "release"):
            path = f"libgodot.ios.{kind}.xcframework/Info.plist"
            libs = plistlib.loads(archive.read(path))["AvailableLibraries"]
            for variant in (None, "simulator"):
                check(any(lib.get("SupportedPlatform") == "ios" and
                          lib.get("SupportedPlatformVariant") == variant and
                          "arm64" in lib["SupportedArchitectures"] and
                          archive.getinfo("/".join((path.rsplit("/", 1)[0], lib["LibraryIdentifier"],
                                                    lib["LibraryPath"]))).file_size > 0 for lib in libs),
                      f"Missing {kind} arm64 slices")
    print("PASS template metadata: arm64 iOS and arm64 simulator, debug and release")
    return changes


def identities():
    # Keep these out of the child environment and logs. Only simctl commands
    # need the bundle identifier as an argument to address the installed app.
    team = os.environ.pop("KK_APPLE_TEAM_ID", "")
    bundle = os.environ.pop("KK_IOS_BUNDLE_ID", "")
    check(re.fullmatch("[A-Z0-9]{10}", team) and
          re.fullmatch(r"[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+", bundle),
          "BLOCKED: verified KK_APPLE_TEAM_ID and KK_IOS_BUNDLE_ID required")
    return team, bundle


def toolchain():
    check(platform.system() == "Darwin" and shutil.which("xcodebuild") and shutil.which("xcrun"),
          "BLOCKED: macOS and Xcode required")
    result = {}
    for tool, cmd in (("Xcode", ["xcodebuild", "-version"]),
                      ("iphoneos", ["xcrun", "--sdk", "iphoneos", "--show-sdk-version"]),
                      ("iphonesimulator", ["xcrun", "--sdk", "iphonesimulator", "--show-sdk-version"])):
        version = re.search(r"\d+(?:\.\d+)*", run(tool, *cmd))
        check(version and int(version[0].split(".")[0]) >= 26, f"BLOCKED: {tool} 26+ required")
        result[tool] = version[0]
    print("PASS toolchain", result)
    return result


def stage(source, team, bundle, probe):
    # A temporary build input, never edit the checkout or copy its .git, .godot,
    # Android directory, export credentials or player fixtures.
    for directory in ("assets", "data", "scenes", "scripts"):
        shutil.copytree(ROOT / directory, source / directory)
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    if probe:
        shutil.copyfile(ROOT / "tools/ios_smoke.gd", source / "ios_smoke.gd")
        (source / "ios_smoke.tscn").write_text(
            '[gd_scene format=3]\n[ext_resource type="Script" path="res://ios_smoke.gd" id="1"]\n'
            '[node name="SimulatorTest" type="Control"]\nanchor_right=1.0\nanchor_bottom=1.0\n'
            'script=ExtResource("1")\n', encoding="utf-8")
        project = project.replace("res://scenes/main.tscn", "res://ios_smoke.tscn")
    (source / "project.godot").write_text(project, encoding="utf-8")
    patched = PRESETS.read_text(encoding="utf-8")
    for key, value in (("app_store_team_id", team), ("bundle_identifier", bundle)):
        old = f'application/{key}=""'
        check(patched.count(old) == 1, "Ambiguous preset")
        patched = patched.replace(old, f'application/{key}="{value}"')
    (source / "export_presets.cfg").write_text(patched, encoding="utf-8")


def privacy_summary(app):
    """Verify the app manifest after actual Xcode substitution, never log a whole plist."""
    path = app / "PrivacyInfo.xcprivacy"
    check(path.is_file(), "Missing app privacy manifest")
    with path.open("rb") as stream:
        manifest = plistlib.load(stream)
    check(manifest.get("NSPrivacyTracking") is False and
          manifest.get("NSPrivacyTrackingDomains", []) == [] and
          manifest.get("NSPrivacyCollectedDataTypes", []) == [], "Review tracking and data collection")
    accessed = manifest.get("NSPrivacyAccessedAPITypes")
    check(isinstance(accessed, list), "Missing privacy API list")
    reasons = {}
    for entry in accessed:
        name = entry.get("NSPrivacyAccessedAPIType", "")
        codes = entry.get("NSPrivacyAccessedAPITypeReasons", [])
        check(re.fullmatch(r"NSPrivacyAccessedAPICategory[A-Za-z]+", name)
              and isinstance(codes, list) and codes
              and all(re.fullmatch(r"[A-Z0-9]{4}\.\d+", code) for code in codes),
              "Review required-reason API declaration")
        reasons.setdefault(name, []).extend(codes)
    return {"tracking": False, "collected": [], "api_reasons": reasons,
            "manual_review": "Check actual use and SDK manifests before signing"}


def godot_version(text):
    check(re.fullmatch(r"4\.7\.2\.stable\.official\.ed1daf0[0-9a-f]*", text),
          "BLOCKED: use official Godot 4.7.2 stable")
    return text


def exported_project(out, evidence):
    project = out / f"{APP_NAME}.xcodeproj"
    definition = project / "project.pbxproj"
    scheme = project / "xcshareddata/xcschemes" / f"{APP_NAME}.xcscheme"
    check(definition.is_file() and scheme.is_file(), "Missing Xcode project or shared scheme")
    for path in (out / f"{APP_NAME}.pck", out / f"{APP_NAME}.xcframework/Info.plist",
                 out / APP_NAME / f"{APP_NAME}-Info.plist", out / "PrivacyInfo.xcprivacy"):
        check(path.is_file() and path.stat().st_size > 0, f"Missing generated {path.name}")
    pbx = definition.read_text(encoding="utf-8")
    fixed, changes = bind_scheme(pbx, scheme.read_bytes(), APP_NAME)
    if changes:
        # Only the disposable generated project. The template and checkout stay intact.
        scheme.write_bytes(fixed)
    check(bind_scheme(pbx, scheme.read_bytes(), APP_NAME)[1] == 0, "Scheme still has dangling references")
    evidence["scheme_references_repaired"] = changes
    info = json.loads(run("Xcode project", "xcodebuild", "-list", "-json", "-project", project))["project"]
    check(APP_NAME in info["schemes"] and APP_NAME in info["targets"] and "Debug" in info["configurations"],
          "Missing Xcode scheme, app target or Debug configuration")
    return project


def simulator_settings(rows, team, bundle):
    matched = [row["buildSettings"] for row in rows if row.get("target") == APP_NAME]
    check(len(matched) == 1, "Expected one resolved Xcode app target")
    settings = matched[0]
    check(settings.get("PRODUCT_BUNDLE_IDENTIFIER") == bundle and settings.get("DEVELOPMENT_TEAM") == team,
          "Xcode identity differs from the supplied Apple identifiers")
    check(settings.get("PLATFORM_NAME") == "iphonesimulator" and settings.get("CONFIGURATION") == "Debug"
          and settings.get("CODE_SIGNING_ALLOWED") == "NO" and settings.get("CODE_SIGNING_REQUIRED") == "NO"
          and settings.get("WRAPPER_EXTENSION") == "app" and "arm64" in settings.get("ARCHS", "").split(),
          "Expected an unsigned Debug arm64 simulator target")


def build(out, godot, team, bundle, evidence, probe=False):
    out.mkdir()
    with tempfile.TemporaryDirectory(dir=out, prefix="input-") as temp:
        source = Path(temp)
        stage(source, team, bundle, probe)
        base = [godot, "--headless", "--path", source]
        run("Godot import", *base, "--import", timeout=180)
        evidence["import"] = "PASS"
        # The export preset stops after project generation. No IPA is created.
        run("Godot iOS export", *base, "--export-debug", "iOS", out / f"{APP_NAME}.ipa", timeout=300)
    project = exported_project(out, evidence)
    evidence["project"] = "PASS"
    xcode = ["xcodebuild", "-project", project, "-scheme", APP_NAME, "-configuration", "Debug",
             "-destination", "generic/platform=iOS Simulator", "-sdk", "iphonesimulator",
             "-derivedDataPath", out / "DerivedData", "ARCHS=arm64",
             "CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO"]
    settings = json.loads(run("Xcode settings", *xcode, "-showBuildSettings", "-json"))
    simulator_settings(settings, team, bundle)
    evidence["resolved_target"] = "PASS"
    run("Xcode simulator build", *xcode, "-quiet", "build", timeout=900)
    apps = list(out.glob("DerivedData/Build/Products/Debug-iphonesimulator/*.app"))
    check(len(apps) == 1, "Missing simulator app")
    app = apps[0]
    with (app / "Info.plist").open("rb") as stream:
        props = plistlib.load(stream)
    check(props.get("CFBundleIdentifier") == bundle and props.get("CFBundleShortVersionString") == VERSION
          and props.get("CFBundleVersion") == BUILD and set(props.get("UIDeviceFamily", [])) == {1, 2}
          and props.get("DTPlatformName") == "iphonesimulator", "Simulator app metadata mismatch")
    check(int(props.get("MinimumOSVersion", "0").split(".")[0]) >= 13, "Minimum iOS target below 13")
    check("UIInterfaceOrientationPortrait" in props.get("UISupportedInterfaceOrientations", []),
          "Portrait unavailable in simulator app")
    executable = app / props["CFBundleExecutable"]
    check(executable.is_file() and executable.parent == app, "Missing executable")
    check("arm64" in run("Simulator architecture", "xcrun", "lipo", "-archs", executable).split(),
          "Simulator app lacks arm64 code")
    check((app / f"{APP_NAME}.pck").read_bytes() == (out / f"{APP_NAME}.pck").read_bytes(),
          "Simulator app and exported PCK differ")
    evidence["app"] = "PASS unsigned simulator"
    return app


def execute(args, out, report):
    validate()
    if args.template:
        validate_template(args.template)
    if not (args.preflight or args.build):
        print("No Xcode build was run.")
        return
    team, bundle = identities()
    report["tools"] = toolchain()
    if not args.build:
        report["status"] = "Preflight only"
        return
    godot = os.environ.get("GODOT", "godot")
    check(shutil.which(godot), "BLOCKED: Godot not installed")
    report["tools"]["Godot"] = godot_version(run("Godot", godot, "--version"))
    template = Path.home() / "Library/Application Support/Godot/export_templates" / TEMPLATES / "ios.zip"
    report["template_unresolved_refs"] = validate_template(template)
    report["game"] = {}
    app = build(out / "game", godot, team, bundle, report["game"])
    report["build"] = "PASS unsigned simulator"
    report["privacy"] = privacy_summary(app)
    if args.simulate:
        report["probe"] = {}
        probe = build(out / "probe", godot, team, bundle, report["probe"], True)
        simulate(app, probe, bundle, out / "evidence", report)
    report["status"] = "PASS simulator checks" if args.simulate else "PASS build only"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--template", type=Path, help="Check an installed ios.zip without exporting")
    parser.add_argument("--preflight", action="store_true", help="Check credentials and Xcode only")
    parser.add_argument("--build", action="store_true", help="Build an unsigned simulator app on a Mac")
    parser.add_argument("--simulate", action="store_true", help="Also build a test app and run two new simulators")
    args = parser.parse_args()
    if args.simulate and not args.build:
        parser.error("--simulate requires --build")
    report = {"status": "NOT TESTED", "version": VERSION, "build_number": BUILD, "candidate": "rc2",
              "build": "NOT TESTED", "signing": "NOT TESTED",
              "devices": {name: {"status": "NOT TESTED"} for name in ("iphone", "ipad")}}
    out = None
    if args.preflight or args.build:
        work = ROOT / "build/ios"
        work.mkdir(parents=True, exist_ok=True)
        (work.parent / ".gdignore").touch()
        out = Path(tempfile.mkdtemp(dir=work, prefix="sim-"))
        print("Evidence:", out.relative_to(ROOT) / "evidence")
    try:
        execute(args, out, report)
    except CheckError as error:
        report["status"] = str(error)
        raise SystemExit(str(error)) from None
    except Exception as error:
        # Avoid command-line arguments, identifiers and local paths in CI logs.
        report["status"] = "FAIL: " + type(error).__name__
        raise SystemExit(report["status"]) from None
    finally:
        if out:
            write_report(out / "evidence", report)


if __name__ == "__main__":
    main()
