"""Validate KIVRIM KARGO Android packages offline after fetching pinned bundletool."""
import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import re
import struct
import subprocess
import urllib.request
from xml.etree import ElementTree
from zipfile import ZipFile, ZIP_STORED
import zlib

ROOT = Path(__file__).resolve().parents[1]
SCRATCH = ROOT / "build/scratch/phase8/android"
OUT = ROOT / "build/android"
PACKAGE = "com.kivrimkargo.game"
VERSION = "0.7.0"
CODE = 8
CANDIDATE = "rc2"
TEST_NAME = "KIVRIM KARGO TEST ONLY"
LAB_ENTRIES = ("kivrim_empty", "kivrim_benchmark", "kivrim_gallery", "kivrim_store",
               "kivrim_control", "ios_smoke")
AGP = "8.10.1"
ABIS = {"arm64-v8a": (2, 183), "x86_64": (2, 62), "armeabi-v7a": (1, 40)}
BUNDLETOOL = "1.18.3"
JAR = SCRATCH / f"bundletool-all-{BUNDLETOOL}.jar"
DIGEST = "a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29"
ANDROID = "{http://schemas.android.com/apk/res/android}"
SDK = Path(os.getenv("ANDROID_HOME") or os.getenv("ANDROID_SDK_ROOT") or
           Path(os.getenv("LOCALAPPDATA", "")) / "Android/Sdk")
BT = SDK / "build-tools/36.1.0"
SECRET_PREFIX = "GODOT_ANDROID_KEYSTORE_"
PIN_ENV = "KIVRIM_UPLOAD_CERT_SHA256"
PASS_ENV = "KIVRIM_LOCAL_SIGNING_PASS"


def check(condition, message):
    if not condition:
        raise RuntimeError(message)


def upload_pin():
    """The expected public fingerprint must come from a separate trusted source."""
    pin = os.environ.get(PIN_ENV, "").strip().lower()
    check(re.fullmatch(r"[0-9a-f]{64}|(?:[0-9a-f]{2}:){31}[0-9a-f]{2}", pin),
          "RELEASE SIGNING BLOCKED: missing or malformed trusted upload fingerprint")
    return pin.replace(":", "")


def certificate_digest(text, test_only):
    """Read the leaf of the single signer, never echo keytool's certificate dump."""
    first = re.search(r"(?im)^\s*SHA256:\s*((?:[a-f0-9]{2}:){31}[a-f0-9]{2})\s*$", text)
    check(first and not re.search(r"(?im)^\s*Signer #2:", text), "invalid signer inventory")
    check("android debug" not in text.lower() and ("test only" in text.lower()) == test_only,
          "incorrect signing certificate class")
    if test_only:
        check(re.search(rf"(?m)^Owner:\s*CN={re.escape(TEST_NAME)}\s*$", text),
              "unexpected TEST ONLY certificate subject")
    fingerprint = first[1].replace(":", "").lower()
    check(re.fullmatch("[0-9a-f]{64}", fingerprint), "invalid certificate digest")
    if not test_only:
        check(fingerprint == upload_pin(), "RELEASE SIGNING BLOCKED: certificate mismatch")
    return fingerprint


def run(program, *args, extra_env=None, include_stderr=False):
    """Keep release credentials away from Godot, Gradle, logs and diagnostics."""
    excluded = {"JAVA_TOOL_OPTIONS", "JDK_JAVA_OPTIONS", "_JAVA_OPTIONS"}
    env = {k: v for k, v in os.environ.items()
           if not k.upper().startswith((SECRET_PREFIX, "KIVRIM_")) and k.upper() not in excluded}
    env.update(extra_env or {})
    try:
        result = subprocess.run([program, *args], capture_output=True, stdin=subprocess.DEVNULL,
                                cwd=ROOT, env=env, timeout=1200)
    except (subprocess.TimeoutExpired, OSError) as exc:
        raise RuntimeError(f"{Path(program).name}: {type(exc).__name__}") from None
    check(result.returncode == 0, f"{Path(program).name} failed ({result.returncode})")
    # JVM option notices on stderr must not corrupt XML/JSON from bundletool.
    output = result.stdout + result.stderr if include_stderr else result.stdout
    return output.decode("utf-8", errors="replace")


def bundletool():
    if not JAR.exists():
        SCRATCH.mkdir(parents=True, exist_ok=True)
        url = f"https://github.com/google/bundletool/releases/download/{BUNDLETOOL}/{JAR.name}"
        with urllib.request.urlopen(url, timeout=120) as response:
            content = response.read(40_000_000)
        check(hashlib.sha256(content).hexdigest() == DIGEST, "bundletool download checksum")
        JAR.write_bytes(content)
    check(hashlib.sha256(JAR.read_bytes()).hexdigest() == DIGEST, "bundletool checksum")
    return ["java", "-XX:ActiveProcessorCount=2", "-Duser.language=en", "-jar", JAR]


def elf_alignments(data, abi):
    """Read all ELF32/64 little-endian PT_LOAD entries, including offset congruence."""
    bits, machine = ABIS[abi]
    check(data[:6] == b"\x7fELF" + bytes([bits, 1]), "unexpected ELF format")
    check(struct.unpack_from("<H", data, 18)[0] == machine, "ELF machine mismatch")
    wide = bits == 2
    ph = struct.unpack_from("<Q" if wide else "<I", data, 32 if wide else 28)[0]
    step, count = struct.unpack_from("<HH", data, 54 if wide else 42)
    fmt = "<IIQQQQQQ" if wide else "<IIIIIIII"
    check(step >= struct.calcsize(fmt), "invalid program header width")
    sizes = []
    page = 16384 if wide else 4096
    for i in range(count):
        entry = struct.unpack_from(fmt, data, ph + i * step)
        if entry[0] != 1:
            continue
        offset, vaddr = entry[2:4] if wide else entry[1:3]
        size = entry[-1]
        check(size >= page and not (size & (size - 1)) and (offset - vaddr) % page == 0,
              f"ELF {abi} load alignment")
        sizes.append(size)
    check(sizes, "no ELF PT_LOAD segments")
    return sizes


def zip_payload_offset(stream, info):
    stream.seek(info.header_offset)
    header = stream.read(30)
    check(header[:4] == b"PK\x03\x04", "invalid local ZIP header")
    name, extra = struct.unpack_from("<HH", header, 26)
    return info.header_offset + 30 + name + extra


def dex_classes(data):
    """Read class_def_item -> type_id -> string_id as specified by the DEX format."""
    check(data[:8] == b"dex\n037\0" and len(data) >= 112, "unexpected DEX header")
    check(struct.unpack_from("<III", data, 32) == (len(data), 112, 0x12345678), "DEX layout")
    check(zlib.adler32(data[12:]) == struct.unpack_from("<I", data, 8)[0]
          and hashlib.sha1(data[32:]).digest() == data[12:32], "DEX integrity")

    def table(header, width):
        count, offset = struct.unpack_from("<II", data, header)
        check(count and offset >= 112 and offset + count * width <= len(data), "DEX table bounds")

        def index(i):
            check(i < count, "DEX index outside table")
            return struct.unpack_from("<I", data, offset + i * width)[0]
        return index, count

    string, _ = table(56, 4)
    type_id, _ = table(64, 4)
    class_id, count = table(96, 32)
    for i in range(count):
        pos = string(type_id(class_id(i)))
        # The string begins with a ULEB128 UTF-16 length, followed by modified UTF-8.
        for _ in range(5):
            check(pos < len(data), "DEX string out of range")
            pos += 1
            if not data[pos - 1] & 128:
                break
        else:
            raise RuntimeError("invalid DEX length")
        end = data.find(b"\0", pos)
        check(end > pos and data[pos] == 76 and data[end - 1] == 59, "invalid DEX class descriptor")
        yield data[pos + 1:end - 1]


def inspect_dex(z, is_bundle):
    prefix = "base/dex/" if is_bundle else ""
    files = {n for n in z.namelist() if n.lower().endswith(".dex")}
    expected = {prefix + "classes" + (str(i) if i > 1 else "") + ".dex" for i in range(1, len(files) + 1)}
    check(files and expected == files, "DEX inventory")
    allowed = (b"android/", b"androidx/", b"kotlin/", b"kotlinx/", b"org/godotengine/",
               b"org/intellij/", b"org/jetbrains/", b"org/jspecify/", b"com/godot/game/")
    classes, namespaces, digests = set(), Counter(), {}
    for filename in sorted(files):
        data = z.read(filename)
        digests[filename.removeprefix(prefix)] = hashlib.sha256(data).hexdigest()
        for name in dex_classes(data):
            check(name not in classes, "duplicate DEX definition")
            classes.add(name)
            group = next((p for p in allowed if name.startswith(p)), None)
            if not group:
                check(name == b"com/google/common/util/concurrent/ListenableFuture", "unreviewed SDK in DEX")
                group = name
            namespaces[group.decode("ascii").rstrip("/")] += 1
    check({b"org/godotengine/godot/GodotActivity", b"com/godot/game/GodotApp"} <= classes,
          "Android entry points missing")
    return {"sha256": digests, "classes": len(classes), "namespaces": dict(sorted(namespaces.items()))}


def inspect_assets(z, is_bundle):
    prefix = "assetPackInstallTime/assets/" if is_bundle else "assets/"
    files = {f.filename[len(prefix):] for f in z.infolist() if f.filename.startswith(prefix) and f.file_size}
    # bundletool relocates these two Android startup profiles from BUNDLE-METADATA.
    if not is_bundle:
        files -= {"dexopt/baseline.prof", "dexopt/baseline.profm"}
    required = {"project.binary", "assets.sparsepck", ".godot/uid_cache.bin"}
    check(required <= files, "Godot resources missing")
    for asset in ("assets/OFL-Nunito.txt", "assets/LICENSE-Godot.txt", "assets/postal_sounds.res",
                  "assets/parcel.svg"):
        check(asset in files and z.read(prefix + asset) == (ROOT / asset).read_bytes(), "asset content drift")
    scripts = {f.relative_to(ROOT).as_posix() for f in (ROOT / "scripts").rglob("*.gd")}
    scenes = {f.relative_to(ROOT).as_posix() for f in (ROOT / "scenes").rglob("*.tscn")}
    imports = {f.relative_to(ROOT).as_posix() for f in (ROOT / "assets").glob("*.import")}
    remaps = {s + ".remap" for s in scripts | scenes} | imports
    check(remaps == {f for f in files if f.endswith((".remap", ".import"))}, "Godot remap inventory")
    check({f + "c" for f in scripts} == {f for f in files if f.endswith(".gdc")}, "GDScript inventory")
    for remap in remaps:
        ref = re.search(r'(?m)^path="res://([^"]+)"', z.read(prefix + remap).decode("utf8"))
        check(ref and ref[1] in files, "missing Godot resource target")
        if remap in imports:
            check((ROOT / remap.removesuffix(".import")).is_file(), "missing import source")
        if remap.endswith(".gd.remap"):
            check(ref[1] == remap.removesuffix(".remap") + "c", "unexpected GDScript target")
        elif remap.endswith(".tscn.remap"):
            check(ref[1].endswith("-" + Path(remap).name.removesuffix(".tscn.remap") + ".scn"),
                  "unexpected scene target")
    inventory = hashlib.sha256()
    for name in sorted(files):
        inventory.update(name.encode("utf8") + b"\0" + hashlib.sha256(z.read(prefix + name)).digest())
    return {"files": len(files), "scripts": len(scripts), "scenes": len(scenes),
            "imports": len(imports), "sha256": inventory.hexdigest()}


def inspect_zip(path, debug=False):
    is_bundle = path.suffix == ".aab"
    native = {}
    levels = set()
    plugins = set()
    with ZipFile(path) as z, path.open("rb") as stream:
        check(z.testzip() is None and len(z.namelist()) == len(set(z.namelist())), "ZIP integrity")
        for item in z.infolist():
            name = item.filename
            check(not any(entry in name.lower() for entry in LAB_ENTRIES)
                  and not re.search(r"(?i)(^|/assets/|^assets/)(tests?|tools|docs|build|public|\.github)/|"
                                r"\.(jks|keystore|p12|pfx|pem|p8|key|mobileprovision)$|export_credentials\.cfg|profile\.json", name),
                  "test or private files in package")
            if name.endswith("/app-metadata.properties"):
                version = re.search(r"(?m)^androidGradlePluginVersion=(\S+)", z.read(item).decode("utf8"))
                check(version, "missing AGP version in package metadata")
                plugins.add(version[1])
            if name.endswith(".so"):
                prefix, abi, lib = name.rsplit("/", 2)
                check(abi in ABIS and prefix == ("base/lib" if is_bundle else "lib"),
                      "unexpected ABI path")
                data = z.read(item)
                segments = elf_alignments(data, abi)
                offset = None
                check(is_bundle or debug or item.compress_type == ZIP_STORED, "compressed native release APK library")
                if not is_bundle and item.compress_type == ZIP_STORED:
                    offset = zip_payload_offset(stream, item)
                    check(offset % 16384 == 0, f"{abi} native APK ZIP alignment")
                native[abi + "/" + lib] = {"load": segments, "zip_offset": offset,
                                           "sha256": hashlib.sha256(data).hexdigest(),
                                           "compressed": item.compress_type != ZIP_STORED}
            if re.search(r"(^|/)assets/data/levels/[^/]+\.json$", name):
                level = name.rsplit("/", 1)[-1]
                check(z.read(item) == (ROOT / "data/levels" / level).read_bytes(), f"level {level} drift")
                levels.add(level)
        check(levels == {f"{n:02d}.json" for n in range(1, 163)}, "expected 162 original level files")
        assets = inspect_assets(z, is_bundle)
        dex = inspect_dex(z, is_bundle)
        profiles = {}
        if not debug:
            directory = "BUNDLE-METADATA/com.android.tools.build.profiles/" if is_bundle else "assets/dexopt/"
            for name in ("baseline.prof", "baseline.profm"):
                check(directory + name in z.namelist(), "missing Android startup profile")
                profiles[name] = hashlib.sha256(z.read(directory + name)).hexdigest()
    expected = {f"{abi}/{lib}" for abi in ABIS for lib in ("libc++_shared.so", "libgodot_android.so")}
    check(set(native) == expected, "native library inventory")
    check(debug or plugins == {AGP}, "unexpected Android Gradle Plugin in release package")
    return {"bytes": path.stat().st_size, "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "levels": len(levels), "libraries": native, "debug": debug, "agp": sorted(plugins),
            "assets": assets, "dex": dex, "startup_profiles": profiles}


def inspect_aab(path, test_only):
    cmd = bundletool()
    run(*cmd, "validate", f"--bundle={path}")
    config = json.loads(run(*cmd, "dump", "config", f"--bundle={path}"))
    prefs = config["optimizations"]["uncompressNativeLibraries"]
    check(prefs["enabled"] and prefs["alignment"] == "PAGE_ALIGNMENT_16K", "bundle alignment request")
    xml = run(*cmd, "dump", "manifest", f"--bundle={path}", "--module=base")
    manifest = ElementTree.fromstring(xml)
    sdk, app = manifest.find("uses-sdk"), manifest.find("application")
    check(manifest.get("package") == PACKAGE and manifest.get(ANDROID+"versionCode") == str(CODE)
          and manifest.get(ANDROID+"versionName") == VERSION, "AAB identity")
    check(sdk.get(ANDROID+"minSdkVersion") == "24" and sdk.get(ANDROID+"targetSdkVersion") == "36"
          and manifest.get(ANDROID+"compileSdkVersion") == "36", "AAB SDKs")
    check(not any(e.tag.startswith("uses-permission") for e in manifest), "unexpected AAB permissions")
    check(app.find("profileable") is None and app.get(ANDROID+"allowBackup") == "false"
          and app.get(ANDROID+"extractNativeLibs") == "false", "AAB release attributes")
    for key in ("debuggable", "testOnly", "requestLegacyExternalStorage"):
        check(app.get(ANDROID+key, "false") == "false", f"unexpected AAB attribute {key}")
    check(any(a.get(ANDROID+"screenOrientation") in ("1", "portrait") for a in app.findall("activity")),
          "expected portrait activity")
    jar = run("jarsigner", "-J-Duser.language=en", "-verify", path)
    check("jar verified." in jar and not any(warning in jar.lower() for warning in (
        "unsigned entries", "has expired", "not yet valid", "disabled algorithm", "treated as unsigned")),
        "AAB JAR signature")
    cert = run("keytool", "-J-Duser.language=en", "-printcert", "-jarfile", path)
    fingerprint = certificate_digest(cert, test_only)
    report = inspect_zip(path)
    report.update(signer=fingerprint, signing="TEST ONLY" if test_only else "upload",
                  bundle_alignment=prefs["alignment"], bundletool=BUNDLETOOL, jarsigner=True,
                  bundletool_validate=True, profileable=False, allow_backup=False)
    return report


def inspect_apk(path, debug=False, test_only=False):
    sdk = BT / ("aapt.exe" if os.name == "nt" else "aapt")
    info = run(sdk, "dump", "badging", path)
    check(f"name='{PACKAGE}' versionCode='{CODE}' versionName='{VERSION}'" in info, "APK identity")
    check("sdkVersion:'24'" in info and "targetSdkVersion:'36'" in info and "compileSdkVersion='36'" in info,
          "APK SDKs")
    check("uses-permission" not in info and ("application-debuggable" in info) == debug,
          "APK permissions/debug flag")
    attrs = run(sdk, "dump", "xmltree", path, "AndroidManifest.xml")
    check(debug or "E: profileable" not in attrs, "APK profiling enabled")
    sign = run("java", "-Duser.language=en", "-jar", BT / "lib/apksigner.jar",
               "verify", "--print-certs", path)
    fingerprint = re.findall(r"certificate SHA-256 digest: ([A-Fa-f0-9]{64})", sign)
    check(len(fingerprint) == 1 and ("test only" in sign.lower()) == test_only, "APK signer mismatch")
    if test_only:
        check(re.search(rf"(?m)^Signer #1 certificate DN:\s*CN={re.escape(TEST_NAME)}\s*$", sign),
              "unexpected TEST ONLY APK signer")
    if not debug and not test_only:
        check("android debug" not in sign.lower() and fingerprint[0].lower() == upload_pin(),
              "APK upload certificate mismatch")
    align = BT / ("zipalign.exe" if os.name == "nt" else "zipalign")
    run(align, "-c", "-P", "16", "4", path)
    report = inspect_zip(path, debug)
    report.update(signer=fingerprint[0].lower(), zipalign=True, apksigner=True,
                  signing="debug" if debug else "TEST ONLY" if test_only else "upload")
    return report


def verify(bundle=None, apk=None, test_only=False, debug=False):
    check(bundle or apk, "no Android package provided")
    check(not debug or (apk and not bundle and not test_only), "debug mode expects only a debug APK")
    for path in (bundle, apk):
        if path:
            check(("TEST-ONLY" in path.name.upper()) == test_only, "test package naming mismatch")
    if not test_only and not debug:
        upload_pin()
    report = {"package": PACKAGE, "version": VERSION, "code": CODE, "candidate": CANDIDATE, "min_sdk": 24,
              "target_sdk": 36, "compile_sdk": 36, "permissions": []}
    if bundle:
        report["aab"] = inspect_aab(bundle, test_only)
    if apk:
        report["apk"] = inspect_apk(apk, debug, test_only)
    if bundle and apk and not debug:
        check(report["apk"]["signer"] == report["aab"]["signer"], "test signing certificate mismatch")
        for section in ("dex", "assets", "startup_profiles"):
            check(report["apk"][section] == report["aab"][section], f"bundle and APK differ in {section}")
        for name, lib in report["aab"]["libraries"].items():
            check(lib["sha256"] == report["apk"]["libraries"][name]["sha256"], "native library mismatch")
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bundle", type=Path)
    parser.add_argument("--apk", type=Path)
    parser.add_argument("--test-only", action="store_true")
    parser.add_argument("--debug", action="store_true")
    options = parser.parse_args()
    if not options.bundle and not options.apk:
        parser.error("supply --bundle and/or --apk")
    try:
        print(json.dumps(verify(**vars(options)), indent=2))
    except RuntimeError as exc:
        raise SystemExit(str(exc)) from None
