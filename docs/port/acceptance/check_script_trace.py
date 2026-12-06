#!/usr/bin/env python3
"""The gate of the translation of the scripts of the game into Lua.

The oracle of the scripts is the interpreter of the port (the EMC of
lolcore/game/script/script.cpp) with the calls of the engine replaced by
the stubs of the table of tools/script_stubs.py.  The translation of the
scripts and the runtime of the translation have to give the same trace of
the calls of the engine for the same runs: that is what this check proves.

  the oracle       the interpreter of the EMC of the port
  the translation  the Lua of tools/script_lua.py, run by the interpreter
                   of Lua of the system
  the runtime      the same Lua, run by the runtime of the port
                   (lolcore/game/script/script_lua.cpp)

The runs are the functions of the table ORDR of the scripts of the game:
the engine calls them with the mask of the trigger, and the trace of the
calls of the engine is what the three sides have to agree on.

The scripts that are translated into Lua are the ones that the tree has a
translation for (docs/port/scripts/<NAME>.INF.lua).  The scripts that are
not translated yet are not in the gate: they run in the EMC.

What is checked
    T1  the oracle is built, and the translation is loaded.
    T2  the trace of the oracle and the trace of the translation are the
        same, word for word.
    T3  the trace of the oracle and the trace of the runtime are the same,
        word for word.
    T4  the runtime stops the script when the engine asks it to: the call of
        the level sets the instruction pointer of the script to zero, and
        the interpreter of the EMC stops the script there.  The script of
        the gate calls the engine and then it calls it again, and the second
        call must not happen.

The exit code is 0 when the check passes, 1 otherwise.

    usage: python3 docs/port/acceptance/check_script_trace.py [repo root] \
                                        [the name of a script ...]
"""
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.abspath(os.path.join(HERE, "..", ".."))

sys.path.insert(0, os.path.join(ROOT, "tools"))
import script_disasm as dis  # noqa: E402
import script_stubs as stubs  # noqa: E402

# the masks of the trigger that the engine uses: the function runs when the
# mask of the function and the mask of the call have a part in common
FLAGS = [0xFFFF, 0x0002, 0x0004, 0x0008, 0x0040, 0x0080, 0x0100, 0x0200,
         0x0400, 0x0800, 0x8000]

ORACLE_SRCS = [
    "lolcore/tools/check_emc_trace.cpp",
    "lolcore/game/script/script.cpp",
    "lolcore/game/script/lol_iff.cpp",
    "lolcore/platform/lol_string.cpp",
    "lolcore/platform/lol_types.cpp",
    "lolcore/platform/lol_stream.cpp",
    "lolcore/platform/lol_text.cpp",
]

RUNTIME_SRCS = [
    "lolcore/tools/check_lua_runtime.cpp",
    "lolcore/game/script/script_lua.cpp",
    "lolcore/game/script/script.cpp",
    "lolcore/game/script/lol_iff.cpp",
    "lolcore/platform/lol_string.cpp",
    "lolcore/platform/lol_types.cpp",
    "lolcore/platform/lol_stream.cpp",
    "lolcore/platform/lol_text.cpp",
]

DEFINES = ["-DENABLE_KYRA=1", "-DENABLE_KYRA1=1", "-DENABLE_LOL=1"]


def translated_scripts():
    """The scripts of the game that the tree has a translation for."""
    directory = os.path.join(ROOT, "docs", "port", "scripts")
    names = []
    for name in sorted(os.listdir(directory)):
        if name.endswith(".INF.lua") or name.endswith(".INI.lua"):
            names.append(name[:-len(".lua")])
    return names


def find_lua():
    for candidate in ("lua5.4", "lua", "lua5.3"):
        path = "/usr/bin/%s" % candidate
        if os.path.exists(path):
            return path
    return None


# the libraries of the system are not part of the port
LUA_SKIP = ("linit.c", "loslib.c", "liolib.c", "loadlib.c", "lcorolib.c",
            "ldblib.c")


def lua_sources():
    """The Lua of the tree: the runtime of the port is built with it."""
    directory = os.path.join(ROOT, "lolcore", "extern", "lua", "src")
    if not os.path.isdir(directory):
        return []
    names = [name for name in os.listdir(directory)
             if name.endswith(".c") and name not in LUA_SKIP]
    return sorted(os.path.join(directory, name) for name in names)


def compile_command(sources, work):
    """The command of the compiler of the port."""
    return ["g++", "-std=c++17", "-O1", "-w",
            "-I", os.path.join(ROOT, "lolcore", "tools", "fake"),
            "-I", os.path.join(ROOT, "lolcore"),
            "-I", os.path.join(ROOT, "host", "linux"),
            "-I", work] + DEFINES


def build_oracle(work):
    """The oracle: the interpreter of the port with the stubs of the engine."""
    header = os.path.join(work, "emc_stubs.h")
    stubs.write_cpp(header, stubs.read_calls(ROOT))
    binary = os.path.join(work, "check_emc_trace")
    command = compile_command([], work)
    command += [os.path.join(ROOT, src) for src in ORACLE_SRCS]
    command += ["-o", binary]
    proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if proc.returncode != 0:
        print("the oracle does not build:")
        print(proc.stdout.decode("utf-8", "replace"))
        return None
    return binary


def build_runtime(work):
    """The runtime: the translation with the stubs of the engine."""
    header = os.path.join(work, "emc_stubs.h")
    stubs.write_cpp(header, stubs.read_calls(ROOT))
    binary = os.path.join(work, "check_lua_runtime")

    objects = []
    for source in lua_sources():
        obj = os.path.join(work, os.path.basename(source) + ".o")
        command = ["cc", "-std=c99", "-O1", "-w", "-c", source, "-o", obj]
        proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if proc.returncode != 0:
            print("the Lua of the tree does not build: %s" % source)
            print(proc.stdout.decode("utf-8", "replace"))
            return None
        objects.append(obj)

    command = compile_command([], work)
    command += [os.path.join(ROOT, src) for src in RUNTIME_SRCS]
    command += objects
    command += ["-o", binary]
    proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if proc.returncode != 0:
        print("the runtime does not build:")
        print(proc.stdout.decode("utf-8", "replace"))
        return None
    return binary


def extract_scripts(work, wanted):
    """The scripts of the game, out of the packs of the CD."""
    out = os.path.join(work, "scripts")
    os.makedirs(out, exist_ok=True)
    scripts = []
    for name, pak, data in dis.read_scripts(ROOT):
        if name.upper() not in wanted:
            continue
        with open(os.path.join(out, name), "wb") as fh:
            fh.write(data)
        scripts.append((name, dis.Script(name, pak, data).decode()))
    return out, scripts


def make_scenario(scripts):
    """The runs: the functions of the table ORDR that the engine may call."""
    lines = []
    for name, script in scripts:
        for region in sorted(script.functions, key=lambda r: r["index"]):
            mask = script.words[region["descriptor"]]
            if mask == 0xFFFF:
                continue
            for flags in FLAGS:
                if not (mask & flags):
                    continue
                lines.append("%s %d %d" % (name, region["index"], flags))
    return lines


def context_of(lines, index):
    """The run that a line of the trace belongs to: the script, the function."""
    script = "?"
    func = "?"
    for i in range(index, -1, -1):
        if func == "?" and lines[i].startswith("FUNC "):
            func = lines[i][5:]
        if lines[i].startswith("SCRIPT "):
            script = lines[i][7:]
            break
    return script, func


def compare(label, expected, actual):
    """The difference between the trace of the oracle and another trace."""
    if len(expected) != len(actual):
        script, func = context_of(expected, min(len(expected), len(actual)))
        return ("the trace of the oracle has %d lines, the trace of the %s has %d "
                "(the script %s, the function %s)"
                % (len(expected), label, len(actual), script, func))
    for i in range(min(len(expected), len(actual))):
        if expected[i] != actual[i]:
            script, func = context_of(expected, i)
            return ("the line %d (the script %s, the function %s): the oracle "
                    "says %r, the %s says %r"
                    % (i + 1, script, func, expected[i], label, actual[i]))
    return None


def main():
    work = tempfile.mkdtemp(prefix="emc-trace-")
    try:
        all_translated = translated_scripts()
        wanted = [name.upper() for name in sys.argv[2:]] or all_translated
        missing = [name for name in wanted if name not in all_translated]
        if missing:
            print("FAIL the scripts without a translation: %s" % ", ".join(missing))
            return 1

        oracle = build_oracle(work)
        if not oracle:
            return 1
        runtime = build_runtime(work)
        if not runtime:
            return 1

        script_dir, scripts = extract_scripts(work, wanted)
        if len(scripts) != len(wanted):
            print("FAIL the scripts of the packs: %d of %d"
                  % (len(scripts), len(wanted)))
            return 1

        scenario = os.path.join(work, "runs.txt")
        with open(scenario, "w", encoding="utf-8") as fh:
            fh.write("\n".join(make_scenario(scripts)) + "\n")

        stubs.write_lua(os.path.join(work, "emc_stubs.lua"), stubs.read_calls(ROOT))

        trace_emc = os.path.join(work, "trace_emc.txt")
        proc = subprocess.run([oracle, script_dir, scenario, trace_emc],
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if proc.returncode != 0:
            print("the oracle fails:")
            print(proc.stdout.decode("utf-8", "replace")[:2000])
            return 1

        with open(trace_emc, "r", encoding="utf-8") as fh:
            lines_emc = fh.read().splitlines()

        translations = os.path.join(ROOT, "docs", "port", "scripts")
        trace_runtime = os.path.join(work, "trace_runtime.txt")
        # the script of the gate of the stop of the script: the runtime has
        # to stop the script when the engine asks it to
        shutil.copy(os.path.join(HERE, "halt_script.lua"),
                    os.path.join(work, "halt_script.lua"))
        proc = subprocess.run([runtime, script_dir, scenario, translations,
                               trace_runtime, work],
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if proc.returncode != 0:
            print("the runtime fails:")
            print(proc.stdout.decode("utf-8", "replace")[:2000])
            return 1
        # the checks of the tool of the runtime: the stop of the script
        output = proc.stdout.decode("utf-8", "replace").strip()
        if output:
            print(output)

        with open(trace_runtime, "r", encoding="utf-8") as fh:
            lines_runtime = fh.read().splitlines()

        lua = find_lua()
        lines_lua = []
        if lua:
            proc = subprocess.run([lua, os.path.join(HERE, "emc_trace.lua"), scenario,
                                   translations, os.path.join(work, "emc_stubs.lua")],
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            if proc.returncode != 0:
                print("the translation fails:")
                print(proc.stdout.decode("utf-8", "replace")[:2000])
                return 1
            lines_lua = proc.stdout.decode("utf-8", "replace").splitlines()
        else:
            print("the check of the translation is skipped (there is no Lua)")

        print("the scripts: %d, the runs: %d, the calls of the engine: %d"
              % (len(scripts), len(make_scenario(scripts)),
                 len([l for l in lines_emc if l.startswith("CALL")])))

        failures = []
        if lua:
            problem = compare("the translation", lines_emc, lines_lua)
            if problem:
                failures.append(problem)
        problem = compare("the runtime", lines_emc, lines_runtime)
        if problem:
            failures.append(problem)

        if failures:
            for line in failures:
                print("FAIL %s" % line)
            return 1

        print("the check of the trace of the scripts: ok")
        return 0
    finally:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
