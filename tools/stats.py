"""Summarize post-draw intervals without pooling different runs. No dependencies."""
import json
import math
import statistics
import sys
from pathlib import Path


def ms(values, quantile=.5):
    if not values:
        return "-"
    value = (statistics.median(values) if quantile == .5
             else sorted(values)[math.ceil(len(values) * quantile) - 1])
    return f"{value / 1000:.2f}"


def summary(sample):
    f = sample["frame_us"]
    assert f and min(f) > 0
    work = sample.get("process_us", [])
    events = sample.get("event_us", [])
    calls = sample.get("draw_calls", [])
    size = sample.get("static_bytes")
    start = sample.get("initial_bytes")
    return [len(f), f"{1e6 / statistics.mean(f):.2f}", ms(f), ms(f, .95), ms(f, .99),
            sum(t > 33_000 for t in f), sum(t > 50_000 for t in f), ms(f, 1),
            ms(work), ms(work, .95), statistics.median(calls) if calls else "-",
            len(events) if events else "-", ms(events), ms(events, .95),
            ms(sample.get("level_us", [])), f"{size / 2**20:.2f}" if size else "-",
            f"{(size-start)/1024:.1f}" if start else "-", sample.get("nodes", "-")]


HEADER = ("case N FPS median_ms p95_ms p99_ms over33 over50 max_ms process_ms "
          "process95_ms draws events event_ms event95_ms level_ms static_MiB delta_KiB nodes")


def report(path, table=False):
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    run = data.get("pass", "cold")
    startup = ms([data["startup_us"]]) if "startup_us" in data else "-"
    prefix = [path.stem, data["version"], run, data["resolution"], startup]
    if not table:
        print(*prefix[:3], data["renderer"], data["gpu"], data["resolution"],
              "startup ms", startup)
        print(HEADER)
    scenarios = data["scenarios"]
    if set("BCDE").issubset(scenarios):
        frames = [t for key in "BCDE" for t in scenarios[key]["frame_us"]]
        scenarios["B–E"] = {"frame_us": frames}
    for case, sample in scenarios.items():
        row = [case] + summary(sample)
        if table:
            print(*prefix, *row, sep="\t")
        else:
            print(*row)


if __name__ == "__main__":
    arguments = sys.argv[1:]
    tsv = "--tsv" in arguments
    if tsv:
        arguments.remove("--tsv")
        print("run", "version", "pass", "resolution", "startup_ms", *HEADER.split(), sep="\t")
    for name in arguments:
        report(Path(name), tsv)
