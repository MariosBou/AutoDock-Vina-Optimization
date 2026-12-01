#!/usr/bin/env python3
"""Print mean, standard deviation and change of the perf stat outputs in a folder.

Files are named <group>_<version>_<run>.txt. The version "baseline" is the reference.
"""
import glob
import os
import re
import statistics
import sys


def read_counts(path):
    counts = {}
    with open(path) as f:
        for line in f:
            event = re.match(r"\s*([\d.]+)\s+(?:msec\s+)?([\w-]+):u", line)
            if event:
                counts[event[2]] = float(event[1])
            elapsed = re.match(r"\s*([\d.]+) seconds time elapsed", line)
            if elapsed:
                counts["seconds"] = float(elapsed[1])
    return counts


def main(folder):
    data = {}  # group -> version -> event -> values
    for path in sorted(glob.glob(os.path.join(folder, "*_*_*.txt"))):
        group, version, _ = os.path.basename(path)[:-4].split("_")
        for event, value in read_counts(path).items():
            data.setdefault(group, {}).setdefault(version, {}).setdefault(event, []).append(value)

    if not data:
        sys.exit("no result files found in " + folder)

    for group, versions in data.items():
        base = versions["baseline"]
        print(f"\n== {group} runs")
        print(f"{'event':24}{'version':13}{'runs':>5}{'mean':>13}{'std dev':>11}{'change':>9}")
        for event in base:
            for version in sorted(versions, key=lambda v: (v != "baseline", v)):
                values = versions[version][event]
                mean = statistics.mean(values)
                dev = statistics.stdev(values) if len(values) > 1 else 0.0
                change = 100 * (mean / statistics.mean(base[event]) - 1)
                print(f"{event:24}{version:13}{len(values):5}{mean:13.5g}{dev:11.3g}{change:+8.2f}%")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: summarize.py <results_folder>")
    main(sys.argv[1])
