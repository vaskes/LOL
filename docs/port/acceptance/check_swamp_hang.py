#!/usr/bin/env python3
"""The gate of the hang of the swamp: the list of the types of the monsters.

The complaint of the operator (14.12.2026, 02:25): the engine hangs in the
swamp when the freezing spell wears off, and the log of the game is a flood
of the warning "Invalid EMC stack read attempt" of the lines 1868 and 1869
of lolcore/game/script/script_lol.cpp.

The call of the engine that hangs is `olol_countSpecificMonsters`: it reads
the list of the types of the monsters out of the stack of the EMC up to the
marker of the end of the list (-1).  The translation of the scripts into Lua
lost the marker (the signature of the call counts the cells of the stack by
the constant indexes of the body of the call, and the body reads the list
with a variable index), so the engine read the list past the top of the
stack, and the read past the end of the stack answers zero -- and zero is
not the marker of the end of the list, so the engine spun for ever.

The probe of this check puts the call of the engine into the translation of
the script of the level (LEVEL11.INF, the function 1024, the code of the
level), with a context of one cell (as the broken translation of 13.12.2026
made it) or of two cells (as the EMC of 1994 made it: the type and the
marker).  The run of the game is the same in the four runs: the load of the
save of the swamp, the walk of the party, and the end of the scenario.

    the binary without the guard, the context of one cell   the hang
    the binary without the guard, the context of two cells   the call returns
    the binary with the guard, the context of one cell       the call returns
    the binary with the guard, the context of two cells      the call returns

The usage:
    python3 docs/port/acceptance/check_swamp_hang.py --tree DIR --binary PATH
                                            [--saves DIR] [--timeout N]
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))

# the scenario: the load of the save of the swamp and the walk of the party
SCENARIO = os.path.join(ROOT, "docs", "port", "playthrough", "swamp-hang.txt")

# the probe: the code that goes into the translation of the level.  The
# marker of the end of the list (-1) is the second cell of the context of
# the broken translation is without: the probe with the marker is the call of
# 1994, the probe without it is the call of the broken translation.
PROBE = """    -- the probe of the wave W42.24
    local pctx = {}
    pctx[1] = 2
%s    print("the probe: the call of the engine %s the marker")
    RET = olol_countSpecificMonsters(pctx)
    print("the probe: the count of the monsters of the type 2 is " .. tostring(RET))
"""

# the function of the translation of the level that the probe goes into
ENTRY = "function M.level11_inf_f1024("


def find_save(directory):
    """The save of the swamp: the file whose description is SWAMPBUG."""
    if not os.path.isdir(directory):
        return None
    for name in sorted(os.listdir(directory)):
        path = os.path.join(directory, name)
        if not os.path.isfile(path):
            continue
        try:
            with open(path, "r", encoding="utf-8", errors="replace") as fh:
                data = json.load(fh)
        except (ValueError, OSError):
            continue
        if "SWAMPBUG" in str(data.get("description", "")).upper():
            return path
    return None


def strong_copy(path, directory):
    """The copy of the save of the operator: the party of the test is strong."""
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        data = json.load(fh)
    for character in data.get("characters", []):
        if not character.get("name"):
            continue
        character["hp"] = 9999
        character["hp_max"] = 9999
        character["mp"] = 9999
        character["mp_max"] = 9999
    os.makedirs(directory, exist_ok=True)
    out = os.path.join(directory, "lol.000")
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(data, fh)
    return out


def make_translations(source, target, marker):
    """The tree of the translations with the probe in the level."""
    if os.path.exists(target):
        shutil.rmtree(target)
    shutil.copytree(source, target)
    path = os.path.join(target, "LEVEL11.INF.lua")
    with open(path, "r", encoding="utf-8") as fh:
        text = fh.read()
    at = text.index(ENTRY)
    at = text.index("\n", at) + 1
    code = PROBE % ("    pctx[2] = -1\n" if marker else "",
                    "with" if marker else "without")
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text[:at] + code + text[at:])


def run(tree, binary, scripts, saves, timeout):
    """The run of the game: the count of the warnings and of the probe."""
    command = [os.path.join(tree, binary), "--path=.", "--lang=en",
               "--virtual-clock", "--scripts=" + scripts,
               "--input=" + SCENARIO, "--saves=" + saves,
               "--quit-iterations=200000"]
    try:
        proc = subprocess.run(command, cwd=tree, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, timeout=timeout)
        output = proc.stdout.decode("utf-8", "replace")
        code = proc.returncode
    except subprocess.TimeoutExpired as expired:
        output = (expired.stdout or b"").decode("utf-8", "replace")
        code = 124
    warnings = len(re.findall(r"Invalid EMC stack read", output))
    lines = {}
    for line in re.findall(r"script_lol.cpp', line (\d+)", output):
        lines[line] = lines.get(line, 0) + 1
    probe = len(re.findall(r"the probe:", output))
    return code, warnings, lines, probe


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--tree", default="/home/vaskes/loltest/LOL")
    parser.add_argument("--binary", default="build100/bin/lolcore")
    parser.add_argument("--saves", default=None)
    parser.add_argument("--timeout", type=int, default=90)
    args = parser.parse_args()

    saves = args.saves or os.path.join(args.tree, "saves")
    save = find_save(saves)
    if not save:
        print("the save of the swamp is not there: %s" % saves)
        return 1
    print("the save of the swamp: %s" % save)

    source = os.path.join(args.tree, "docs", "port", "scripts")
    work = tempfile.mkdtemp(prefix="swamp-hang-")
    try:
        strong = strong_copy(save, os.path.join(work, "saves"))
        print("the copy of the save: %s" % strong)
        for marker in (False, True):
            scripts = os.path.join(work, "scripts-with" if marker else "scripts-without")
            make_translations(source, scripts, marker)
            code, warnings, lines, probe = run(args.tree, args.binary, scripts,
                                               os.path.join(work, "saves"),
                                               args.timeout)
            print("--- the context of the probe: %s the marker" %
                  ("with" if marker else "without"))
            print("    the exit code: %d (124 = the hang)" % code)
            print("    the warnings of the EMC: %d" % warnings)
            for line in sorted(lines, key=lambda k: int(k)):
                print("        the line %s: %d" % (line, lines[line]))
            print("    the lines of the probe: %d" % probe)
    finally:
        shutil.rmtree(work, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
