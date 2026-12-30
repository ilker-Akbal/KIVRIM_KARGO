"""Summarize only the lab process from two local Perfetto traces."""
import argparse
import hashlib
from pathlib import Path
import re
import subprocess

# The Windows v59.1 hash is published in https://get.perfetto.dev/trace_processor
DIGEST = "3acc5aca1c764541033a82ba3bb0a47524b5c3c0aa194eea8d9a7b0cdb346bdc"


def query(folder, branch, processor):
    def read(suffix):
        return (folder/(branch+suffix)).read_text(encoding="ascii").strip()

    pid = read(".pid")
    if not re.fullmatch("[0-9]+", pid):
        raise ValueError("Invalid lab PID")
    values = []
    for row in read(".markers").splitlines():
        match = re.fullmatch(
            r"\s*(\d+)\.(\d{6})\s+(\d+)\s+\d+ I godot\s*: KKLAB ([KNM]) frames=(\d+) duration_us=(\d+) events=(\d+)", row)
        if not match or match[3] != pid:
            raise ValueError("Log marker does not match captured process")
        label = match[4]
        if int(match[7]) != {"K": 0, "N": 11, "M": 9}[label] or int(match[5]) < 1:
            raise ValueError("Unexpected action sequence")
        epoch = int(match[1]+match[2])*1000
        duration = int(match[6])*1000
        values.append((label, epoch, duration))
    if [v[0] for v in values] != list("KNM") or any(
            b[1]-b[2] <= a[1] for a, b in zip(values, values[1:])):
        raise ValueError("Invalid lab time windows")
    statements = ", ".join(f"('{name}',{stop},{width})" for name, stop, width in values)
    sql = Path(__file__).with_name("lab_trace.sql").read_text(encoding="utf8")
    sql = sql.replace("__PID__", pid).replace("__VALUES__", statements)
    trace = folder/(branch+".pftrace")
    print(branch, hashlib.sha256(trace.read_bytes()).hexdigest())

    def run(query):
        query = "\n".join(line for line in query.splitlines() if not line.startswith("--"))
        result = subprocess.run([str(processor), "query", str(trace), query],
                                text=True, encoding="utf8", capture_output=True, timeout=60)
        if result.returncode:
            raise RuntimeError(result.stderr[-600:])
        print(result.stdout.strip())
        return result.stdout

    output = run(sql)
    if not all(re.search(r"\|\s*"+label+r"\s*\|\s*GLThread\s*\|", output) for label in "KNM"):
        raise ValueError("Missing or truncated GLThread interval")
    run("SELECT name, value FROM stats WHERE severity='data_loss' AND value>0")
    run("SELECT jank_type, count(*) AS slices FROM actual_frame_timeline_slice JOIN process USING(upid) "
        f"WHERE pid={pid} AND process.name='com.kivrimkargo.lab.benchmark' GROUP BY jank_type")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("folder", type=Path)
    cli.add_argument("processor", type=Path)
    args = cli.parse_args()
    tool = args.processor.resolve(strict=True)
    if hashlib.sha256(tool.read_bytes()).hexdigest() != DIGEST:
        cli.error("Expected the approved Perfetto v59.1 Windows binary")
    for letter in "AB":
        query(args.folder, letter, tool)
