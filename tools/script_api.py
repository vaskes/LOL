#!/usr/bin/env python3
"""The API of the scripts: the calls of the engine and their names.

The scripts call the engine through op_sysCall: the id of the call is the
index in the table of the engine functions (setupOpcodeTable() of
lolcore/game/script/script_lol.cpp, 192 ids).  This script pairs the table
with the census of the calls (the inventory of the scripts) and reports the
ids that the scripts call but the engine does not implement.

Usage:
  python3 tools/script_api.py [--repo /opt/lol] [--src .../script_lol.cpp]
"""
import argparse
import collections
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# A line of the table may carry a comment at its end: the compiler reads
# the call anyway, so the name of the call is read without the end of the
# line.  The table of the calls of the timer is a table of its own and
# stops the table of the calls of the engine.
RE_OPCODE = re.compile(r"^\s*Opcode\(([A-Za-z0-9_]+)\);")
RE_UNIMPL = re.compile(r"^\s*OpcodeUnImpl\(\);")


def read_table(path):
    """The table of the engine: the names in the order of the ids."""
    names = []
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        text = fh.read()
    start = text.find("void LoLEngine::setupOpcodeTable()")
    if start < 0:
        raise ValueError("setupOpcodeTable() is not found in %s" % path)
    end = text.find("lol::Array<const TIMOpcode *> *timTable", start)
    if end < 0:
        end = text.find("\n}\n", start)
    body = text[start:end]
    for line in body.splitlines():
        m = RE_OPCODE.match(line)
        if m:
            names.append(m.group(1))
            continue
        if RE_UNIMPL.match(line):
            names.append("(unimplemented)")
    return names


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=os.environ.get("LOL_REPO", "/opt/lol"))
    ap.add_argument("--src", default=None)
    ap.add_argument("--inventory", default=None)
    args = ap.parse_args()

    src = args.src or os.path.join(args.repo, "lolcore/game/script/script_lol.cpp")
    names = read_table(src)
    print("the table of the engine: %d ids (%s)" % (len(names), src))

    import script_inventory
    _, _, calls, _ = script_inventory.census(args.repo)

    used = set(calls)
    print("the ids the scripts call: %d" % len(used))
    print("")
    print("=== the ids ===")
    for ident in sorted(used):
        name = names[ident] if ident < len(names) else "(beyond the table)"
        mark = ""
        if name in ("(unimplemented)", "(beyond the table)"):
            mark = "   <-- NOT IMPLEMENTED"
        print("  id %3d  %-40s %6d%s" % (ident, name, calls.get(ident, 0), mark))

    free = [i for i in range(len(names)) if i not in used]
    print("")
    print("the ids the scripts do not call: %d" % len(free))


if __name__ == "__main__":
    main()
