#!/usr/bin/env python3
"""The mathematics of the fade of the palette of the screen.

The game fades the palette of the screen between the publications of the
palette.  This tool says what the fade really is, so that the pack of the
PNG can be built on the right key: a fade step is not a palette of its own.

The port writes down every publication of the palette to the host, and the
host dumps every publication (768 bytes, the 8 bit form of the host).  The
log of the port holds the publications in the order they happened.

Usage:
    python3 tools/graphics/analyze_fade_math.py <log of the port> \\
        <dir with the dumps of the palette> [--out <file of the report>]
"""

import argparse
import json
import os
import re
import sys

PUB_RE = re.compile(r"^PALPUB: pub (\d+) count (\d+) start (\d+) pal ([0-9a-f]+)$")


def read_publications(log_path, palette_dir):
    """Every publication: the number, the 768 bytes and the hash of the dump."""
    out = []
    with open(log_path, errors="replace") as handle:
        for line in handle:
            m = PUB_RE.match(line.rstrip("\n"))
            if not m:
                continue
            pub = int(m.group(1))
            path = os.path.join(palette_dir, "pal.%03d" % pub)
            if not os.path.exists(path):
                continue
            with open(path, "rb") as dump:
                data = dump.read()
            if len(data) != 768:
                continue
            out.append({"pub": pub, "bytes": data,
                        "hash": m.group(4)})
    return out


def brightness(palette):
    return sum(palette)


def is_scale_of(first, second, tolerance=0.004):
    """Is the second palette the first one scaled by one factor?

    The fade of the game multiplies every entry of the palette by one
    factor, so the ratio of the channels of the entries that are not black
    is the same for every one of them.  The answer is (factor, the number
    of the channels that agree, the number of the channels that were
    looked at).
    """
    ratios = []
    for i in range(0, len(first), 3):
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
    agree = sum(1 for r in ratios if abs(r - middle) <= tolerance * max(1.0, middle))
    return middle, agree, len(ratios)


def is_shift_of(first, second):
    """Is the second palette the first one shifted by one constant?

    The fade of the game moves every entry of the palette towards the
    target by one step (`Screen::fadePalStep`, screen.cpp:915), so the
    difference of the two palettes is the same number for every entry
    that is not at the end of the ramp yet.
    """
    diffs = [b - a for a, b in zip(first, second)]
    if not diffs:
        return None
    diffs.sort()
    middle = diffs[len(diffs) // 2]
    agree = sum(1 for d in diffs if d == middle)
    return middle, agree, len(diffs)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("log")
    parser.add_argument("palette_dir")
    parser.add_argument("--out", default=None)
    args = parser.parse_args(argv)

    pubs = read_publications(args.log, args.palette_dir)
    if not pubs:
        print("no publications with a dump")
        return 1

    # the local maxima of the brightness: the ends of the fade-ins
    brights = [brightness(p["bytes"]) for p in pubs]
    maxima = [i for i in range(1, len(brights) - 1)
              if brights[i] > brights[i - 1] and brights[i] >= brights[i + 1]]

    # the fade chains: a chain is a run of publications where every one is
    # the previous one scaled by a factor (the fade-in) or shifted by a
    # constant (the fade of the brightness, the lamp).
    chains = []
    for i in range(1, len(pubs)):
        scaled = is_scale_of(pubs[i - 1]["bytes"], pubs[i]["bytes"])
        shifted = is_shift_of(pubs[i - 1]["bytes"], pubs[i]["bytes"])
        link = None
        if scaled and scaled[1] >= 0.9 * scaled[2] and scaled[0] > 1.001:
            link = ("scale", scaled[0], scaled[1], scaled[2])
        elif scaled and abs(scaled[0] - 1.0) <= 0.004 and scaled[1] >= 0.9 * scaled[2]:
            link = ("same", 1.0, scaled[1], scaled[2])
        elif shifted and shifted[1] >= 0.9 * shifted[2] and shifted[0] != 0:
            link = ("shift", shifted[0], shifted[1], shifted[2])
        if link is None:
            chains.append([i])
        else:
            if chains and len(chains[-1]) == 1:
                chains[-1].append(i)
            else:
                chains.append([i])

    report = {
        "publications": len(pubs),
        "distinct_palettes": len({p["hash"] for p in pubs}),
        "local_maxima_of_the_brightness": maxima,
        "the_chains": [],
    }

    print("the publications of the palette: %d" % len(pubs))
    print("the distinct palettes: %d" % report["distinct_palettes"])
    print("the local maxima of the brightness: %s" % ", ".join(str(m) for m in maxima))
    print()

    # the report of every chain: the kind of the link, the factor, and the
    # number of the channels that agree with it
    print("the fade chains (the links between the neighbours)")
    print("  the chain            the links")
    for chain in chains:
        if len(chain) < 2:
            continue
        links = []
        for i in range(chain[0], chain[-1] + 1):
            scaled = is_scale_of(pubs[i - 1]["bytes"], pubs[i]["bytes"])
            shifted = is_shift_of(pubs[i - 1]["bytes"], pubs[i]["bytes"])
            if scaled and scaled[0] > 1.001 and scaled[1] >= 0.9 * scaled[2]:
                links.append("x%.4f(%d/%d)" % (scaled[0], scaled[1], scaled[2]))
            elif shifted and shifted[0] != 0 and shifted[1] >= 0.9 * shifted[2]:
                links.append("+%d(%d/%d)" % (shifted[0], shifted[1], shifted[2]))
            else:
                links.append("same(%d/%d)" % (scaled[1] if scaled else 0,
                                              scaled[2] if scaled else 0))
        first, last = chain[0], chain[-1]
        print("  pub %3d..%-3d      %s" % (pubs[first]["pub"], pubs[last]["pub"],
                                           " ".join(links[:12]) +
                                           (" ..." if len(links) > 12 else "")))
        report["the_chains"].append({
            "from": pubs[first]["pub"], "to": pubs[last]["pub"],
            "length": len(chain), "links": links,
        })

    # the base palettes: the ends of the fade-ins
    print()
    print("the base palettes (the ends of the fade-ins)")
    bases = []
    for index in [0] + maxima + [len(pubs) - 1]:
        entry = pubs[index]
        bases.append({"pub": entry["pub"], "hash": entry["hash"],
                      "brightness": brightness(entry["bytes"])})
        print("  pub %-4d brightness %-8d %s" % (entry["pub"],
                                                 brightness(entry["bytes"]),
                                                 entry["hash"]))
    report["the_base_palettes"] = bases

    if args.out:
        with open(args.out, "w") as handle:
            json.dump(report, handle, indent=1, sort_keys=True)
        print("the report: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
