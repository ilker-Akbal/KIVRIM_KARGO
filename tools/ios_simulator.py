"""Drive only newly created CoreSimulator devices. No signing or account access."""
import hashlib
import json
import math
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tempfile
import time
import uuid
import zlib

IOS_VERSION = "1.0.0"
LEVELS = (1, 6, 37, 54, 108, 153, 162)
LABELS = [f"{lang}-{level:03d}" for lang in ("tr", "en") for level in LEVELS]
LABELS += [f"{lang}-xl-{level}" for lang in ("tr", "en") for level in ("054", "153")]
DEVICES = {"iphone": (r"iPhone (?:16|17|18) Pro Max", (1320, 2868)),
           "ipad": (r"iPad Pro \(?13-inch\)? \(M[45]\)", (2064, 2752))}


class CheckError(Exception):
    pass


def check(ok, message):
    if not ok:
        raise CheckError(message)


def run(label, *cmd, timeout=90):
    # Do not echo subprocess arguments, raw Godot output or build settings.
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, errors="replace", timeout=timeout)
    except (OSError, subprocess.TimeoutExpired):
        raise CheckError(f"{label} unavailable or timed out") from None
    if result.returncode and label == "Xcode simulator build":
        # Only known diagnostic phrases, never echo a path, environment setting or arbitrary error text.
        output = result.stderr + "\n" + result.stdout
        known = ("Undefined symbols for architecture arm64", "Undefined symbol: _main",
                 "building for iOS Simulator, but linking in object file built for iOS",
                 "found architecture 'x86_64', required architecture 'arm64'", "library not found",
                 "framework not found", "Command SwiftCompile failed", "Command CompileAssetCatalog",
                 "No space left on device", "Multiple commands produce", "missing required module",
                 "unable to open dependencies file", "Could not build module", "linker command failed")
        matches = [text for text in known if text.lower() in output.lower()]
        if matches:
            raise CheckError(f"{label} failed ({result.returncode}) · " + " · ".join(matches))
    check(result.returncode == 0, f"{label} failed ({result.returncode})")
    if label.startswith(("Godot", "Xcode")):
        # The editor can exit successfully even after reporting export errors.
        output = re.sub(r"\x1b\[[0-9;]*m", "", result.stderr + "\n" + result.stdout)
        failure = re.search(r"(?im)\b(?:error\s*:|export (?:of [^\n]* )?failed\b|build failed\b)", output)
        check(not failure, label + " reported an error despite zero exit")
    return result.stdout.strip()


def screenshot_size(path, native=False):
    """Require intact PNG, 8-bit RGB and no transparency on store candidates."""
    blob = path.read_bytes()
    check(blob.startswith(b"\x89PNG\r\n\x1a\n"), "PNG signature")
    pos, dimensions, payload = 8, None, False
    while pos + 12 <= len(blob):
        size, tag = struct.unpack_from(">I4s", blob, pos)
        end = pos + 8 + size
        check(end + 4 <= len(blob), "Truncated PNG")
        check(zlib.crc32(blob[pos + 4:end]) == struct.unpack_from(">I", blob, end)[0], "PNG CRC")
        if tag == b"IHDR":
            check(pos == 8 and size == 13, "PNG IHDR")
            w, h, depth, mode = struct.unpack_from(">IIBB", blob, pos + 8)
            check(w and h and (native or (depth, mode) == (8, 2)), "Expected RGB8 without alpha")
            dimensions = (w, h)
        if tag == b"IDAT" and size:
            payload = True
        check(native or tag != b"tRNS", "PNG transparency")
        pos = end + 4
        if tag == b"IEND":
            check(dimensions and payload and size == 0 and pos == len(blob), "Incomplete PNG")
            return dimensions
    raise CheckError("Missing PNG end")


def write_report(folder, report):
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "report.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    lines = []
    for path in sorted(folder.rglob("*")):
        if path.is_file() and path.name != "SHA256SUMS":
            lines.append(f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.relative_to(folder).as_posix()}")
    (folder / "SHA256SUMS").write_text("\n".join(lines) + "\n", encoding="utf-8")
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as summary:
            summary.write(f"### iOS · {report['status']}\n\n")
            for kind, item in report["devices"].items():
                summary.write(f"- {kind} · {item['status']}\n")


def choose_device(inventory, kind):
    regex, _ = DEVICES[kind]
    devices = [d for d in inventory["devicetypes"] if re.fullmatch(regex, d["name"])]
    runtimes = [r for r in inventory["runtimes"] if r.get("isAvailable")
                and r["name"].startswith("iOS ") and int(r["version"].split(".")[0]) >= 27]
    for runtime in sorted(runtimes, key=lambda r: tuple(map(int, r["version"].split("."))), reverse=True):
        compatible = {d["identifier"] for d in runtime.get("supportedDeviceTypes", [])}
        for device in sorted(devices, key=lambda d: d["name"], reverse=True):
            if not compatible or device["identifier"] in compatible:
                return device, runtime
    raise CheckError(f"BLOCKED: required {kind} type or iOS 27+ simulator runtime absent")


def simctl(*args, timeout=120):
    # Spawned simulator services can inherit pipes. Wait only for simctl itself.
    label = "simctl " + args[0]
    start = time.monotonic()
    with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
        try:
            result = subprocess.run(["xcrun", "simctl", *args], stdout=out, stderr=err, timeout=timeout)
        except subprocess.TimeoutExpired:
            raise CheckError(f"{label} timed out after {timeout}s") from None
        except OSError:
            raise CheckError(f"{label} unavailable") from None
        if result.returncode:
            err.seek(0)
            stderr = err.read().decode("utf-8", "replace")
            codes = re.findall(r"\b(?:MIInstallerErrorDomain|IXUserPresentableErrorDomain|"
                               r"NSPOSIXErrorDomain|FBSOpenApplicationServiceErrorDomain|"
                               r"NSCocoaErrorDomain|IXErrorDomain)\b[, ]+(?:code=|Code=)?\d+", stderr)
            raise CheckError(f"{label} failed ({result.returncode}) " + " ".join(codes[:3]))
        if args[0] != "io":
            print(label, round(time.monotonic() - start, 1), "s", flush=True)
        out.seek(0)
        return out.read().decode("utf-8", "replace").strip()


def install(device, app, bundle, stage, evidence):
    """A timed-out client may leave a completed installation. Verify the actual payload."""
    start = time.monotonic()
    evidence["stage"] = stage
    print(stage, "free MiB", shutil.disk_usage(app).free // (1024**2), flush=True)
    for attempt in (1, 2):
        evidence[stage + "_attempts"] = attempt
        timed_out = False
        try:
            simctl("install", device, app, timeout=480)
        except CheckError as error:
            if "timed out" not in str(error):
                raise
            timed_out = True
            evidence[stage + "_timeout"] = True
        try:
            installed = Path(simctl("get_app_container", device, bundle, "app"))
            break
        except CheckError as error:
            if attempt != 1 or not timed_out or "NSPOSIXErrorDomain, code=2" not in str(error):
                raise
            print("Installation timed out and app is absent, retrying once", flush=True)
    check(installed.is_absolute() and installed.is_dir(), "No installed app container")
    pck = installed / "KivrimKargo.pck"
    check(pck.is_file() and pck.read_bytes() == (app / pck.name).read_bytes(),
          "Installed simulator PCK mismatch")
    evidence[stage + "_seconds"] = round(time.monotonic() - start, 1)


def validate_marker(data, expected):
    check(data["label"] == expected and data["engine"] == "4.7.2" and data["app_version"] == IOS_VERSION
          and data["arch"] == "arm64" and data["renderer"] == "gl_compatibility",
          "Unexpected Godot runtime, architecture or renderer")
    check(data["checks"] > 0 and data["earned"] == 1, "Invalid test or reward count")
    if expected == "saved":
        check(data["level"] == data["moves"] == 1, "Invalid first win")
    elif expected in LABELS:
        large = "-xl-" in expected
        check(data["language"] == expected[:2] and data["level"] == int(expected[-3:])
              and data["moves"] == 0 and data["text_size"] == (2 if large else 0)
              and data["contrast"] is large and data["animations"] is not large,
              "Unexpected board, language or accessibility settings for " + expected)
        for key in ("safe_width", "safe_height", "board_width", "min_button"):
            check(math.isfinite(data[key]) and data[key] > 0, "Invalid geometry for " + expected)
        check(data["board_width"] <= data["safe_width"] + 1, "Board exceeds safe area")


def wait_marker(container, expected):
    # Only a fresh test installation in this run's new simulator can write here.
    deadline = time.monotonic() + 75
    while time.monotonic() < deadline:
        for marker in container.rglob("kk-ios-status.json"):
            data = json.loads(marker.read_text(encoding="utf-8"))
            check(data["label"] != "failed", f"Simulator assertion failed before {expected}")
            if data["label"] == expected:
                validate_marker(data, expected)
                return marker.parent, data
        time.sleep(0.25)
    raise CheckError("Timeout waiting for " + expected)


def native_shot(device, path, expected):
    # Preserve the simulator's display cutouts for comparison with the unmasked viewport.
    simctl("io", device, "screenshot", "--type=png", "--mask=black", path)
    check(screenshot_size(path, native=True) == expected, "Unexpected simulator screen size")
    return hashlib.sha256(path.read_bytes()).hexdigest()


def launch(device, bundle):
    response = simctl("launch", device, bundle)
    pid = re.search(r":\s*([1-9][0-9]*)$", response)
    check(pid, "Simulator launch did not return a process")
    return int(pid[1])


def exercise(device, app, probe, bundle, folder, kind, evidence):
    expected = DEVICES[kind][1]
    native = folder / "native"
    native.mkdir(parents=True)
    evidence["stage"] = "boot"
    simctl("bootstatus", device, "-b", timeout=360)
    # First boot can finish before the installation service is ready.
    evidence["stage"] = "application service"
    simctl("listapps", device, timeout=480)
    install(device, app, bundle, "game_install", evidence)
    evidence["stage"] = "game_launch"
    launch(device, bundle)
    time.sleep(15)
    native_seen = {native_shot(device, native / "normal-app.png", expected)}
    simctl("terminate", device, bundle)
    simctl("uninstall", device, bundle)
    evidence["normal_app"] = "launched"
    install(device, probe, bundle, "probe_install", evidence)
    evidence["stage"] = "probe_launch"
    first = launch(device, bundle)
    container = Path(simctl("get_app_container", device, bundle, "data"))
    check(container.is_absolute() and container.is_dir(), "Missing simulator data container")
    _, saved = wait_marker(container, "saved")
    evidence.update(renderer=saved["renderer"], engine=saved["engine"], app_version=saved["app_version"],
                    arch=saved["arch"], restart="PASS", first_win="PASS undo, hint and save")
    simctl("terminate", device, bundle)
    evidence["stage"] = "relaunch"
    check(launch(device, bundle) != first, "Expected a fresh process on relaunch")
    evidence["shots"] = {}
    seen = set()
    for label in LABELS:
        evidence["stage"] = label
        work, data = wait_marker(container, label)
        # The app holds the exact pose until the host takes an independent
        # native screenshot. Store candidates come from the live RGB viewport.
        native_digest = native_shot(device, native / (label + ".png"), expected)
        check(native_digest not in native_seen, "Repeated simulator image for " + label)
        native_seen.add(native_digest)
        image = work / (label + ".png")
        check(screenshot_size(image) == expected, "Viewport size mismatch")
        digest = hashlib.sha256(image.read_bytes()).hexdigest()
        check(digest not in seen, "Repeated viewport image")
        seen.add(digest)
        target = folder / ("accessibility" if "-xl-" in label else "candidates")
        target.mkdir(exist_ok=True)
        shutil.copyfile(image, target / image.name)
        # Retain only numeric geometry. Do not upload logs, saves or IDs.
        evidence["shots"][label] = {key: float(data[key]) for key in
                                    ("safe_width", "safe_height", "board_width", "min_button")}
        (work / (label + ".ack")).touch()
    _, done = wait_marker(container, "done")
    evidence.update(checks=int(saved["checks"]) + int(done["checks"]),
                    relaunch="PASS progress restored and 002 opened")
    evidence["manual"] = "NOT TESTED: audio listening, layout review, real window resizing and device"
    simctl("terminate", device, bundle)
    evidence["stage"] = "done"


def simulate(app, probe, bundle, out, report):
    inventory = json.loads(simctl("list", "--json"))
    existing = {d["udid"].lower() for group in inventory.get("devices", {}).values() for d in group}
    for kind in ("ipad", "iphone"):
        evidence = report["devices"][kind] = {"status": "NOT TESTED"}
        device = None
        try:
            model, runtime = choose_device(inventory, kind)
            evidence.update(model=model["name"], runtime=runtime["version"])
            print(kind, model["name"], "iOS", runtime["version"], flush=True)
            created = simctl("create", "KivrimQA-" + uuid.uuid4().hex[:10],
                             model["identifier"], runtime["identifier"])
            check(str(uuid.UUID(created)) == created.lower() and created.lower() not in existing,
                  "Expected a newly created simulator")
            device = created
            exercise(device, app, probe, bundle, out / kind, kind, evidence)
            evidence["status"] = "PASS simulator automation"
        except CheckError as error:
            evidence["status"] = str(error) if str(error).startswith("BLOCKED:") else f"FAIL: {error}"
        except Exception as error:
            # Malformed data, I/O or an unexpected error on one model should not
            # suppress the other model's test or disclose private paths.
            evidence["status"] = "FAIL: " + type(error).__name__
        finally:
            if device:
                try:
                    simctl("shutdown", device)
                except CheckError:
                    pass  # A failed boot may have left the new simulator off.
                try:
                    simctl("delete", device)
                except CheckError:
                    evidence["cleanup"] = "FAIL deleting temporary device"
                    if evidence["status"].startswith("PASS"):
                        evidence["status"] = "FAIL: simulator cleanup"
        folder = out / kind
        folder.mkdir(parents=True, exist_ok=True)
        (folder / "report.json").write_text(json.dumps(evidence, indent=2) + "\n", encoding="utf-8")
        print(kind, evidence["status"])
    check(all(d["status"].startswith("PASS") for d in report["devices"].values()),
          "Simulator coverage incomplete, see separate device results")
