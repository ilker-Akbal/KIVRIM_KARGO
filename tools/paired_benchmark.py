"""Run the archived v6/v7 Android lab APKs serially, on a dedicated test AVD only."""
import argparse
import csv
import hashlib
import json
import re
import secrets
import shutil
import subprocess
import threading
import time
from pathlib import Path

import psutil
import measure
from android_probe import snapshot

ROOT = Path(__file__).resolve().parent.parent
LAB = measure.PACKAGE
A = ROOT / "build/scratch/phase6/benchmark-0.6.0.apk"
B = ROOT / "build/scratch/phase7/benchmark-0.7.0.apk"
SOURCES = {
    "A": (A, "0.6.0", "cffd3c37071e56b4af64590aee350b42fe508f89ba36e1ed44d96993b6732ca9"),
    "B": (B, "0.7.0", "56c64f6ccbf520ce25db5447d71cd558ee0db5e4d533bd3769ffb071c5640878"),
}
SIZES = {"720x1280": "320", "1080x1920": "480", "1080x2400": "480"}
shell = measure.shell


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def host_sampler(stop, dest):
    # No command lines, process names, usernames, window titles or PIDs are logged.
    with dest.open("x", newline="") as stream:
        write = csv.writer(stream)
        write.writerow(["elapsed_s", "cpu_pct", "avd_pct", "rest_pct", "peak_core_pct", "free_mib", "processes"])
        count = psutil.cpu_count()
        t0 = time.monotonic()
        last = t0
        prev = {}
        while True:
            counters = {}
            for proc in psutil.process_iter(["pid", "name", "cpu_times"]):
                name = (proc.info["name"] or "").lower()
                cpu = proc.info["cpu_times"]
                if cpu and name.startswith(("qemu-system", "emulator.exe")):
                    counters[proc.pid] = cpu.user + cpu.system
            cores = psutil.cpu_percent(percpu=True)
            now = time.monotonic()
            if last != t0:
                total = sum(cores)/len(cores)
                emulator = sum(max(0, v-prev.get(pid, v)) for pid, v in counters.items())*100/(now-last)/count
                write.writerow([round(now-t0, 2), round(total, 2), round(emulator, 2),
                                round(max(0, total-emulator), 2), max(cores),
                                psutil.virtual_memory().available//2**20, len(psutil.pids())])
                stream.flush()
            last = now
            prev = counters
            if stop.wait(2):
                return


def cached():
    return shell("run-as", LAB, "du", "-sk", "files/shader_cache").split()[0]


def prepare_lab():
    # Keep any previous outputs and lab-only saves under unique unused names.
    # A recycled PID or an old backup cannot silently supply a result.
    files = shell("run-as", LAB, "ls", "files").splitlines()
    require("minimal" not in files, "Unexpected diagnostic flag")
    nonce = secrets.token_hex(8)
    old = {"benchmark-only.json", "benchmark-only.json.bak", "benchmark-only.json.tmp",
           "performance.json", "warm.json"}
    for name in sorted(old.intersection(files)):
        shell("run-as", LAB, "mv", "-n", "files/"+name, "files/"+name+"."+nonce)
    require(old.isdisjoint(shell("run-as", LAB, "ls", "files").splitlines()), "Previous lab data")
    return cached() if "shader_cache" in files else "0"


def run_one(output, size, letter, slot):
    apk, version, sha = SOURCES[letter]
    tag = f"{size}-{slot}-{letter}"
    measure.options.version = version
    measure.digest = sha
    measure.expected = "(%s, %s)" % tuple(size.split("x"))
    print(time.strftime("%H:%M:%S"), tag, "install", flush=True)
    shell("am", "force-stop", LAB)
    result = measure.adb("install", "-r", "-d", "-t", "--no-streaming", str(apk))
    require("Success" in result, "No app removals allowed. Check the lab installation.")
    require("versionName=" + version in shell("dumpsys", "package", LAB), "Wrong installed version")
    require(size in shell("wm", "size") and SIZES[size] in shell("wm", "density"), "Size/DPI mismatch")
    meta = {"tag": tag, "source": letter, "order": slot, "version": version, "sha256": sha,
            "cache_before_kib": prepare_lab()}

    def finish(pid, launch, logs):
        # Read counters only after KKLAB DONE, before force-stop. This is a whole
        # process snapshot of live threads, not per-scenario timing.
        meta["am_ms"] = int(re.search(r"TotalTime:\s+(\d+)", launch)[1])
        meta["shader_recompiles_log"] = logs.count("Failed to load cached shader")
        meta["threads"] = [{"name": name, "cpu_ms": round(cpu/1e6, 3), "ready_ms": round(wait/1e6, 3)}
                           for cpu, wait, name in snapshot(pid).values()]
        meta["cache_after_kib"] = cached()
        thermal = re.search(r"Thermal Status:\s*(\d+)", shell("dumpsys", "thermalservice"))
        meta["guest_thermal"] = thermal[1] if thermal else None
        (output / (tag+".meta")).write_text(json.dumps(meta, indent=2), encoding="utf8")

    time.sleep(3)
    stop = threading.Event()
    thread = threading.Thread(target=host_sampler, args=(stop, output/(tag+".host")), daemon=True)
    thread.start()
    gpu = None
    try:
        with (output / (tag+".gpu")).open("x") as log:
            if shutil.which("nvidia-smi"):
                gpu = subprocess.Popen(["nvidia-smi", "--query-gpu=timestamp,utilization.gpu,temperature.gpu,clocks.current.graphics",
                                        "--format=csv,noheader,nounits", "-l", "1"], stdout=log)
            measure.pair(tag, finish)
    finally:
        stop.set()
        thread.join(5)
        if gpu:
            gpu.terminate()
            gpu.wait(10)
    print(time.strftime("%H:%M:%S"), tag, "verified", flush=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--serial", required=True)
    cli.add_argument("--out", type=Path, default=ROOT/"build/scratch/phase8/abba")
    cli.add_argument("--sizes", nargs="+", choices=list(SIZES), default=list(SIZES))
    cli.add_argument("--order", choices=["ABBA", "BAAB"], default="ABBA")
    cli.add_argument("--resume", action="store_true", help="Resume untouched slots on the same AVD")
    args = cli.parse_args()
    measure.options = args
    require(re.fullmatch(r"(?:emulator-|127\.0\.0\.1:)\d+", args.serial)
            and shell("getprop", "ro.kernel.qemu") == "1" and shell("getprop", "ro.boot.qemu.avd_name") == "Pixel_8"
            and shell("getprop", "ro.build.version.sdk") == "36", "Use a dedicated API 36 AVD")
    for path, _, sha in SOURCES.values():
        require(hashlib.sha256(path.read_bytes()).hexdigest() == sha, "Unexpected archived APK")
    args.out.mkdir(parents=True, exist_ok=args.resume)
    props = {p: shell("getprop", p) for p in ("ro.build.fingerprint", "ro.product.cpu.abi", "ro.hardware.egl")}
    props["page"] = shell("getconf", "PAGE_SIZE")
    props["cores"] = shell("getconf", "_NPROCESSORS_ONLN")
    props["hz"] = re.search(r"renderFrameRate ([\d.]+)", shell("dumpsys", "display"))[1]
    require(abs(float(props["hz"]) - 60) < .1, "Display mode changed")
    print(props, flush=True)
    meta = args.out/"environment.json"
    if args.resume:
        require(json.loads(meta.read_text(encoding="utf8")) == props, "Guest changed")
    else:
        meta.write_text(json.dumps(props, indent=2), encoding="utf8")
    original = {key: shell("wm", key).partition("Override "+key+": ")[2] or "reset" for key in ("size", "density")}
    try:
        for size in args.sizes:
            shell("wm", "size", size)
            shell("wm", "density", SIZES[size])
            time.sleep(3)
            for slot, letter in enumerate(args.order, 1):
                if args.resume:
                    tag = f"{size}-{slot}-{letter}"
                    files = [args.out / (tag+s) for s in (".json", "-warm.json", ".meta", ".gpu", ".host")]
                    if all(p.exists() for p in files):
                        continue
                    require(not any(p.exists() for p in files), "Partial run found. Inspect before continuing.")
                run_one(args.out, size, letter, slot)
    finally:
        shell("am", "force-stop", LAB)
        for key, value in original.items():
            shell("wm", key, value)


if __name__ == "__main__":
    main()
