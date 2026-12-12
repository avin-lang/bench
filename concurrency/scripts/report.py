"""Summarizes one concurrency timing run into results/concurrency-<date>.{json,md}.

    python3 -I concurrency/scripts/report.py <raw dir> <date>

Every figure is the median of the run's measurements: wall time from hyperfine's JSON, peak
resident memory from /usr/bin/time -l, and requests per second and latency percentiles from oha's
JSON."""

import glob
import json
import os
import re
import statistics
import sys

raw, stamp = sys.argv[1], sys.argv[2]
results = os.path.dirname(os.path.abspath(raw))

times = {}  # program -> column -> {median, mean, stddev, user, system, runs}
for path in sorted(glob.glob(os.path.join(raw, "*.json"))):
    name = os.path.basename(path)
    if name.startswith("http-"):
        continue
    prog = name.split("-")[0]
    with open(path) as f:
        data = json.load(f)
    # hyperfine 2's format: a summary of each metric, and every measurement.
    for r in data["results"]:
        s = r["summary"]
        wall = s["time_wall_clock"]
        times.setdefault(prog, {})[r["name"]] = {
            "median": wall["median"], "mean": wall["mean"], "stddev": wall.get("stddev"),
            "user": s["time_user"]["median"], "system": s["time_system"]["median"],
            "peak_rss": s["memory_peak_resident"]["median"],
            "runs": [m["time_wall_clock"]["value"] for m in r["measurements"]],
        }

rss = {}  # program -> language -> median peak bytes
for path in glob.glob(os.path.join(raw, "rss-*.txt")):
    _, prog, lang, _ = os.path.basename(path)[:-4].split("-")
    with open(path) as f:
        m = re.search(r"(\d+)\s+maximum resident set size", f.read())
    if m:
        rss.setdefault(prog, {}).setdefault(lang, []).append(int(m.group(1)))
rss = {p: {l: statistics.median(v) for l, v in ls.items()} for p, ls in rss.items()}

http = {}  # language -> connections -> {rps, p50, p99, p999 (ms), errors}
runs = {}
for path in glob.glob(os.path.join(raw, "http-*.json")):
    _, lang, conns, _ = os.path.basename(path)[:-5].split("-")
    with open(path) as f:
        data = json.load(f)
    runs.setdefault((lang, int(conns)), []).append(data)
for (lang, conns), ds in runs.items():
    pct = lambda key: statistics.median(d["latencyPercentiles"][key] * 1000 for d in ds)
    http.setdefault(lang, {})[conns] = {
        "rps": statistics.median(d["summary"]["requestsPerSec"] for d in ds),
        "p50": pct("p50"), "p99": pct("p99"), "p999": pct("p99.9"),
        "success": min(d["summary"]["successRate"] for d in ds),
        "runs": len(ds),
    }

def load(name):
    p = os.path.join(raw, name)
    return open(p).read().strip() if os.path.exists(p) else ""

summary = {"date": stamp, "load_start": load("load-start.txt"), "load_end": load("load-end.txt"),
           "times": times, "peak_rss_bytes": rss, "http": http}
with open(os.path.join(results, f"concurrency-{stamp}.json"), "w") as f:
    json.dump(summary, f, indent=2, sort_keys=True)

lines = [f"# Concurrency run {stamp}", "", f"Load at start: `{summary['load_start']}`  ",
         f"Load at end: `{summary['load_end']}`", "",
         "## Median wall time, seconds (`go@n` is Go under GOMAXPROCS=n, `avin@n` avin under AVIN_WORKERS=n)", "",
         "| program | column | median | mean ± sd | user | system | avin ÷ go at the same cores |",
         "|---|---|---|---|---|---|---|"]
for prog, cols in times.items():
    for col, t in cols.items():
        ratio = ""
        other = "go" + col[4:]
        if col.startswith("avin") and other in cols:
            ratio = f"{t['median'] / cols[other]['median']:.2f}"
        sd = f"{t['stddev']:.3f}" if t["stddev"] is not None else "-"
        lines.append(f"| {prog} | {col} | {t['median']:.3f} | {t['mean']:.3f} ± {sd} | {t['user']:.3f} | {t['system']:.3f} | {ratio} |")
lines += ["", "## Peak resident memory, MiB (median of 3, every core)", "", "| program | avin | go |", "|---|---|---|"]
for prog, ls in rss.items():
    cell = lambda l: f"{ls[l] / 1048576:.1f}" if l in ls else "-"
    lines.append(f"| {prog} | {cell('avin')} | {cell('go')} |")
if http:
    lines += ["", "## http hello-world (oha, median of the runs)", "",
              "| server | connections | req/s | p50 ms | p99 ms | p99.9 ms | success |", "|---|---|---|---|---|---|---|"]
    for lang, cs in sorted(http.items()):
        for conns, h in sorted(cs.items()):
            lines.append(f"| {lang} | {conns} | {h['rps']:.0f} | {h['p50']:.3f} | {h['p99']:.3f} | {h['p999']:.3f} | {h['success']:.4f} |")
with open(os.path.join(results, f"concurrency-{stamp}.md"), "w") as f:
    f.write("\n".join(lines) + "\n")
print("\n".join(lines))
