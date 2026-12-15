"""Validate KIVRIM KARGO Android packages offline after fetching pinned bundletool."""
import argparse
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

ROOT = Path(__file__).resolve().parents[1]
SCRATCH = ROOT / "build/scratch/phase6/android"
OUT = ROOT / "build/android"
PACKAGE = "com.kivrimkargo.game"
VERSION = "0.6.0"
CODE = 6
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


def check(condition, message):
    if not condition:
        raise RuntimeError(message)


def run(program, *args, extra_env=None, include_stderr=False):
    """Keep release credentials away from Godot, Gradle, logs and diagnostics."""
    env = {k: v for k, v in os.environ.items() if not k.upper().startswith(SECRET_PREFIX)}
    env.update(extra_env or {})
    result = subprocess.run([program, *args], capture_output=True, stdin=subprocess.DEVNULL,
                            cwd=ROOT, env=env, timeout=1200)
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


def inspect_zip(path, debug=False):
    is_bundle = path.suffix == ".aab"
    native = {}
    levels = set()
    plugins = set()
    with ZipFile(path) as z, path.open("rb") as stream:
        check(z.testzip() is None and len(z.namelist()) == len(set(z.namelist())), "ZIP integrity")
        for item in z.infolist():
            name = item.filename
            check(not re.search(r"(?i)(^|/assets/|^assets/)(tests?|tools|docs|build)/|kivrim_(empty|benchmark|gallery|store)|"
                                r"\.(jks|keystore|p12|pfx|pem|mobileprovision)$|export_credentials\.cfg", name),
                  "test or private files in package")
            if name.endswith("/app-metadata.properties"):
                version = re.search(r"(?m)^androidGradlePluginVersion=(\S+)", z.read(item).decode("utf8"))
                check(version, "missing AGP version in package metadata")
                plugins.add(version[1])
            if name.endswith(".so"):
                prefix, abi, lib = name.rsplit("/", 2)
                check(abi in ABIS and prefix == ("base/lib" if is_bundle else "lib"),
                      "unexpected ABI path")
                segments = elf_alignments(z.read(item), abi)
                offset = None
                check(is_bundle or debug or item.compress_type == ZIP_STORED, "compressed native release APK library")
                if not is_bundle and item.compress_type == ZIP_STORED:
                    offset = zip_payload_offset(stream, item)
                    check(offset % 16384 == 0, f"{abi} native APK ZIP alignment")
                native[abi + "/" + lib] = {"load": segments, "zip_offset": offset,
                                           "compressed": item.compress_type != ZIP_STORED}
            if re.search(r"(^|/)assets/data/levels/[^/]+\.json$", name):
                level = name.rsplit("/", 1)[-1]
                check(z.read(item) == (ROOT / "data/levels" / level).read_bytes(), f"level {level} drift")
                levels.add(level)
        check(levels == {f"{n:02d}.json" for n in range(1, 163)}, "expected 162 original level files")
        required = ["project.binary", "scenes/main.tscn.remap", "scripts/core/rules.gdc",
                    "assets/OFL-Nunito.txt", "assets/LICENSE-Godot.txt"]
        check(all(any(n.endswith("assets/" + file) for n in z.namelist()) for file in required),
              "game asset or license missing")
    expected = {f"{abi}/{lib}" for abi in ABIS for lib in ("libc++_shared.so", "libgodot_android.so")}
    check(set(native) == expected, "native library inventory")
    check(debug or plugins == {AGP}, "unexpected Android Gradle Plugin in release package")
    return {"bytes": path.stat().st_size, "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "levels": len(levels), "libraries": native, "debug": debug, "agp": sorted(plugins)}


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
    check("jar verified." in jar and "unsigned entries" not in jar.lower(), "AAB JAR signature")
    cert = run("keytool", "-J-Duser.language=en", "-printcert", "-jarfile", path)
    fingerprint = re.search(r"SHA256:\s*([A-Fa-f0-9:]{95})", cert)
    check(fingerprint and ("TEST ONLY" in cert) == test_only and "Android Debug" not in cert,
          "incorrect upload certificate class")
    report = inspect_zip(path)
    report.update(signer=fingerprint[1].replace(":", "").lower(), signing="TEST ONLY" if test_only else "upload",
                  bundle_alignment=prefs["alignment"], bundletool=BUNDLETOOL)
    return report


def inspect_apk(path, debug=False):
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
    fingerprint = re.search(r"certificate SHA-256 digest: ([A-Fa-f0-9]{64})", sign)
    check(fingerprint, "APK signature digest missing")
    align = BT / ("zipalign.exe" if os.name == "nt" else "zipalign")
    run(align, "-c", "-P", "16", "4", path)
    report = inspect_zip(path, debug)
    report.update(signer=fingerprint[1].lower(), zipalign=True)
    return report


def verify(bundle=None, apk=None, test_only=False, debug=False):
    report = {"package": PACKAGE, "version": VERSION, "code": CODE, "min_sdk": 24,
              "target_sdk": 36, "compile_sdk": 36, "permissions": []}
    if bundle:
        report["aab"] = inspect_aab(bundle, test_only)
    if apk:
        report["apk"] = inspect_apk(apk, debug)
    if bundle and apk and not debug:
        check(report["apk"]["signer"] == report["aab"]["signer"], "test signing certificate mismatch")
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
    print(json.dumps(verify(**vars(options)), indent=2))
