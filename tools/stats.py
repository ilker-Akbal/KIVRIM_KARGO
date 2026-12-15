"""Summarize benchmark.gd captures, no third-party dependencies."""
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


def report(path):
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    print(data["version"], data["renderer"], data["gpu"], data["resolution"],
          "startup ms", ms([data["startup_us"]]))
    print("  N  FPS  median p95 p99 process-med draw-med event-med event95 load-med >50ms staticMiB")
    for case, sample in data["scenarios"].items():
        frames = sample["frame_us"]
        events = sample["event_us"]
        print(case, len(frames), f"{1e6 / statistics.mean(frames):.2f}",
              ms(frames), ms(frames, .95), ms(frames, .99),
              ms(sample["process_us"]), statistics.median(sample["draw_calls"]),
              ms(events), ms(events, .95), ms(sample["level_us"]),
              sum(t > 50_000 for t in frames), f"{sample['static_bytes'] / 2**20:.2f}")
    if set("BCDE").issubset(data["scenarios"]):
        gameplay = [t for key in "BCDE" for t in data["scenarios"][key]["frame_us"]]
        print("B–E", len(gameplay), f"{1e6 / statistics.mean(gameplay):.2f}",
              ms(gameplay), ms(gameplay, .95), ms(gameplay, .99))


if __name__ == "__main__":
    for name in sys.argv[1:]:
        report(Path(name))
