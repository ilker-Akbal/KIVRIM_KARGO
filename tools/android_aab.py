"""Build a Godot Android release bundle with an explicit signing mode. No uploads."""
import argparse
from contextlib import contextmanager
import json
import os
from pathlib import Path
import re
import secrets
import shutil
from tempfile import TemporaryDirectory
from zipfile import ZipFile

from android_verify import (
    AGP, ROOT, SCRATCH, OUT, SDK, CODE, PACKAGE, VERSION, CANDIDATE, TEST_NAME, SECRET_PREFIX, PASS_ENV,
    LAB_ENTRIES, bundletool, certificate_digest, check, run, upload_pin, verify,
)

TEMPLATE = ROOT / "android/build"
MANIFEST = TEMPLATE / "src/main/AndroidManifest.xml"
CONFIG = TEMPLATE / "config.gradle"
PREFIX = SECRET_PREFIX + "RELEASE_"


def artifact_names(test_only):
    stem = f"KivrimKargo-{VERSION}-{CANDIDATE}" + ("-TEST-ONLY" if test_only else "")
    suffixes = (".aab", "-universal.apk", "-checks.json") if test_only else (".aab", "-checks.json")
    return tuple(stem + suffix for suffix in suffixes)


def check_destinations(names):
    check(not any(os.path.lexists(OUT / name) for name in names),
          "Candidate output already exists. Preserve the verified files before rebuilding.")


def install_outputs(staging, names):
    """Link complete files on the same volume. Never replace an older artifact."""
    check_destinations(names)
    created = []
    try:
        for name in names:
            source, target = staging / name, OUT / name
            target.hardlink_to(source)
            created.append((source, target))
    except OSError:
        for source, target in reversed(created):
            if target.is_file() and not target.is_symlink() and target.samefile(source):
                target.unlink()
        raise RuntimeError("Candidate collision or output error. No previous file was replaced.") from None


def release_credentials():
    path, alias, password = (os.environ.get(PREFIX + name) for name in ("PATH", "USER", "PASSWORD"))
    check(path and alias and password, "RELEASE SIGNING BLOCKED: missing upload credentials")
    upload_pin()
    key = Path(path)
    check(key.is_absolute() and not path.startswith(("\\\\", "//")) and key.is_file()
          and re.fullmatch(r"[\w][\w. -]*", alias), "RELEASE SIGNING BLOCKED: invalid path or alias")
    for candidate in (key, key.resolve()):
        check(not candidate.is_relative_to(ROOT) and candidate.name.lower() != "debug.keystore"
              and not any(os.path.lexists(p / ".git") for p in candidate.parents),
              "RELEASE SIGNING BLOCKED: keep the dedicated upload key outside Git working trees")
    cert = run("keytool", "-J-Duser.language=en", "-list", "-v", "-keystore", key,
               "-alias", alias, "-storepass:env", PASS_ENV, extra_env={PASS_ENV: password})
    check("Entry type: PrivateKeyEntry" in cert, "RELEASE SIGNING BLOCKED: private key missing")
    certificate_digest(cert, False)
    return key, alias, password


def validate_preset():
    project = (ROOT / "project.godot").read_text("utf8")
    check(f'config/version="{VERSION}"' in project and 'run/main_scene="res://scenes/main.tscn"' in project,
          "Unexpected version or temporary laboratory scene")
    presets = (ROOT / "export_presets.cfg").read_text("utf8")
    chunks = re.split(r"(?m)^\[preset\.\d+\]\s*$", presets)
    config = next((p for p in chunks if 'name="Android AAB"' in p), "")
    lines = set(config.splitlines())
    required = {'platform="Android"', 'package/signed=false', 'gradle_build/use_gradle_build=true',
                'gradle_build/export_format=1', 'gradle_build/target_sdk="36"', 'gradle_build/min_sdk="24"',
                'gradle_build/compress_native_libraries=false', f'package/unique_name="{PACKAGE}"',
                f'version/name="{VERSION}"', f'version/code={CODE}'}
    check(required <= lines, "Android AAB preset mismatch")
    for entry in LAB_ENTRIES:
        check(not any(ROOT.glob(f"{entry}.*")), "Temporary laboratory or store scene detected")


@contextmanager
def temporary_edit(path, pattern, replacement):
    """Change exactly one matching field and restore the original bytes on every exit."""
    original = path.read_bytes()
    patched, count = re.subn(pattern, replacement, original)
    check(count == 1, f"Unexpected Godot 4.7.2 template in {path.name}")
    try:
        path.write_bytes(patched)
        yield
    finally:
        path.write_bytes(original)
        check(path.read_bytes() == original, f"Could not restore Android template {path.name}")


@contextmanager
def release_template():
    # Godot 4.7.2 enables shell profiling and ships AGP 8.6.1 (tested through
    # API 35). AGP 8.10 supports API 36 using Godot's existing Gradle wrapper.
    profile = (rb'<profileable\s+android:shell="true"\s+android:enabled="true"'
               rb'\s+tools:targetApi="29"\s*/>')
    plugin = rb"androidGradlePlugin:\s*'8\.6\.1'"
    with temporary_edit(CONFIG, plugin, f"androidGradlePlugin: '{AGP}'".encode("ascii")):
        with temporary_edit(MANIFEST, profile, b""):
            yield


def export_unsigned(godot, target):
    validate_preset()
    binary = shutil.which("java")
    check(binary, "JDK 17 required on PATH")
    env = {"JAVA_HOME": os.environ.get("JAVA_HOME") or str(Path(binary).resolve().parents[1]),
           "ANDROID_HOME": str(SDK), "ANDROID_SDK_ROOT": str(SDK),
           "JAVA_TOOL_OPTIONS": "-XX:ActiveProcessorCount=2 -Dorg.gradle.workers.max=2 -Dorg.gradle.daemon=false"}
    check(run(godot, "--version").startswith("4.7.2.stable"), "Expected Godot 4.7.2 stable")

    def export(dest, install=False):
        install_option = ["--install-android-build-template"] if install else []
        log = run(godot, "--headless", "--path", ROOT, *install_option,
                  "--export-release", "Android AAB", dest, extra_env=env, include_stderr=True)
        check(dest.is_file() and "ERROR:" not in log, "Godot Android release export failed")

    if not (TEMPLATE / "gradlew.bat").is_file():
        check(not TEMPLATE.exists(), "Unexpected Android template directory")
        # Installation requires an export in the Godot CLI. This first unsigned
        # artifact is confined to temporary storage and never delivered.
        export(target.with_name("install.aab"), install=True)
    check((ROOT / "android/.build_version").read_text().strip() == "4.7.2.stable",
          "Reinstall matching Godot Android template")
    with release_template():
        export(target)
    with ZipFile(target) as z:
        check(not any(n.upper().endswith((".SF", ".RSA", ".DSA", ".EC")) for n in z.namelist()),
              "Unexpected pre-signed AAB")


def sign(unsigned, signed, private_dir, test_only):
    if test_only:
        key = private_dir / "test-only.p12"
        alias = "testonly"
        password = secrets.token_urlsafe(32)
        run("keytool", "-genkeypair", "-noprompt", "-storetype", "PKCS12",
            "-keystore", key, "-storepass:env", PASS_ENV, "-alias", alias,
            "-keyalg", "RSA", "-keysize", "3072", "-validity", "365",
            "-dname", f"CN={TEST_NAME}", extra_env={PASS_ENV: password})
    else:
        key, alias, password = release_credentials()
    run("jarsigner", "-keystore", key, "-storepass:env", PASS_ENV, "-keypass:env", PASS_ENV,
        "-digestalg", "SHA-256",
        "-sigfile", "KIVRIM", "-signedjar", signed, unsigned, alias, extra_env={PASS_ENV: password})
    if not test_only:
        return None
    # bundletool accepts file: or literal pass:. Write only the disposable,
    # randomly generated password in the private temporary directory.
    password_file = private_dir / "test-only.pin"
    with password_file.open("x", encoding="ascii") as f:
        f.write(password + "\n")
    apks = signed.with_suffix(".apks")
    apk = signed.with_name(signed.stem + "-universal.apk")
    run(*bundletool(), "build-apks", f"--bundle={signed}", f"--output={apks}", "--mode=universal",
        f"--ks={key}", f"--ks-key-alias={alias}", f"--ks-pass=file:{password_file}")
    with ZipFile(apks) as z, z.open("universal.apk") as source, apk.open("xb") as dest:
        shutil.copyfileobj(source, dest)
    return apk


def build(godot, test_only):
    if not test_only:
        release_credentials()
    names = artifact_names(test_only)
    check_destinations(names)
    bundletool()
    OUT.mkdir(parents=True, exist_ok=True)
    SCRATCH.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=SCRATCH) as staging:
        unsigned = Path(staging) / "unsigned.aab"
        signed = Path(staging) / names[0]
        export_unsigned(godot, unsigned)
        print("Godot export and template restoration verified.", flush=True)
        with TemporaryDirectory(prefix="kivrim-sign-") as temp:
            check(not Path(temp).resolve().is_relative_to(ROOT), "Private temp directory inside project")
            apk = sign(unsigned, signed, Path(temp), test_only)
        check(not Path(temp).exists(), "Private temporary directory cleanup failed")
        result = verify(signed, apk, test_only)
        report = Path(staging) / names[-1]
        report.write_text(json.dumps(result, indent=2) + "\n", encoding="utf8")
        install_outputs(Path(staging), names)
        print(f"Verified {signed.name} — {result['aab']['bytes']} bytes. See {report.name}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--test-only", action="store_true", help="Disposable key and universal test APK")
    mode.add_argument("--release", action="store_true", help="Use externally provisioned upload credentials")
    mode.add_argument("--check-upload-key", action="store_true", help="Verify a pinned private entry without building")
    parser.add_argument("--godot", default="Godot_v4.7.2-stable_win64_console.exe")
    args = parser.parse_args()
    try:
        if args.check_upload_key:
            release_credentials()
            print("Private entry and trusted upload fingerprint match. No build or upload performed.")
        else:
            build(args.godot, args.test_only)
    except RuntimeError as exc:
        raise SystemExit(str(exc)) from None
