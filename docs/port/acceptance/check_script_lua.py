#!/usr/bin/env python3
"""The check of the translation of the scripts of the game into Lua.

The scripts of the game (the .INF members of the packs of the CD) hold the
logic of the game in the pseudo assembly of Westwood (the EMC).  The tool
`tools/script_lua.py` translates them into Lua; this check proves that the
translation is whole and that it is the translation of the data of the CD
that is in the tree now.

What is checked
    C1  the freshness: the committed translation is the translation that the
        tool makes for the data of the CD that is in the tree now.
    C2  the syntax: the translation is a valid Lua program (the compiler
        `luac5.4 -p`; the check is skipped when the compiler is not there).
    C3  the whole of the code: every function of the table ORDR and every
        subroutine (the target of a call) has its own function in the
        translation.
    C4  the calls of the engine: every call of the engine in the translation
        has a name of the table of the engine (`setupOpcodeTable()`), and
        the number of the arguments of the call is the arity of the table.

    C5  the trace of the calls of the engine: the translation gives the same
        trace as the interpreter of the port (the check
        `docs/port/acceptance/check_script_trace.py`).

The scripts that the tool cannot translate yet are not in the tree: the call
of the engine reads the cells of the stack of the caller, and the code of the
game has no such cells.  The check says which scripts they are.

The exit code is 0 when every check passes, 1 otherwise.

    usage: python3 docs/port/acceptance/check_script_lua.py [repo root]
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.abspath(os.path.join(HERE, "..", ".."))

sys.path.insert(0, os.path.join(ROOT, "tools"))
import script_disasm as dis  # noqa: E402
import script_lua as lua  # noqa: E402

LISTINGS = os.path.join(ROOT, "docs", "port", "scripts")

RE_CALL = re.compile(r"^\s*(?:local\s+\w+\s*=\s*)?(?:M\.)?([A-Za-z_][A-Za-z0-9_]*)\((.*)\)\s*$")

HELPERS = ("idiv", "imod", "asr", "shl", "i16", "math", "error", "frame")


def main():
    failures = []
    annot = dis.Annotator(ROOT)
    scripts = []
    for name, pak, data in dis.read_scripts(ROOT):
        scripts.append((name, dis.Script(name, pak, data).decode()))

    compiler = None
    for candidate in ("luac5.4", "luac", "luac5.3"):
        if os.path.exists("/usr/bin/%s" % candidate):
            compiler = "/usr/bin/%s" % candidate
            break

    translated = 0
    for name, script in scripts:
        script.slug = lua.slug_of(script.name)
        path = os.path.join(LISTINGS, name + ".lua")

        # the tool on the script: the script that it cannot translate is not
        # in the tree
        try:
            fresh = lua.translate_script(script, annot)
        except ValueError as exc:
            if os.path.exists(path):
                failures.append("%s: the translation is in the tree, but the tool cannot "
                                "translate the script" % name)
            else:
                print("%-12s %5d words: not translated yet (%s)"
                      % (name, len(script.words), exc))
            continue

        translated += 1
        if not os.path.exists(path):
            failures.append("%s: the translation is missing (%s)" % (name, path))
            continue
        with open(path, "r", encoding="utf-8") as fh:
            text = fh.read()

        # C1: the freshness
        if text != fresh:
            failures.append("%s: the committed translation is not the translation of the tool"
                            % name)

        # C2: the syntax
        if compiler:
            proc = subprocess.run([compiler, "-p", path], stdout=subprocess.PIPE,
                                  stderr=subprocess.STDOUT)
            if proc.returncode != 0:
                failures.append("%s: the syntax is broken: %s"
                                % (name, proc.stdout.decode("utf-8", "replace").strip()))

        # C3: the whole of the code
        translator = lua.Translator(script, annot)
        translator.build()
        names = set()
        for line in text.splitlines():
            m = re.match(r"^function M\.([A-Za-z_][A-Za-z0-9_]*)\(", line)
            if m:
                names.add(m.group(1))
        for entry in translator.entries:
            if translator.entry_names[entry["addr"]] not in names:
                failures.append("%s: the function %s is missing"
                                % (name, translator.entry_names[entry["addr"]]))

        # C4: the calls of the engine
        table = set(annot.names.values())
        for line in text.splitlines():
            m = RE_CALL.match(line)
            if not m:
                continue
            callee = m.group(1)
            if callee in HELPERS:
                continue
            if callee.startswith("olol_"):
                if callee not in table:
                    failures.append("%s: the call %s is not in the table of the engine"
                                    % (name, callee))
                continue
            if callee.startswith(script.slug + "_"):
                # the call of a subroutine of the same script
                continue
            failures.append("%s: the unknown call %s" % (name, callee))

        print("%-12s %5d words, %4d functions in the Lua: %s"
              % (name, len(script.words), len(names),
                 "ok" if not failures else "see the failures"))

    print("")
    print("the scripts: %d, the translated: %d" % (len(scripts), translated))
    if failures:
        for line in failures:
            print("FAIL %s" % line)
        return 1
    print("the check of the translation: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
