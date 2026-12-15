"""Separate, instrumented Android lab probe. Never add its frames to acceptance results."""
import argparse
import math
import shlex
import statistics
import time

import measure

P = measure.PACKAGE
shell = measure.shell


def snapshot(pid):
    command = f'for f in /proc/{pid}/task/*; do echo "${{f##*/}} $(cat $f/schedstat) $(cat $f/comm)"; done'
    raw = shell("run-as", P, "sh", "-c", shlex.quote(command))
    result = {}
    for entry in raw.splitlines():
        row = entry.split(maxsplit=4)
        if len(row) == 5 and all(s.isdigit() for s in row[:4]):
            result[row[0]] = (int(row[1]), int(row[2]), row[4])
    return result


def present(name):
    raw = shell("dumpsys", "SurfaceFlinger", "--latency", shlex.quote(name))
    rows = [row.split() for row in raw.splitlines() if len(row.split()) == 3]
    actual = [int(r[1]) for r in rows if r[1].isdigit() and 0 < int(r[1]) < 2**63-1]
    delta = sorted((b-a)/1e6 for a, b in zip(actual, actual[1:]) if b > a)
    if delta:
        print("SurfaceFlinger", len(delta), "median_ms", round(statistics.median(delta), 3),
              "p95_ms", round(delta[math.ceil(.95*len(delta))-1], 3), "max_ms", round(max(delta), 3))
    else:
        print("No usable presentation timestamps")


def probe():
    if shell("getprop", "ro.kernel.qemu") != "1":
        raise SystemExit("Use the dedicated lab emulator")
    print(shell("wm", "size"), shell("wm", "density"))
    shell("am", "force-stop", P)
    try:
        print(shell("am", "start", "-W", "-n", P + "/com.godot.game.GodotAppLauncher"))
        time.sleep(7)
        pid = shell("pidof", P)
        if not pid.isdigit():
            raise SystemExit("Lab not running")
        layers = shell("dumpsys", "SurfaceFlinger", "--list").splitlines()
        names = [s for s in layers if P in s and "SurfaceView" in s and "BLAST" in s]
        print("Matching SurfaceView count", len(names))
        first = snapshot(pid)
        t = time.monotonic()
        for index in range(3):
            if names:
                present(names[-1])
            if index != 2:
                time.sleep(9)
        last = snapshot(pid)
        print("sample_s", round(time.monotonic()-t, 2))
        deltas = []
        for tid in first.keys() & last.keys():
            start, stop = first[tid], last[tid]
            deltas.append(((stop[0]-start[0])/1e6, (stop[1]-start[1])/1e6, stop[2]))
        print("Matched threads", len(deltas))
        for cpu, wait, name in sorted(deltas, reverse=True)[:6]:
            print(name, "run_ms", round(cpu, 2), "ready_wait_ms", round(wait, 2))
        logs = shell("logcat", "-d", "--pid="+pid, "-s", "godot")
        for line in logs.splitlines():
            if "KKLAB" in line or "shader" in line.lower():
                print(line.split("godot")[-1].strip())
    finally:
        shell("am", "force-stop", P)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--serial", required=True)
    measure.options = cli.parse_args()
    probe()
