#!/usr/bin/env python3
"""The files of the original delivery that a run of the port opens.

    usage: python3 tools/check_original_reads.py [--root DIR] [--trace FILE]
                                                -- <the command to run>

The tool traces the run (strace) and reports:

  * the members of the original delivery that the runtime opened, with the
    container they belong to;
  * the assets of the port that the runtime read instead (the pack of the
    PNGs, the tables of the game, the translation of the scripts);
  * the verdict: the run of the new path must open no file of the original
    delivery at all.

This is the instrument of the candidates: every member that is suspected to
come out of the files of 1994 is checked with it.  The gate of the wave W24
(tools/check_no_original.sh) traces the scenario of the gates; this tool
traces any run of the port, the window of the operator included.

The exit code is 0 when the run opened no file of the original delivery and
1 when it opened one.
"""

import argparse
import os
import re
import subprocess
import sys
import tempfile

# The open of a file: the name of the file is in the quotes.
OPEN_RE = re.compile(r'openat\([^,]+, "([^"]+)"([^)]*)\)')

# The places of the tree that hold the original delivery of the game.
ORIGINAL_PLACES = ("/extracted/", "/game/_iso/", "/source/")

# The places of the tree that hold the assets of the port.
PORT_PLACES = {
    "/game/graphics/png/": "the pack of the PNGs",
    "/port/data/": "the tables of the game",
    "/docs/port/scripts/": "the translation of the scripts",
    "/docs/port/census/": "the census of the palettes",
}


def member_of(path):
    """The member of the original delivery: the container and the name."""
    for place in ORIGINAL_PLACES:
        index = path.find(place)
        if index < 0:
            continue
        rest = path[index + len(place):]
        parts = rest.split("/")
        if len(parts) >= 3:
            return "%s/%s" % (parts[0], parts[1]), parts[-1]
        if len(parts) == 2:
            return parts[0], parts[1]
        return rest, rest
    return path, path


def main():
    parser = argparse.ArgumentParser(add_help=True)
    parser.add_argument("--root", default=os.getcwd(),
                        help="the tree of the port (the paths are cut at it)")
    parser.add_argument("--trace", default="",
                        help="the file of the trace (a temporary one by default)")
    parser.add_argument("command", nargs=argparse.REMAINDER,
                        help="the command of the run")
    args = parser.parse_args()

    command = args.command
    if command and command[0] == "--":
        command = command[1:]
    if not command:
        print(__doc__)
        return 1

    trace = args.trace
    temporary = not trace
    if temporary:
        handle, trace = tempfile.mkstemp(prefix="original_reads_", suffix=".trace")
        os.close(handle)

    print("=== the run: %s" % " ".join(command))
    try:
        process = subprocess.run(
            ["strace", "-f", "-e", "trace=openat", "-o", trace] + command,
            stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)
    except FileNotFoundError:
        print("strace is not there")
        return 1
    print("=== the exit code of the run: %d" % process.returncode)

    opened = []
    attempted = []
    assets = {}
    with open(trace, "r", encoding="utf-8", errors="replace") as handle:
        for line in handle:
            match = OPEN_RE.search(line)
            if not match:
                continue
            path = match.group(1)
            tail = match.group(2)
            if not path.startswith("/"):
                continue
            if args.root and path.startswith(args.root):
                path = path[len(args.root):]
            if any(place in path for place in ORIGINAL_PLACES):
                container, member = member_of(path)
                entry = (container, member)
                if "ENOENT" in tail:
                    if entry not in attempted:
                        attempted.append(entry)
                elif entry not in opened:
                    opened.append(entry)
                continue
            for place, name in PORT_PLACES.items():
                if place in path:
                    assets[name] = assets.get(name, 0) + 1
                    break

    print("=== the files of the original delivery that the run opened: %d" % len(opened))
    for container, member in opened:
        print("  %s :: %s" % (container, member))
    if attempted:
        print("=== the files of the original delivery that the run tried to open "
              "and did not find: %d" % len(attempted))
        for container, member in attempted:
            print("  %s :: %s" % (container, member))

    print("=== the assets of the port that the run read:")
    for name in sorted(assets):
        print("  %-32s %d file(s)" % (name, assets[name]))

    if temporary:
        os.unlink(trace)

    if opened:
        print("=== the run opened %d file(s) of the original delivery: the "
              "criterion is red" % len(opened))
        return 1
    if attempted:
        print("=== the run tried to open %d file(s) of the original delivery: the "
              "criterion is red" % len(attempted))
        return 1
    print("=== the run opened no file of the original delivery: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
