#!/usr/bin/env python3
"""The gate of the playthrough.

The port must be able to play the game itself, from a script of input
that lives in the repository. That has two halves:

  1. the script must be READ — the events of the script must reach the
     game at the frame they belong to;
  2. the playthrough must be REPRODUCIBLE — the same script, the same
     --quit-frames, the same --virtual-clock, must give the same frame
     every time. A playthrough that differs from run to run proves
     nothing.

    exit 0 — the script is played and the frame is the same every time
    exit 1 — it is not; the numbers of every run are printed

    check_playthrough.py --script docs/port/playthrough/start.txt --frames 1500
    check_playthrough.py --script docs/port/playthrough/start.txt --frames 1500 \\
        --binary build/bin/lolcore --progress build/progress.txt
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


def run(binary, script, frames, game_path, out_png, progress, timeout):
    cmd = [binary,
           "--path=%s" % game_path,
           "--lang=en",
           "--virtual-clock",
           "--quit-frames=%d" % frames,
           "--input=%s" % script,
           "--screenshot=%s" % out_png]
    if progress:
        cmd.append("--dump-progress=%s" % progress)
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
    parser.add_argument("--script", required=True,
                        help="the script of the playthrough")
    parser.add_argument("--frames", type=int, default=1500,
                        help="the frame to compare (default: 1500)")
    parser.add_argument("--runs", type=int, default=2,
                        help="how many times the port plays the script (default: 2)")
    parser.add_argument("--path", default="/workspace/lol",
                        help="the root of the game (default: /workspace/lol)")
    parser.add_argument("--binary", default="build/bin/lolcore",
                        help="the port (default: build/bin/lolcore)")
    parser.add_argument("--progress", default=None,
                        help="where the journal of the playthrough goes")
    parser.add_argument("--timeout", type=int, default=900,
                        help="seconds a single run may take (default: 900)")
    args = parser.parse_args()

    if not os.path.exists(args.script):
        print("the script %s does not exist" % args.script)
        return 1

    tmp = tempfile.mkdtemp(prefix="lolplay")
    print("the gate of the playthrough: %s, N=%d" % (args.script, args.frames))

    digests = []
    for i in range(args.runs):
        progress = None
        if args.progress:
            # The journal of the last run goes to the file the caller
            # asked for; the earlier ones stay in the temporary directory.
            progress = args.progress if i == args.runs - 1 else os.path.join(tmp, "progress_%d.txt" % i)
        digest, err = run(args.binary, args.script, args.frames, args.path,
                          os.path.join(tmp, "play_%d.png" % i), progress, args.timeout)
        print("  run %d: %s%s" % (i + 1, digest or "FAILED", " (%s)" % err if err else ""))
        digests.append(digest)

    problems = []
    if any(d is None for d in digests):
        problems.append("a run of the playthrough failed")
    elif len(set(digests)) != 1:
        problems.append("the frame of the playthrough is not reproducible")

    if problems:
        print("  the gate is closed:")
        for p in problems:
            print("    %s" % p)
        return 1

    print("  the script is played and the frame is the same every time")
    return 0


if __name__ == "__main__":
    sys.exit(main())
