#!/usr/bin/env python3
"""Print the paths on stdin whose Git object is not a Git LFS pointer.

usage: python3 tools/guard_pointer_check.py staged
       python3 tools/guard_pointer_check.py rev <rev>

A path is a pointer when its blob is at most 1024 bytes and its first line
starts with `version https://git-lfs`.  All objects are read through one
`git cat-file --batch` process, so a directory with tens of thousands of
pointers (AssetsImproved/) is checked in one pass instead of one git process
per file.
"""
import io
import subprocess
import sys


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ("staged", "rev"):
        sys.stderr.write("usage: guard_pointer_check.py <staged|rev> [<rev>]\n")
        return 2
    mode = sys.argv[1]
    rev = sys.argv[2] if len(sys.argv) > 2 else "HEAD"
    paths = [line.rstrip("\n") for line in sys.stdin if line.rstrip("\n")]
    if not paths:
        return 0

    prefix = ":" if mode == "staged" else rev + ":"
    request = "".join(prefix + path + "\n" for path in paths).encode("utf-8")
    result = subprocess.run(["git", "cat-file", "--batch"],
                            input=request, stdout=subprocess.PIPE,
                            stderr=subprocess.DEVNULL, check=False)
    stream = io.BytesIO(result.stdout)

    bad = 0
    for path in paths:
        header = stream.readline()
        if not header:
            print(path)
            bad += 1
            continue
        parts = header.split()
        if len(parts) < 3 or parts[1] != b"blob":
            print(path)
            bad += 1
            continue
        try:
            size = int(parts[2])
        except ValueError:
            print(path)
            bad += 1
            continue
        content = stream.read(size)
        stream.read(1)
        first = content.split(b"\n", 1)[0] if content else b""
        if not (size <= 1024 and first.startswith(b"version https://git-lfs")):
            print(path)
            bad += 1

    return 0 if bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
