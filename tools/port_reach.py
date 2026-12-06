#!/usr/bin/env python3
"""Phase 3.0 inventory helper (read-only).

Computes, from the already-built objects of the port tree, which framework
translation units the LoL-specific code actually depends on.

Two views:
  1. include closure  - header level, taken from the .d dependency stubs
  2. symbol closure   - object level, taken from nm(1) over the .o files

The symbol closure is the one that decides the extraction: it is the set of
framework objects that must either be replaced by our own code or dropped.
"""

import os
import re
import subprocess
import sys
from collections import defaultdict

PORT = "/workspace/lol/port"
OBJ = os.path.join(PORT, "build", "obj")
OUT = "/workspace/lol/port/build/w3_closure.txt"

DEF_RE = re.compile(r"^([0-9a-f]+)\s+([A-Za-z])\s+(.*)$")
UNDEF_RE = re.compile(r"^\s+U\s+(.*)$")


def obj_files():
    out = []
    for dirpath, _dirs, files in os.walk(OBJ):
        for f in files:
            if f.endswith(".o"):
                out.append(os.path.join(dirpath, f))
    return sorted(out)


def obj_to_src(o):
    rel = os.path.relpath(o, OBJ)
    return "src/" + rel[:-2] + ".cpp"


_cache = {}


def nm(path):
    """Return (defined, undefined) symbol name sets for one object file."""
    if path in _cache:
        return _cache[path]
    defined = set()
    undef = set()
    r = subprocess.run(["nm", "-C", "--defined-only", path],
                       capture_output=True, text=True)
    for line in r.stdout.splitlines():
        m = DEF_RE.match(line)
        if m and m.group(2) in "TtWwVvDdBbRr":
            defined.add(m.group(3))
    r = subprocess.run(["nm", "-C", "-u", path], capture_output=True, text=True)
    for line in r.stdout.splitlines():
        m = UNDEF_RE.match(line)
        if m:
            undef.add(m.group(1))
    _cache[path] = (defined, undef)
    return defined, undef


def main():
    objs = obj_files()
    print("objects: %d" % len(objs))

    owners = defaultdict(list)
    undef_by = {}
    for o in objs:
        d, u = nm(o)
        undef_by[o] = u
        for s in d:
            owners[s].append(o)

    seeds = [o for o in objs if re.search(r"_lol\.o$|/lol\.o$", o)]
    print("seeds: %d" % len(seeds))

    reached = set()
    queue = list(seeds)
    while queue:
        cur = queue.pop()
        if cur in reached:
            continue
        reached.add(cur)
        for sym in undef_by[cur]:
            for provider in owners.get(sym, ()):
                if provider != cur and provider not in reached:
                    queue.append(provider)

    kyra = sorted(obj_to_src(o) for o in reached if "/engines/kyra/" in obj_to_src(o))
    framework = set()
    for o in reached:
        src = obj_to_src(o)
        if "/engines/kyra/" in src:
            continue
        framework.add(src)

    print()
    print("=== closure from LoL objects: %d objects ===" % len(reached))
    print("--- kyra engine objects reached: %d ---" % len(kyra))
    for s in kyra:
        print("  %s" % s)

    groups = defaultdict(list)
    for src in framework:
        parts = src.split("/")
        top = "/".join(parts[:2]) if len(parts) > 1 else parts[0]
        groups[top].append(src)
    print()
    print("--- framework groups reached ---")
    for g in sorted(groups):
        print("  %-24s %d" % (g, len(groups[g])))

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as fh:
        fh.write("# symbol closure from the LoL objects\n")
        fh.write("KYRA %d\n" % len(kyra))
        for s in kyra:
            fh.write(s + "\n")
        fh.write("FRAMEWORK %d\n" % len(framework))
        for g in sorted(groups):
            for s in sorted(groups[g]):
                fh.write(s + "\n")
    print("\nwrote %s" % OUT)


if __name__ == "__main__":
    main()
