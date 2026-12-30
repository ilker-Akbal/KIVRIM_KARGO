"""Measure an installed KIVRIM KARGO lab APK on one explicitly selected ADB target."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import time
from pathlib import Path

from stats import report

PACKAGE = "com.kivrimkargo.lab.benchmark"
SCENARIOS = set("KNMBCDEFGJQ")


def adb(*args):
    target = ["adb", "-s", options.serial]
    for attempt in range(8):
        out = subprocess.run([*target, *args], capture_output=True, text=True,
                             encoding="utf-8", timeout=45)
        if out.returncode == 0:
            return out.stdout.strip()
        if attempt == 7 or not any(w in out.stderr.lower() for w in (
                "not found", "offline", "closed", "daemon", "device", "protocol fault", "connection reset")):
            raise RuntimeError(out.stderr or out.stdout or "ADB operation failed")
        time.sleep(2)
        try:
            subprocess.run([*target, "wait-for-device"], capture_output=True, timeout=12)
        except subprocess.TimeoutExpired:
            continue


def shell(*args):
    return adb("shell", *args)


def pair(tag, on_complete=None):
    path = options.out / tag
    if path.with_suffix(".json").exists() or (options.out / (tag + "-warm.json")).exists():
        raise FileExistsError(f"Choose a new prefix. Capture {tag} already exists.")
    shell("am", "force-stop", PACKAGE)
    started = shell("am", "start", "-W", "-n", PACKAGE + "/com.godot.game.GodotAppLauncher")
    if "Status: ok" not in started:
        raise RuntimeError(started)
    print(tag, started, flush=True)
    time.sleep(65)
    collect(tag, on_complete, started)


def collect(tag, on_complete=None, started=""):
    installed = shell("pm", "path", PACKAGE).splitlines()[0].removeprefix("package:")
    if shell("sha256sum", installed).split()[0].lower() != digest:
        raise ValueError("Installed lab APK hash mismatch")
    pid = shell("pidof", PACKAGE)
    if not pid.isdigit():
        raise RuntimeError("Lab process exited.")
    for _ in range(72):
        messages = shell("logcat", "-d", "--pid=" + pid, "-s", "godot")
        if "KKLAB DONE" in messages:
            break
        time.sleep(3)
    else:
        raise TimeoutError("Missing KKLAB DONE")
    if "ERROR:" in messages or "SCRIPT ERROR" in messages or PACKAGE not in shell("dumpsys window | grep mCurrentFocus"):
        raise RuntimeError("Check the lab log and close any Android prompts before measuring.")
    pss = re.search(r"TOTAL PSS:\s+(\d+)", shell("dumpsys", "meminfo", PACKAGE))
    if on_complete:
        on_complete(pid, started, messages)
    for suffix, filename, kind in [("", "performance.json", "cold"), ("-warm", "warm.json", "warm")]:
        result = json.loads(shell("run-as", PACKAGE, "cat", "files/" + filename))
        if result["pass"] != kind or set(result["scenarios"]) != SCENARIOS:
            raise ValueError("Incomplete capture")
        cases = result["scenarios"]
        if len(cases["J"]["level_us"]) != 20 or cases["F"]["events"] != 10 or cases["G"]["events"] != 20:
            raise ValueError("Missing navigation or level load events")
        if (cases["N"]["events"], cases["M"]["events"]) != (11, 9) or not all(
                c["verified"] for c in cases.values()):
            raise ValueError("Incomplete realistic play or browsing cycle")
        if result["resolution"] != expected or result["version"] != options.version:
            raise ValueError("Unexpected resolution or version")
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
    cli.add_argument("--recover", help="Collect a completed run after an ADB disconnect before any new launch")
    cli.add_argument("--version", default="0.7.0")
    cli.add_argument("--sizes", nargs="+", default=["720x1280","1080x1920","1080x2400"])
    cli.add_argument("--runs", type=int, default=3)
    cli.add_argument("--out", type=Path, default=Path("build/scratch/phase8"))
    cli.add_argument("--apk", type=Path, default=None)
    options = cli.parse_args()
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", options.prefix) or options.runs < 1:
        cli.error("Choose a simple filename prefix and a positive run count.")
    options.out.mkdir(exist_ok=True, parents=True)
    options.apk = options.apk or Path("build/scratch/phase8") / f"benchmark-{options.version}.apk"
    digest = hashlib.sha256(options.apk.read_bytes()).hexdigest()
    print("APK SHA-256", digest)
    print(shell("wm", "size"), shell("wm", "density"))
    if not options.serial.startswith("emulator-") or shell("getprop", "ro.kernel.qemu") != "1":
        cli.error("Only a dedicated emulator can be resized")
    if options.recover:
        if not re.fullmatch(r"[a-zA-Z0-9_-]+", options.recover):
            cli.error("Invalid recovery tag")
        expected = "(%s, %s)" % tuple(options.sizes[0].split("x"))
        collect(options.recover)
        raise SystemExit()
    print(adb("install", "-r", "-t", "--no-streaming", str(options.apk)))
    original = {k: (shell("wm", k).split("Override " + k + ": ")[-1]
                    if "Override" in shell("wm", k) else "reset") for k in ("size","density")}
    try:
        for size in options.sizes:
            if size not in {"720x1280", "1080x1920", "1080x2400"}:
                cli.error("Unknown test size")
            expected = "(%s, %s)" % tuple(size.split("x"))
            shell("wm", "size", size)
            shell("wm", "density", "320" if size.startswith("720") else "480")
            print(shell("wm","size"),shell("wm","density"),flush=True)
            time.sleep(3)
            for index in range(1, options.runs + 1):
                tag = f"{options.prefix}-{size}-{index}"
                with (options.out / (tag + ".gpu")).open("x") as gpu:
                    proc = None
                    if shutil.which("nvidia-smi"):
                        proc = subprocess.Popen(["nvidia-smi", "--query-gpu=timestamp,utilization.gpu,temperature.gpu,clocks.current.graphics",
                                                 "--format=csv,noheader,nounits", "-l", "1"], stdout=gpu)
                    try:
                        pair(tag)
                    finally:
                        if proc:
                            proc.terminate()
                            proc.wait(10)
    finally:
        for key, value in original.items():
            shell("wm", key, value)
