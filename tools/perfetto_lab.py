"""Separate diagnostic. Only the disposable Pixel 8 AVD and the two pinned lab apps."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import secrets
import subprocess
import time

import measure
from paired_benchmark import LAB, ROOT, SIZES, SOURCES, prepare_lab, require, shell

TRACE = """
buffers { size_kb: 65536 fill_policy: RING_BUFFER }
duration_ms: 32000
data_sources { config {
  name: "linux.ftrace"
  ftrace_config {
    compact_sched { enabled: true }
    ftrace_events: "sched/sched_switch"
    ftrace_events: "sched/sched_waking"
    ftrace_events: "sched/sched_wakeup_new"
    ftrace_events: "sched/sched_process_exit"
    ftrace_events: "task/task_newtask"
    ftrace_events: "task/task_rename"
  }
} }
data_sources { config { name: "linux.process_stats" process_stats_config { scan_all_processes_on_start: true } } }
data_sources { config { name: "android.surfaceflinger.frametimeline" } }
data_sources { config { name: "android.log" android_log_config { filter_tags: "godot" } } }
"""
CONTROL = "com.kivrimkargo.lab.control"


def install(apk, package):
    sha = hashlib.sha256(apk.read_bytes()).hexdigest()
    flags = ["-d"] if package == LAB else []
    require("Success" in measure.adb("install", "-r", "-t", *flags, "--no-streaming", str(apk)), "Install")
    path = shell("pm", "path", package).splitlines()[0].removeprefix("package:")
    require(shell("sha256sum", path).split()[0] == sha, "APK identity")
    return sha


def launch(name):
    result = shell("am", "start", "-W", "-n", name + "/com.godot.game.GodotAppLauncher")
    require("Status: ok" in result, "Launch failed")
    pid = shell("pidof", name)
    require(pid.isdigit(), "Missing lab process")
    return pid


def control_test(out):
    path = ROOT/"build/scratch/phase8/control-0.7.0.apk"
    sha = install(path, CONTROL)
    for size, density in SIZES.items():
        shell("wm", "size", size)
        shell("wm", "density", density)
        time.sleep(3)
        shell("am", "force-stop", CONTROL)
        pid = launch(CONTROL)
        time.sleep(18)
        for _ in range(15):
            logs = shell("logcat", "-d", "--pid="+pid, "-s", "godot")
            if "KKCONTROL DONE" in logs:
                break
            time.sleep(2)
        require("KKCONTROL DONE" in logs and "ERROR:" not in logs, "Incomplete diagnostic")
        require(CONTROL in shell("dumpsys window | grep mCurrentFocus"), "Check immersive prompt outside run")
        result = json.loads(shell("run-as", CONTROL, "cat", "files/control.json"))
        require(result["resolution"] == "(%s, %s)" % tuple(size.split("x")) and
                result["renderer"] == "gl_compatibility", "Diagnostic environment")
        require(set(result["scenarios"]) == {"empty_1", "empty_2", "pixel_1", "pixel_2"}, "Controls")
        import stats
        for label, item in result["scenarios"].items():
            require(len(item["frame_us"]) == len(item["draw_calls"]) == 180, "Length")
            print(size, label, stats.summary(item)[:11], flush=True)
        result["apk_sha256"] = sha
        (out/(size+".json")).write_text(json.dumps(result), encoding="utf8")
        shell("am", "force-stop", CONTROL)


def trace_one(out, letter):
    apk, version, digest = SOURCES[letter]
    require(hashlib.sha256(apk.read_bytes()).hexdigest() == digest, "Unexpected benchmark APK")
    shell("am", "force-stop", LAB)
    install(apk, LAB)
    prepare_lab()
    time.sleep(3)
    remote = "/data/misc/perfetto-traces/kk-"+secrets.token_hex(8)+".pftrace"
    capture = subprocess.Popen(["adb", "-s", measure.options.serial, "shell", "-T", "perfetto",
                                "--txt", "-c", "-", "-o", remote], stdin=subprocess.PIPE,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    capture.stdin.write(TRACE.encode("ascii"))
    capture.stdin.close()
    time.sleep(2)
    require(capture.poll() is None, "Perfetto did not start: "+capture.stderr.read(300).decode() if
            capture.poll() is not None else "")
    pid = launch(LAB)
    print("Tracing", version, flush=True)
    require(capture.wait(70) == 0, "Perfetto failed")
    logs = shell("logcat", "-b", "main", "-d", "-v", "epoch", "-v", "usec", "--pid="+pid, "-s", "godot")
    require("KKLAB N " in logs and "KKLAB M " in logs and "ERROR:" not in logs, "Missing play or menu")
    markers = [line for line in logs.splitlines() if re.search("KKLAB [KNM] frames=", line)]
    require(len(markers) == 3, "Ambiguous lab timestamps")
    (out/(letter+".markers")).write_text("\n".join(markers)+"\n", encoding="ascii")
    shell("am", "force-stop", LAB)
    local = out/(letter+".pftrace")
    measure.adb("pull", remote, str(local))
    require(local.stat().st_size > 4096 and
            hashlib.sha256(local.read_bytes()).hexdigest() == shell("sha256sum", remote).split()[0],
            "Incomplete trace")
    (out/(letter+".pid")).write_text(pid, encoding="ascii")
    # Only the newly generated, verified trace in this temporary test AVD.
    shell("unlink", remote)
    print(letter, local.stat().st_size, "trace bytes", flush=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--serial", required=True)
    cli.add_argument("--out", type=Path, required=True)
    cli.add_argument("--mode", choices=["control", "trace"], required=True)
    args = cli.parse_args()
    measure.options = args
    require(re.fullmatch(r"(?:emulator-|127\.0\.0\.1:)\d+", args.serial)
            and shell("getprop", "ro.kernel.qemu") == "1" and shell("getprop", "ro.boot.qemu.avd_name") == "Pixel_8"
            and shell("getprop", "ro.build.version.sdk") == "36", "Use a dedicated API 36 emulator")
    args.out.mkdir(parents=True, exist_ok=False)
    original = {k: shell("wm", k).partition("Override "+k+": ")[2] or "reset" for k in ("size", "density")}
    try:
        if args.mode == "control":
            control_test(args.out)
        else:
            shell("wm", "size", "1080x1920")
            shell("wm", "density", "480")
            for letter in ("A", "B"):
                trace_one(args.out, letter)
    finally:
        shell("am", "force-stop", LAB if args.mode == "trace" else CONTROL)
        for k, v in original.items():
            shell("wm", k, v)


if __name__ == "__main__":
    main()
