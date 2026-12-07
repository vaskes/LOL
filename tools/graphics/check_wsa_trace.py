#!/usr/bin/env python3
"""The trace of the port against the picture of the port.

The port writes the first pixels of every frame of an animation it draws
(the variable LOL_TRACE_DRAW).  This tool compares them with the picture
that the port itself draws, computed out of the corpus of the original game
(the same decoders, the same order): the picture of the pack and the
picture of the port must be the same picture.

Usage:
    python3 tools/graphics/check_wsa_trace.py --root /opt/lol --log /tmp/trace.log
"""

import argparse
import os
import re
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import check_wsa_page as chk  # noqa: E402

PATTERN = re.compile(r"^WSAFRAME: member (\S+) frame (\d+) .* first((?: -?\d+)+)$")


def main(argv=None):
    parser = argparse.ArgumentParser(description="The trace of the port against the picture of the port")
    parser.add_argument("--root", default=".", help="the root of the tree of the port")
    parser.add_argument("--log", required=True, help="the log of the run with LOL_TRACE_DRAW")
    parser.add_argument("--json", default=None, help="the report of the comparison")
    args = parser.parse_args(argv)

    members = chk.container_members(args.root)
    pictures = {}
    report = []
    seen = set()

    with open(args.log, "r", errors="replace") as handle:
        for line in handle:
            match = PATTERN.match(line.strip())
            if not match:
                continue
            name = match.group(1)
            frame = int(match.group(2))
            values = [int(v) for v in match.group(3).split()]
            if name not in pictures:
                path = os.path.join(args.root, members.get(name, ""))
                if not os.path.exists(path):
                    continue
                with open(path, "rb") as member_file:
                    member = chk.Member(member_file.read())
                pictures[name] = (member, chk.simulate_picture(member))
            member, frames = pictures[name]
            if frame >= len(frames):
                report.append({"member": name, "frame": frame, "state": "the frame is not in the picture"})
                continue
            mine = [int(v) for v in frames[frame].ravel()[:len(values)]]
            if mine == values:
                state = "the same"
            else:
                state = "another picture"
            key = (name, frame, state)
            if key in seen:
                continue
            seen.add(key)
            report.append({"member": name, "frame": frame, "state": state,
                           "the trace": values, "the picture": mine})

    same = [r for r in report if r["state"] == "the same"]
    other = [r for r in report if r["state"] == "another picture"]
    print("the frames of the trace: %d, the same picture: %d, another picture: %d" % (
        len(same) + len(other), len(same), len(other)))
    for entry in other[:20]:
        print("  %-16s frame %4d the trace %s the picture %s" % (
            entry["member"], entry["frame"], entry["the trace"], entry["the picture"]))
    if args.json:
        import json
        with open(args.json, "w") as handle:
            json.dump(report, handle, indent=1)
    return 1 if other else 0


if __name__ == "__main__":
    sys.exit(main())
