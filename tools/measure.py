"""Measure an installed KIVRIM KARGO lab APK on one explicitly selected ADB target."""
import argparse
import hashlib
import json
import re
import subprocess
import time
from pathlib import Path

from stats import report

PACKAGE = "com.kivrimkargo.lab.benchmark"
SCENARIOS = set("ABCDEFGHIJK")


def adb(*args):
    out = subprocess.run(["adb", "-s", options.serial, *args], check=True,
                         capture_output=True, text=True, encoding="utf-8", timeout=45)
    return out.stdout.strip()


def shell(*args):
    return adb("shell", *args)


def pair(tag):
    path = options.out / tag
    if path.with_suffix(".json").exists() or (options.out / (tag + "-warm.json")).exists():
        raise FileExistsError(f"Choose a new prefix. Capture {tag} already exists.")
    shell("am", "force-stop", PACKAGE)
    started = shell("am", "start", "-W", "-n", PACKAGE + "/com.godot.game.GodotAppLauncher")
    if "Status: ok" not in started:
        raise RuntimeError(started)
    print(tag, started, flush=True)
    # Two passes at 60 Hz require approximately 80 s. Leave the test alone.
    time.sleep(86)
    pid = shell("pidof", PACKAGE)
    if not pid.isdigit():
        raise RuntimeError("Lab process exited.")
    for _ in range(72):
        messages = shell("logcat", "-d", "--pid=" + pid, "-s", "godot")
        if "KKLAB DONE" in messages:
            break
        time.sleep(6)
    else:
        raise TimeoutError("Missing KKLAB DONE")
    if "ERROR:" in messages or PACKAGE not in shell("dumpsys window | grep mCurrentFocus"):
        raise RuntimeError("Check the lab log and close any Android prompts before measuring.")
    pss = re.search(r"TOTAL PSS:\s+(\d+)", shell("dumpsys", "meminfo", PACKAGE))
    for suffix, filename, kind in [("", "performance.json", "cold"), ("-warm", "warm.json", "warm")]:
        result = json.loads(shell("run-as", PACKAGE, "cat", "files/" + filename))
        if result["pass"] != kind or set(result["scenarios"]) != SCENARIOS:
            raise ValueError("Incomplete capture")
        cases = result["scenarios"]
        if len(cases["J"]["level_us"]) != 20 or cases["F"]["events"] != 30 or cases["G"]["events"] != 60:
            raise ValueError("Missing navigation or level load events")
        if pss and kind == "warm":
            result["pair_end_pss_kib"] = int(pss[1])
        result["apk_sha256"] = digest
        output = options.out / f"{tag}{suffix}.json"
        output.write_text(json.dumps(result, separators=(",", ":")), encoding="utf-8")
        report(output)
    shell("am", "force-stop", PACKAGE)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--serial", required=True)
    cli.add_argument("--prefix", default="run", type=str)
    cli.add_argument("--runs", type=int, default=3)
    cli.add_argument("--out", type=Path, default=Path("build/scratch/phase5"))
    cli.add_argument("--apk", type=Path, default=Path("build/scratch/phase5/benchmark-0.5.0.apk"))
    options = cli.parse_args()
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", options.prefix) or options.runs < 1:
        cli.error("Choose a simple filename prefix and a positive run count.")
    options.out.mkdir(exist_ok=True, parents=True)
    digest = hashlib.sha256(options.apk.read_bytes()).hexdigest()
    print("APK SHA-256", digest)
    print(shell("wm", "size"), shell("wm", "density"))
    print(adb("install", "-r", "-t", "--no-streaming", str(options.apk)))
    for index in range(1, options.runs + 1):
        pair(f"{options.prefix}{index}")
