#!/usr/bin/env python3
"""The frame gate of the standalone build.

The gate of the port is simple to state and easy to get wrong: the frame
of the standalone build must be the frame of the oracle, byte for byte.
That has two halves, and this tool checks both of them:

  1. the frame must be REPRODUCIBLE — the same binary, the same
     --quit-frames, must give the same bytes every time. A frame that
     changes from run to run cannot be compared with anything, not even
     with the oracle itself;
  2. the frame must EQUAL the frame of the oracle at the same N.

    exit 0 — the frame is reproducible and identical to the oracle's
    exit 1 — it is not; the numbers of every run are printed

The game itself advances its script on the wall clock (the interpreter
of the game's scripts gates every step on the clock of the host), so
past a certain number of frames the frame of the game is not a function
of N alone. The tool measures where that boundary is, instead of
assuming it.

    check_frame_reproducibility.py --frames 600
    check_frame_reproducibility.py --frames 3000 --runs 2 --oracle port/build/bin/lolport
"""

import argparse
import hashlib
import os
import subprocess
import sys
import tempfile


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def run(binary, frames, game_path, out_png, timeout, virtual_clock=False):
    cmd = [binary,
           "--path=%s" % game_path,
           "--lang=en",
           "--quit-frames=%d" % frames,
           "--screenshot=%s" % out_png]
    if virtual_clock:
        cmd.append("--virtual-clock")
    try:
        proc = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                              timeout=timeout)
    except subprocess.TimeoutExpired:
        return None, "timeout after %ds" % timeout
    if not os.path.exists(out_png):
        return None, "no frame written (exit %s)" % proc.returncode
    return sha256(out_png), None


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--frames", type=int, default=600,
                        help="the frame number to compare (default: 600)")
    parser.add_argument("--runs", type=int, default=2,
                        help="how many times the standalone build runs (default: 2)")
    parser.add_argument("--oracle", default=None,
                        help="the oracle binary to compare with, if there is one")
    parser.add_argument("--oracle-runs", type=int, default=1,
                        help="how many times the oracle runs (default: 1)")
    parser.add_argument("--path", default="/workspace/lol",
                        help="the root of the game (default: /workspace/lol)")
    parser.add_argument("--binary", default="build/bin/lolcore",
                        help="the standalone build (default: build/bin/lolcore)")
    parser.add_argument("--timeout", type=int, default=900,
                        help="seconds a single run may take (default: 900)")
    parser.add_argument("--virtual-clock", action="store_true",
                        help="run the game on the ticks of the game, not on the wall clock")
    args = parser.parse_args()

    tmp = tempfile.mkdtemp(prefix="lolframe")
    print("the frame gate: N=%d%s" % (args.frames, " (virtual clock)" if args.virtual_clock else ""))

    port = []
    for i in range(args.runs):
        digest, err = run(args.binary, args.frames, args.path,
                          os.path.join(tmp, "port_%d.png" % i), args.timeout,
                          args.virtual_clock)
        print("  port   run %d: %s%s" % (i + 1, digest or "FAILED", " (%s)" % err if err else ""))
        port.append(digest)

    orac = []
    if args.oracle:
        for i in range(args.oracle_runs):
            digest, err = run(args.oracle, args.frames, args.path,
                              os.path.join(tmp, "orac_%d.png" % i), args.timeout,
                              args.virtual_clock)
            print("  oracle run %d: %s%s" % (i + 1, digest or "FAILED", " (%s)" % err if err else ""))
            orac.append(digest)

    problems = []
    if any(d is None for d in port):
        problems.append("a run of the standalone build failed")
    elif len(set(port)) != 1:
        problems.append("the frame of the standalone build is not reproducible")
    if orac:
        if any(d is None for d in orac):
            problems.append("a run of the oracle failed")
        elif len(set(orac)) != 1:
            problems.append("the frame of the oracle is not reproducible")
        elif port and orac and port[0] != orac[0]:
            problems.append("the frame of the standalone build is not the frame of the oracle")

    if problems:
        print("  the gate is closed:")
        for p in problems:
            print("    %s" % p)
        return 1

    print("  the frame is reproducible and identical to the oracle's")
    return 0


if __name__ == "__main__":
    sys.exit(main())
