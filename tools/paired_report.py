"""Summarize counterbalanced Android measurements without pooling frames across runs."""
import argparse
import csv
import json
import math
from pathlib import Path
from statistics import mean, median

import stats

SIZES = ("720x1280", "1080x1920", "1080x2400")
CASES = "KNMBCDEFGJQ"
EVENTS = dict(zip(CASES, (0, 11, 9, 30, 30, 0, 0, 10, 20, 20, 0)))
EXPECTED = {"A": ("0.6.0", "cffd3c37071e56b4af64590aee350b42fe508f89ba36e1ed44d96993b6732ca9"),
            "B": ("0.7.0", "56c64f6ccbf520ce25db5447d71cd558ee0db5e4d533bd3769ffb071c5640878")}


def load(path):
    return json.loads(path.read_text(encoding="utf8"))


def require(ok, message):
    if not ok:
        raise ValueError(message)


def write(path, header, rows):
    with path.open("w", encoding="utf8", newline="") as dest:
        writer = csv.writer(dest, delimiter="\t", lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)


def metric(item):
    f = item["frame_us"]
    return (1e6/mean(f), sorted(f)[math.ceil(len(f)*.95)-1]/1000, int(stats.meets_targets(f)))


def controls(folder):
    """Keep standalone controls out of the paired game counts."""
    rows, identity = [], set()
    for size in SIZES:
        run = load(folder/(size+".json"))
        identity.add((run["apk_sha256"], run["renderer"], run["api"], run["gpu"]))
        require(run["resolution"] == "(%s, %s)" % tuple(size.split("x"))
                and run["renderer"] == "gl_compatibility" and "NVIDIA" in run["gpu"], "Control GPU")
        for label in ("empty_1", "pixel_1", "pixel_2", "empty_2"):
            sample = run["scenarios"][label]
            require(len(sample["frame_us"]) == len(sample["draw_calls"]) == 180, "Control frames")
            stats_row = stats.summary(sample)
            rows.append([size, label, *stats_row[:8], stats_row[10],
                         "PASS" if stats.meets_targets(sample["frame_us"]) else "FAIL",
                         run["renderer"], run["api"], run["gpu"], run["apk_sha256"]])
    require(len(identity) == 1, "Control environment changed")
    write(folder/"controls.tsv", ("resolution case N FPS median_ms p95_ms p99_ms over33 over50 max_ms "
                                   "draws gate renderer api gpu apk_sha256").split(), rows)
    for label in ("empty", "pixel"):
        subset = [r for r in rows if r[1].startswith(label)]
        print(label, "passes", sum(r[11] == "PASS" for r in subset), "/", len(subset))


def history(root):
    """Recompute the old acceptance gates from individual intervals, not rounded TSV cells."""
    gates = {6: (18, 18, 119, 36), 7: (10, 1, 52, 23)}
    for n, (version, sha) in zip((6, 7), (EXPECTED["A"], EXPECTED["B"])):
        with (root/f"docs/olcum-0{n}0.tsv").open(encoding="utf-8-sig") as stream:
            index = {(r["run"], r["case"]): r for r in csv.DictReader(stream, delimiter="\t")
                     if r["version"] == version}
        checks = {group: [] for group in ("N", "M", "BCDEFGJ", "KQ")}
        for file in sorted((root/f"build/scratch/phase{n}").glob("*.json")):
            result = load(file)
            if result.get("version") != version:
                continue
            require(result["apk_sha256"] == sha and set(result["scenarios"]) == set(CASES),
                    "Historical APK or scenario mismatch")
            for key, sample in result["scenarios"].items():
                row = index[file.stem, key]
                require(sample["verified"] and [row[k] for k in stats.HEADER.split()[1:]]
                        == list(map(str, stats.summary(sample))), "Different raw and reported values")
                ok = stats.meets_targets(sample["frame_us"])
                if "target" in row:
                    require((row["target"] == "PASS") == ok, "Historical acceptance mismatch")
                for group, outcomes in checks.items():
                    if key in group:
                        outcomes.append(ok)
        require(tuple(map(len, checks.values())) == (18, 18, 126, 36)
                and tuple(map(sum, checks.values())) == gates[n], "Historical totals")
        print(version, "historical gates", {k: f"{sum(r)}/{len(r)}" for k, r in checks.items()})


def host_row(folder, run, meta, pss):
    samples = list(csv.DictReader((folder/(run+".host")).read_text().splitlines()))
    require(len(samples) >= 5, "Insufficient host samples")
    columns = {k: [float(row[k]) for row in samples] for k in samples[0]}
    ends = columns["elapsed_s"]
    weights = [right-left for left, right in zip([0]+ends[:-1], ends)]

    def average(k):
        return round(sum(d*v for d, v in zip(weights, columns[k]))/ends[-1], 2)

    gpu = [[int(v.strip()) for v in row[1:]] for row in
           csv.reader((folder/(run+".gpu")).read_text().splitlines()) if len(row) == 4]
    gpu_values = ([len(gpu), round(mean(x[0] for x in gpu), 2), max(x[0] for x in gpu),
                   max(x[1] for x in gpu), min(x[2] for x in gpu), max(x[2] for x in gpu)]
                  if gpu else ["-"]*6)
    threads = meta["threads"]
    selected = []
    for key in ("GLThread", "o.lab.benchmark", "AudioTrack"):
        # Worker names can be duplicated. Report the busiest matching thread.
        t = max((t for t in threads if t["name"].startswith(key)), key=lambda t: t["cpu_ms"], default=None)
        selected.extend([t["cpu_ms"], t["ready_ms"]] if t else ["-", "-"])
    return [run, meta["version"], meta["am_ms"], pss, meta["cache_before_kib"],
            meta["cache_after_kib"], meta["shader_recompiles_log"], meta["guest_thermal"],
            len(samples), ends[-1], average("cpu_pct"), average("avd_pct"), average("rest_pct"),
            max(columns["cpu_pct"]), max(columns["peak_core_pct"]), min(columns["free_mib"]),
            min(columns["processes"]), max(columns["processes"]), *gpu_values, len(threads), *selected]


def analysis(root, order, partial=False, last_block=None):
    frames, host, raw = [], [], {}
    env = load(root/"environment.json")
    require(env["page"] == "4096" and env["cores"] == "4" and abs(float(env["hz"])-60) < .1,
            "Unexpected guest configuration")
    scenes, devices = {}, set()
    for size in SIZES:
        folder = last_block if size == SIZES[-1] and last_block else root
        require(load(folder/"environment.json") == env, "Guest settings differ between sessions")
        for seq, branch in enumerate(order, 1):
            tag = f"{size}-{seq}-{branch}"
            if partial and not (folder/(tag+"-warm.json")).exists():
                continue
            meta = load(folder/(tag+".meta"))
            require(meta["tag"] == tag and meta["source"] == branch and meta["order"] == seq, "Sequence")
            require((meta["version"], meta["sha256"]) == EXPECTED[branch], "APK identity")
            for suffix, phase in [("", "cold"), ("-warm", "warm")]:
                result = load(folder/(tag+suffix+".json"))
                require((result["version"], result["apk_sha256"]) == EXPECTED[branch]
                        and result["pass"] == phase and result["resolution"] == "(%s, %s)" % tuple(size.split("x"))
                        and result["renderer"] == "gl_compatibility", "Unmatched pair")
                require(set(result["scenarios"]) == set(CASES), "Scenario list")
                devices.add((result["api"], result["gpu"]))
                require("NVIDIA" in result["gpu"] and result["api"].startswith("OpenGL ES"),
                        "Not running on the designated host GPU")
                for key in CASES:
                    sample = result["scenarios"][key]
                    count = len(sample["frame_us"])
                    require(sample["verified"] and count == len(sample["draw_calls"])
                            == len(sample["process_us"]), "Unverified frames")
                    require(sample["events"] == len(sample["event_us"]) == EVENTS[key], "Input sequence")
                    if key in "NM":
                        require(sum(sample["frame_us"]) >= EVENTS[key]*570000, "Truncated timeline")
                    else:
                        require(count == (180 if key in "BCDE" else 120 if key == "J" else 60), "Frame count")
                    if key == "J":
                        require(len(sample["level_us"]) == 20, "Level sequence")
                    scenes.setdefault(key, set()).add((sample["page"], sample["events"]))
                    record = [tag, branch, result["version"], phase, size, key, *stats.summary(sample),
                              "PASS" if stats.meets_targets(sample["frame_us"]) else "FAIL",
                              sample["page"], round(result["startup_us"]/1000, 3) if phase == "cold" else "-",
                              result["renderer"], result["api"], result["gpu"]]
                    frames.append(record)
                    raw[size, seq, phase, key] = metric(sample)
            host.append(host_row(folder, tag, meta, result.get("pair_end_pss_kib", "-")))
    require(len(devices) <= 1 and all(len(v) == 1 for v in scenes.values()), "Renderer or scene changed")
    if not partial:
        require(len(raw) == 264 and len(host) == 12, "Expected 12 independent pairs and 264 scenario rows")
        write(root/"frames.tsv", ["run", "branch", "version", "pass", "resolution", *stats.HEADER.split(),
                                 "gate", "page", "startup_ms", "renderer", "api", "gpu"], frames)
        write(root/"host.tsv", ("run version launch_ms PSS_end_KiB cache_before_KiB cache_after_KiB "
              "shader_warnings guest_thermal cpu_samples sample_seconds cpu_pct emulator_pct other_pct "
              "max_cpu_pct max_core_pct min_available_MiB min_processes max_processes gpu_samples "
              "gpu_pct gpu_max_pct gpu_max_C gpu_min_MHz gpu_max_MHz live_threads "
              "GL_cpu_ms GL_ready_ms main_cpu_ms main_ready_ms audio_cpu_ms audio_ready_ms").split(), host)
    return raw


def compare(raw, order):
    for key in ("N", "M", "K", "Q", "D", "E", "BCDEFGJ"):
        for letter in "AB":
            rows = [r for (size, n, phase, case), r in raw.items() if order[n-1] == letter and case in key]
            if rows:
                print(key, letter, f"{sum(r[2] for r in rows)}/{len(rows)}",
                      f"median FPS {median(r[0] for r in rows):.2f}, p95 {median(r[1] for r in rows):.3f}")
        if len(key) > 1:
            continue
        diffs, same = [], []
        for size in SIZES:
            for phase in ("cold", "warm"):
                if (size, 4, phase, key) not in raw:
                    continue
                values = [raw[size, i, phase, key][1] for i in (1, 2, 3, 4)]
                a, b = ([v for v, side in zip(values, order) if side == letter] for letter in "AB")
                # A1 ↔ B2 and A4 ↔ B3. Retain signs. K/Q are never subtracted.
                diffs.extend(y-x for x, y in zip(a, b))
                same.extend([abs(a[1]-a[0]), abs(b[1]-b[0])])
        if diffs:
            print("B-A p95 median ms", round(median(diffs), 3),
                  "B slower", sum(x > 0 for x in diffs), "/", len(diffs),
                  "same-build abs median", round(median(same), 3))
    if len(raw) == 264:
        for size in SIZES:
            for letter in "AB":
                pairs = [(i, phase) for i, side in enumerate(order, 1) if side == letter
                         for phase in ("cold", "warm")]
                def passes(keys):
                    return sum(raw[size, i, phase, k][2] for i, phase in pairs for k in keys)
                print(size, letter, "N M KQ D E stress", *(passes(k) for k in
                      ("N", "M", "KQ", "D", "E", "BCDEFGJ")))
        for key in "NM":
            misses = [(s, i, p) for (s, i, p, k), m in raw.items() if k == key and not m[2]]
            coincident = sum(not all(raw[s, i, p, c][2] for c in "KQ") for s, i, p in misses)
            print(key, "missed with K or Q failure", coincident, "/", len(misses))


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("folder", type=Path)
    cli.add_argument("--order", choices=["ABBA", "BAAB"], default="ABBA")
    cli.add_argument("--last-block", type=Path, help="Complete 1080x2400 block in a separate session")
    cli.add_argument("--history", action="store_true", help="Also verify the original v6 and v7 series")
    cli.add_argument("--controls", type=Path, help="Additional standalone controls directory")
    cli.add_argument("--partial", action="store_true", help="Print progress only, do not write TSVs")
    args = cli.parse_args()
    if args.history:
        history(Path(__file__).resolve().parent.parent)
    if args.controls:
        controls(args.controls)
    compare(analysis(args.folder, args.order, args.partial, args.last_block), args.order)
