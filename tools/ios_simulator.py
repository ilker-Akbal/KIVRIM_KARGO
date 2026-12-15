"""Drive only newly created CoreSimulator devices. No signing or account access."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import time
import uuid
import zlib

LEVELS = (1, 6, 37, 54, 108, 153, 162)
LABELS = [f"{lang}-{level:03d}" for lang in ("tr", "en") for level in LEVELS]
LABELS += [f"{lang}-xl-{level}" for lang in ("tr", "en") for level in ("054", "153")]
DEVICES = {"iphone": (r"iPhone (?:16|17) Pro Max", (1320, 2868)),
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
    check(result.returncode == 0, f"{label} failed ({result.returncode})")
    if label.startswith("Godot"):
        check("ERROR:" not in result.stderr + result.stdout, label + " reported an error")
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
                and r["name"].startswith("iOS ") and int(r["version"].split(".")[0]) >= 26]
    for runtime in sorted(runtimes, key=lambda r: tuple(map(int, r["version"].split("."))), reverse=True):
        compatible = {d["identifier"] for d in runtime.get("supportedDeviceTypes", [])}
        for device in sorted(devices, key=lambda d: d["name"], reverse=True):
            if not compatible or device["identifier"] in compatible:
                return device, runtime
    raise CheckError(f"BLOCKED: required {kind} type or iOS 26+ simulator runtime absent")


def simctl(*args, timeout=90):
    return run(f"simctl {args[0]}", "xcrun", "simctl", *args, timeout=timeout)


def wait_marker(container, expected):
    # Only a fresh test installation in this run's new simulator can write here.
    deadline = time.monotonic() + 75
    while time.monotonic() < deadline:
        for marker in container.rglob("kk-ios-status.json"):
            data = json.loads(marker.read_text(encoding="utf-8"))
            check(data["label"] != "failed", f"Simulator assertion failed before {expected}")
            if data["label"] == expected:
                return marker.parent, data
        time.sleep(0.25)
    raise CheckError("Timeout waiting for " + expected)


def native_shot(device, path, expected):
    simctl("io", device, "screenshot", "--type=png", "--mask=ignored", path)
    check(screenshot_size(path, native=True) == expected, "Unexpected simulator screen size")


def exercise(device, app, probe, bundle, folder, kind, evidence):
    expected = DEVICES[kind][1]
    native = folder / "native"
    native.mkdir(parents=True)
    simctl("bootstatus", device, "-b", timeout=180)
    simctl("install", device, app)
    simctl("launch", device, bundle)
    time.sleep(5)
    native_shot(device, native / "normal-app.png", expected)
    simctl("terminate", device, bundle)
    simctl("uninstall", device, bundle)
    evidence["normal_app"] = "launched"
    simctl("install", device, probe)
    simctl("launch", device, bundle)
    container = Path(simctl("get_app_container", device, bundle, "data"))
    check(container.is_absolute() and container.is_dir(), "Missing simulator data container")
    wait_marker(container, "saved")
    simctl("terminate", device, bundle)
    simctl("launch", device, bundle)
    evidence["shots"] = {}
    seen = set()
    for label in LABELS:
        work, data = wait_marker(container, label)
        # The app holds the exact pose until the host takes an independent
        # native screenshot. Store candidates come from the live RGB viewport.
        native_shot(device, native / (label + ".png"), expected)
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
    evidence["checks"] = int(done["checks"])
    evidence["manual"] = "NOT TESTED: audio listening, layout review, real window resizing and device"
    simctl("terminate", device, bundle)


def simulate(app, probe, bundle, out, report):
    inventory = json.loads(simctl("list", "--json"))
    for kind in DEVICES:
        evidence = report["devices"][kind] = {"status": "NOT TESTED"}
        device = None
        try:
            model, runtime = choose_device(inventory, kind)
            evidence.update(model=model["name"], runtime=runtime["version"])
            created = simctl("create", "KivrimQA-" + uuid.uuid4().hex[:10],
                             model["identifier"], runtime["identifier"])
            check(re.fullmatch(r"[A-Fa-f0-9-]{36}", created), "Invalid simulator identifier")
            device = created
            exercise(device, app, probe, bundle, out / kind, kind, evidence)
            evidence["status"] = "PASS simulator automation"
        except CheckError as error:
            evidence["status"] = str(error)
        finally:
            if device:
                try:
                    simctl("shutdown", device)
                except CheckError:
                    pass  # A failed boot may have left the new simulator off.
                simctl("delete", device)
        print(kind, evidence["status"])
    check(all(d["status"].startswith("PASS") for d in report["devices"].values()),
          "Simulator coverage incomplete, see separate device results")
