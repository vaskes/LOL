#!/usr/bin/env python3
"""The pictures of the pack against the simulation of the port.

The tool of the pack (tools/graphics/wsa_port.py) builds the picture of a
frame of a movie the way it thinks the port builds it; the simulation of
the port (tools/graphics/check_wsa_page.py) builds the same picture the
way the port does.  The two must agree: the pack may serve a movie only
when its picture is the picture of the port.

Usage:
    python3 tools/graphics/check_wsa_tool.py --root /opt/lol [--member NAME]
"""

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np  # noqa: E402

import check_wsa_page as sim  # noqa: E402
from wsa_port import WsaMember  # noqa: E402


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--root", default=".", help="the root of the tree of the port")
    parser.add_argument("--member", action="append", default=[], help="the member to check")
    parser.add_argument("--limit", type=int, default=0, help="the members to check (0 is all)")
    args = parser.parse_args(argv)

    members = sim.container_members(args.root)
    names = sorted(n for n in members if n.upper().endswith(".WSA"))
    if args.member:
        names = [n for n in names if n in args.member]
    if args.limit:
        names = names[:args.limit]

    checked = 0
    frames = 0
    bad_members = 0
    bad_frames = 0
    diff_pixels = 0
    alpha_diff = 0

    for name in names:
        path = os.path.join(args.root, members[name])
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            data = handle.read()
        member = sim.Member(data)
        want = sim.simulate_picture(member)
        tool = WsaMember(data).decode()
        checked += 1
        # the tool gives the base picture and the picture of every delta
        # frame: the port draws the frames the table names.
        count = min(len(tool), len(want))
        member_bad = 0
        member_diff = 0
        for index in range(count):
            frames += 1
            mine = np.frombuffer(tool[index], dtype=np.uint8)
            theirs = want[index].ravel()
            if mine.size != theirs.size:
                print("%-16s frame %d: the size differs: the tool %d, the port %d" % (
                    name, index, mine.size, theirs.size))
                member_bad += 1
                continue
            diff = int(np.count_nonzero(mine != theirs))
            member_diff += diff
            diff_pixels += diff
            alpha = int(np.count_nonzero((mine == 0) != (theirs == 0)))
            alpha_diff += alpha
            if diff:
                bad_frames += 1
                member_bad += 1
        if member_bad:
            bad_members += 1
            print("%-16s %4d frames %3dx%-3d the pixels differ in %d frames" % (
                name, member.num_frames, member.width, member.height, member_bad))

    print("the members of the WSA: %d" % checked)
    print("the frames compared: %d" % frames)
    print("the members the tool and the port differ in: %d" % bad_members)
    print("the frames the tool and the port differ in: %d" % bad_frames)
    print("the pixels that differ: %d" % diff_pixels)
    print("the pixels of the alpha that differ: %d" % alpha_diff)
    return 1 if bad_members else 0


if __name__ == "__main__":
    sys.exit(main())
