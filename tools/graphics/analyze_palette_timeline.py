#!/usr/bin/env python3
"""Measure the runtime palette timeline of the port and dump it to files.

The log of the port holds the palette publications (the "PAL:" lines) and the
presented frames (the "present: frames=N" lines).  This script pairs them, so
that every publication knows the frame it was in, and it writes the timeline
plus the analysis of the fades to the given directory.

The analysis of the fades answers the question of the wave W9: how many
palettes does the game use, and which of them are the base ones (the palette
as it is loaded from the source, without the factor of the brightness).

    * every publication is one palette of the screen;
    * the fades of the game scale the palette of the screen by one factor, so
      the palette of a fade step is a scaled copy of the palette it ramps
      towards (``scale_from_previous``);
    * the end of a fade-in is a local maximum of the brightness of the
      palette: the base palette of that scene;
    * the screen of the port is drawn with the palette that is in effect, so
      the members of the pack that are visible on that frame are coloured
      with that palette.

Usage:
    python3 tools/graphics/analyze_palette_timeline.py LOG DUMPS OUT
"""

import json
import os
import re
import sys

PRES = re.compile(r"present:.*frames=(\d+)")
LOG = re.compile(r"iteration (\d+) frame (\d+)")
INPUT = re.compile(r"input:.*iteration (\d+) frame (\d+)")


def parse_log(path):
    """Return (publications, frame_at_iteration) from the log of the port."""
    publications = []
    frame = None
    iteration = 0
    samples = []          # (iteration, frame) seen on the log lines
    with open(path, errors="replace") as handle:
        for number, line in enumerate(handle, 1):
            match = PRES.search(line)
            if match:
                frame = int(match.group(1))
                continue
            if line.startswith("PAL:"):
                # the palette the game hands over to the host.  It becomes
                # visible in the frame that is presented next.
                publications.append((len(publications), number, frame, iteration))
                continue
            match = LOG.search(line)
            if match:
                iteration = int(match.group(1))
                frame = int(match.group(2))
                samples.append((iteration, frame))
                continue
            match = INPUT.search(line)
            if match:
                iteration = int(match.group(1))
                frame = int(match.group(2))
                samples.append((iteration, frame))
                continue
    return publications, samples


def frame_for_iteration(samples, target):
    """The frame the port showed at the given iteration."""
    best = None
    for iteration, frame in samples:
        if iteration <= target:
            best = frame
        else:
            break
    return best


def scale_between(first, second):
    """The factor that turns the first palette into the second one, if any.

    A fade multiplies every colour by the same factor, so the ratio of the
    channels of the colours that are not black tells the factor.
    """
    ratios = []
    for i in range(0, min(len(first), len(second)), 3):
        for channel in range(3):
            a = first[i + channel]
            b = second[i + channel]
            if a == 0 and b == 0:
                continue
            if a == 0 or b == 0:
                return None
            ratios.append(b / a)
    if not ratios:
        return None
    ratios.sort()
    middle = ratios[len(ratios) // 2]
    spread = max(ratios) - min(ratios)
    if spread > 0.02:
        return None
    return middle


def brightness(palette):
    """The sum of the channels of the palette."""
    return sum(palette)


def base_palettes(timeline):
    """The base palettes of the game: the ends of the fade-ins.

    The brightness of the palette of the screen rises while the screen fades
    in and falls while it fades out, so the end of a fade-in is a local
    maximum.  The first and the last publication are the ends of the first
    and of the last fade.
    """
    values = [brightness(entry["rgb"]) for entry in timeline]
    maxima = [i for i in range(1, len(values) - 1)
              if values[i] > values[i - 1] and values[i] >= values[i + 1]]
    candidates = [0] + maxima + [len(values) - 1]
    groups = []
    for index in candidates:
        for group in groups:
            if group[0] == index:
                break
        else:
            groups.append([index])
            continue
    # the same palette may be published several times in a row (the black
    # plateau of the start): one group per distinct palette
    groups = []
    for index in candidates:
        palette = tuple(timeline[index]["rgb"])
        for group in groups:
            if tuple(timeline[group[0]]["rgb"]) == palette:
                group.append(index)
                break
        else:
            groups.append([index])
    return groups, maxima


def main(argv):
    log = argv[1]
    dumps = argv[2]
    out = argv[3]
    os.makedirs(out, exist_ok=True)

    publications, samples = parse_log(log)
    timeline = []
    for index, number, frame, iteration in publications:
        path = os.path.join(dumps, "pal.%03d" % index)
        data = open(path, "rb").read() if os.path.exists(path) else b""
        timeline.append({
            "pub": index,
            "line": number,
            "frame": frame if frame is not None else 0,
            "iteration": iteration,
            "bytes": len(data),
            "rgb": list(data),
        })

    # the span of frames every publication was in effect
    for i, entry in enumerate(timeline):
        entry["span_end"] = timeline[i + 1]["frame"] if i + 1 < len(timeline) else None
        entry["span"] = (entry["span_end"] - entry["frame"]
                         if entry["span_end"] is not None else None)

    # which publication is a fade step of the one before it
    for i, entry in enumerate(timeline):
        entry["scale_from_previous"] = None
        if i == 0:
            continue
        factor = scale_between(timeline[i - 1]["rgb"], entry["rgb"])
        if factor is not None and 0.0 < factor <= 1.0:
            entry["scale_from_previous"] = factor

    groups, maxima = base_palettes(timeline)

    json.dump(timeline, open(os.path.join(out, "timeline.json"), "w"))
    json.dump(samples, open(os.path.join(out, "frame_samples.json"), "w"))
    json.dump({"groups": groups, "local_maxima": maxima},
              open(os.path.join(out, "base_palettes.json"), "w"))

    with open(os.path.join(out, "timeline.txt"), "w") as handle:
        for entry in timeline:
            handle.write("pub %3d  line %8d  frames %5s..%-5s span %-6s scale %s\n"
                         % (entry["pub"], entry["line"], entry["frame"],
                            entry["span_end"], entry["span"],
                            entry["scale_from_previous"]))

    steady = [e for e in timeline if (e["span"] or 0) >= 20]
    print("publications: %d, frame samples: %d" % (len(timeline), len(samples)))
    print("publications that held for 20 frames or more: %d" % len(steady))
    for entry in steady:
        print("  pub %3d frames %5d..%5d (%s frames)"
              % (entry["pub"], entry["frame"], entry["span_end"], entry["span"]))
    print("local maxima of the brightness (the ends of the fade-ins): %s"
          % (", ".join(str(i) for i in maxima)))
    print("base palettes: %d" % len(groups))
    for group in groups:
        print("  pub %-8s brightness %d"
              % (",".join(str(i) for i in group), brightness(timeline[group[0]]["rgb"])))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
