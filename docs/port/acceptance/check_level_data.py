#!/usr/bin/env python3
"""The gate of the data of the levels: the blocks, the walls and the scripts.

The port builds a level from its own data: port/data/blocks.json (the .CMZ of
the CD decoded: 1024 blocks, four wall types of each) and port/data/walls.json
(the .WLL of the CD: the records of the walls of the level, the flags and the
symbol of the automap of every type of a wall).  The engine holds the table of
the walls of the level in arrays of 80 entries (0..79), and a type of a wall
is an index of that table.

The wave W42.73: the translations of the level scripts on the kit were made
by an older tool, the frames of the animations were not in the context of the
call olol_updateBlockAnimations2, the engine read the cells past the stack of
the EMC and wrote the wall types of the 17 pits of the swamp (the level 11) to
0 and the types of the 10 torches to 139, 168, 170, 230, 244 -- the indices
past the table of 80 walls.  The translations are made again on every build
and the check check_script_lua.py runs after them.

This check is the whole of the levels: the data of the port is the data of the
CD, and no script of the game writes a wall type that the table of 80 walls
does not hold.

What is checked
    L1  the data of the port is fresh: the tools rebuild blocks.json and
        walls.json from the CD of the tree (game/_iso/DATA) and the files are
        the same, byte for byte.
    L2  the levels: every level of the blocks has its walls, every block has
        four wall types, and every wall type is an index of the table of 80
        walls (0..79).
    L3  the scripts: every call of olol_updateBlockAnimations2 has the frames
        of the animation in the context of the call (the cell 4 + curFrame of
        the stack of the EMC), the number of them is the number of the frames
        of the call, and every frame is an index of the table of 80 walls.

    usage: python3 docs/port/acceptance/check_level_data.py [repo root]
"""
import glob
import json
import os
import re
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.abspath(os.path.join(HERE, "..", ".."))

BLOCKS = 1024
WALLS = 4
TABLE = 80


def rebuild(tool, out):
    args = [sys.executable, os.path.join(ROOT, "tools", tool),
            "--pak-dir", os.path.join(ROOT, "game", "_iso", "DATA"),
            "--out", out]
    proc = subprocess.run(args, cwd=ROOT, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT)
    return proc.returncode, proc.stdout.decode("utf-8", "replace")


def same_bytes(a, b):
    if not os.path.exists(a) or not os.path.exists(b):
        return False
    with open(a, "rb") as fa, open(b, "rb") as fb:
        return fa.read() == fb.read()


def main():
    failures = []
    data = os.path.join(ROOT, "port", "data")

    # L1: the freshness of the data of the port
    with tempfile.TemporaryDirectory() as tmp:
        for tool, name in (("build_port_blocks.py", "blocks.json"),
                           ("build_port_wll.py", "walls.json")):
            out = os.path.join(tmp, name)
            rc, text = rebuild(tool, out)
            if rc != 0:
                failures.append("L1 %s: the tool failed (rc=%d): %s"
                                % (name, rc, text.strip().splitlines()[-1:]))
                continue
            if not same_bytes(out, os.path.join(data, name)):
                failures.append("L1 %s: the file of the port is not the data of the CD"
                                % name)
            else:
                print("%-16s the data of the port is the data of the CD (%d bytes)"
                      % (name, os.path.getsize(os.path.join(data, name))))

    blocks = json.load(open(os.path.join(data, "blocks.json")))
    walls = json.load(open(os.path.join(data, "walls.json")))
    tbl = blocks.get("blocks", blocks)
    wll = walls.get("wll", walls)

    # L2: the levels, the blocks and the walls
    levels = sorted(tbl, key=lambda s: int(re.sub(r"\D", "", s)))
    cells = 0
    out_of_range = 0
    bad = 0
    for name in levels:
        num = re.sub(r"\D", "", name)
        wall = wll.get("LEVEL%s.WLL" % num)
        if wall is None:
            failures.append("L2 %s: the walls of the level are missing" % name)
            bad += 1
            continue
        for rec in wall["records"]:
            if not (0 <= rec[0] < TABLE):
                failures.append("L2 %s: the record %d is past the table of %d walls"
                                % (name, rec[0], TABLE))
                bad += 1
        data_bytes = bytes.fromhex(tbl[name]["data"])
        if len(data_bytes) < 6:
            failures.append("L2 %s: the picture of the blocks is %d bytes"
                            % (name, len(data_bytes)))
            bad += 1
            continue
        length = struct.unpack_from("<H", data_bytes, 4)[0]
        if length < WALLS or len(data_bytes) < 6 + BLOCKS * length:
            failures.append("L2 %s: the record %d is not the table of %d blocks"
                            % (name, length, BLOCKS))
            bad += 1
            continue
        for b in range(BLOCKS):
            for w in range(WALLS):
                v = data_bytes[6 + b * length + w]
                cells += 1
                if v >= TABLE:
                    out_of_range += 1
        print("%-12s the blocks 1024 x 4, the walls %3d records"
              % (name, len(wall["records"])))

    if len(tbl) != 29 or len(wll) != 29:
        failures.append("L2 the levels: the blocks %d, the walls %d (the game has 29)"
                        % (len(tbl), len(wll)))
    if out_of_range:
        failures.append("L2 the wall types past the table of %d walls: %d"
                        % (TABLE, out_of_range))

    # L3: the scripts write wall types within the table
    calls = 0
    frames = 0
    frame_bad = 0
    ctx_bad = 0
    scripts = sorted(glob.glob(os.path.join(ROOT, "docs", "port", "scripts", "*.lua")))
    re_ctx = re.compile(r"^ctx\[(\d+)\] = (-?\d+)\s*$")
    re_anim = re.compile(r"(?:RET = i16\()?olol_updateBlockAnimations2\((.*)\)\s*$")
    for path in scripts:
        name = os.path.basename(path)
        ctx = {}
        for number, line in enumerate(open(path, encoding="utf-8").read().splitlines(), 1):
            s = line.strip()
            if s == "ctx = {}":
                ctx = {}
                continue
            m = re_ctx.match(s)
            if m:
                ctx[int(m.group(1))] = int(m.group(2))
                continue
            m = re_anim.match(s)
            if not m:
                continue
            calls += 1
            args = [a.strip() for a in m.group(1).split(",")]
            n = args[3]
            if not re.fullmatch(r"\d+", n):
                ctx_bad += 1
                failures.append("L3 %s:%d: the number of the frames is not a literal: %s"
                                % (name, number, s))
            else:
                n = int(n)
                if sorted(ctx) != list(range(1, n + 1)):
                    ctx_bad += 1
                    failures.append("L3 %s:%d: the context holds %d frames of %d of the call"
                                    % (name, number, len(ctx), n))
                for v in ctx.values():
                    frames += 1
                    if not (0 <= v < TABLE):
                        frame_bad += 1
                        failures.append("L3 %s:%d: the frame %d is past the table of %d walls"
                                        % (name, number, v, TABLE))
            ctx = {}

    print("")
    print("the levels: %d, the blocks: %d, the wall types: %d, past the table: %d"
          % (len(levels), len(levels) * BLOCKS, cells, out_of_range))
    print("the scripts: %d, the animations of the walls: %d, the frames: %d,"
          " the calls without the frames: %d, the bad frames: %d"
          % (len(scripts), calls, frames, ctx_bad, frame_bad))
    if failures:
        for line in failures:
            print("FAIL %s" % line)
        return 1
    print("the check of the data of the levels: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
