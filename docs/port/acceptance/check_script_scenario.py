#!/usr/bin/env python3
"""The gate of the scenario of the operator: the game from the title screen
through the menu of the game and the choice of the hero into the first
level, with both paths of the scripts.

The port runs the scripts of the game in two ways: the runtime of the
scripts in Lua (the translation of the code of 1994 into Lua) and the
interpreter of the EMC (the code of 1994 itself), which is the oracle of
this gate.  The path of the Lua is the default of the port: the run of the
Lua is the run of the port without the option.  The gate of the runtime
(check_script_runtime.py) plays the intro of the game and stops there, but
the script of the startup of the game (ONETIME.INF) runs later: after the
menu of the game and the choice of the hero.  The crash of the runtime was
there, and this gate is the one that sees it.

The scenario is the playthrough that the port plays itself
(docs/port/playthrough/level1.txt).  The game plays it without the save
files of the player (--saves points to an empty directory), so the menu of
the game is the menu of a new game.  Another playthrough can be given as the
last argument of the gate: the one with a click in the room
(docs/port/playthrough/level1_click.txt) is the scenario of the operator.

What is checked
    S1  the port runs the scenario with the path of the EMC, and with the
        path of the Lua (the path of the Lua is the default of the port,
        and the run of the Lua is the run of the port without the option),
        and both runs end with the code 0: the game does not die and no
        script of the game fails.  The error of the port goes to the stderr,
        so both streams of the run are looked at.
    S2  the game reached the first level: the journal says where it is.
    S3  the frames of the two runs are the same, byte for byte.
    S4  the journals of the two runs are the same, line for line.
    S5  the logs of the two runs are the same, line for line.  The trace
        of the interpreter of the EMC is not the log of the game: it is
        only in the run of the EMC, and it is dropped.  The addresses are
        replaced with a name, and the clock of the wall is replaced with a
        name: they are not the same from one run to another.

The known differences
    There are none: the two paths of the scripts give the same game.  The
    model of the memory of the stack of the EMC (the wave W10.5) is done,
    and the two differences that the gate named before are closed: the cell
    of the frame that the script of the game does not fill (the old base
    pointer, 101) is in the model of the frame, and the closing of the game
    in the middle of a dialogue stops the script of the game in the run of
    the Lua, the way the interpreter of the EMC does.

    usage: python3 docs/port/acceptance/check_script_scenario.py <the port>
           <the asset root> [the iterations] [the frame of the screenshot]
           [the playthrough]
"""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = sys.argv[1] if len(sys.argv) > 1 else "build/bin/lolcore"
ROOT = sys.argv[2] if len(sys.argv) > 2 else "."
ITERATIONS = int(sys.argv[3]) if len(sys.argv) > 3 else 30000
SHOT_ITERATION = int(sys.argv[4]) if len(sys.argv) > 4 else 26000

# the playthrough that the port plays itself: another playthrough can be
# given as the last argument of the gate
SCENARIO = sys.argv[5] if len(sys.argv) > 5 else os.path.join(
    HERE, "..", "playthrough", "level1.txt")

# the lines that say which path of the scripts the port took
MARK_LUA = "lolcore: the scripts of the game run in Lua"
MARK_EMC = "lolcore: the scripts of the game run in the EMC"

# the error of the port: it goes to the stderr and not to the stdout
ERROR_SCRIPT = "ERROR: the script"
# the line of the host that says that the game stopped because of a script
FAILURE_GAME = "the script of the game failed"

POINTER_RE = re.compile(r"0x[0-9a-f]+")
CLOCK_RE = re.compile(r"t=[0-9]+ms")
MIXER_RE = re.compile(r"^lolcore: the mixer was late ([0-9]+) times")
# the trace of the interpreter of the EMC: it is not the log of the game
INTERPRETER_RE = re.compile(r"EMCInterpreter::op_")
# the journal of the game: it is compared on its own
PROGRESS_RE = re.compile(r"^progress: ")
# the mixer runs on the wall clock: its lines are not in the same place from
# one run to another (the device opens when the wall clock says so)
MIXER_DEVICE_RE = re.compile(r"^lolcore: the mixer ")
MIXER_DEVICE_RE2 = re.compile(r"^lolcore: .*ALSA")


def normalise(lines):
    """The lines of the log, without the addresses and without the clock."""
    out = []
    for line in lines:
        if MIXER_RE.match(line):
            continue
        if line.startswith(MARK_LUA) or line.startswith(MARK_EMC):
            continue
        if INTERPRETER_RE.search(line):
            continue
        if PROGRESS_RE.match(line):
            continue
        if MIXER_DEVICE_RE.match(line):
            continue
        if MIXER_DEVICE_RE2.match(line):
            continue
        out.append(CLOCK_RE.sub("t=T", POINTER_RE.sub("0xADDR", line)))
    return out


def run(work, name, lua):
    """One run of the port: the frames, the journal and the log."""
    saves = os.path.join(work, name + "-saves")
    os.makedirs(saves)
    command = [PORT,
               "--path=%s" % ROOT,
               "--quit-iterations=%d" % ITERATIONS,
               "--virtual-clock",
               "--trace-input",
               "--input=%s" % SCENARIO,
               "--saves=%s" % saves,
               "--screenshot=%s" % os.path.join(work, name + ".ppm"),
               "--screenshot-iteration=%d" % SHOT_ITERATION,
               "--dump-progress=%s" % os.path.join(work, name + ".txt")]
    if not lua:
        command.append("--script-runtime=emc")
    proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    return (proc.returncode,
            proc.stdout.decode("utf-8", "replace"),
            proc.stderr.decode("utf-8", "replace"))


def read(path):
    with open(path, "rb") as fh:
        return fh.read()


def first_difference(lines_a, lines_b):
    """The first line where the two logs differ."""
    for i in range(min(len(lines_a), len(lines_b))):
        if lines_a[i] != lines_b[i]:
            return i, lines_a[i], lines_b[i]
    if len(lines_a) != len(lines_b):
        return min(len(lines_a), len(lines_b)), None, None
    return None, None, None


def main():
    if not os.path.exists(PORT):
        print("the port is not there: %s" % PORT)
        return 1
    if not os.path.exists(SCENARIO):
        print("the scenario is not there: %s" % SCENARIO)
        return 1

    work = tempfile.mkdtemp(prefix="script-scenario-")
    failures = []
    try:
        code_emc, out_emc, err_emc = run(work, "emc", False)
        code_lua, out_lua, err_lua = run(work, "lua", True)

        # S1: both runs end without a crash and without a failed script
        if code_emc != 0:
            failures.append("the port with the path of the EMC exits with %d" % code_emc)
        if code_lua != 0:
            failures.append("the port with the path of the Lua exits with %d" % code_lua)
        if MARK_LUA not in out_lua:
            failures.append("the port did not take the path of the Lua")
        if MARK_EMC not in out_emc:
            failures.append("the port did not take the path of the EMC")
        # the error of the port goes to the stderr: the failure of a script
        # of the game is there and not in the stdout, and the log of the game
        # is there too.  Both streams of the run are looked at.
        for name, text in (("the stdout", out_lua), ("the stderr", err_lua)):
            for line in text.splitlines():
                if ERROR_SCRIPT in line:
                    failures.append("a script of the game failed (%s): %s"
                                    % (name, line.strip()))
                    break
        if FAILURE_GAME in out_lua or FAILURE_GAME in err_lua:
            failures.append("the port says that the script of the game failed")

        # S2: the game reached the first level
        journal_lua = read(os.path.join(work, "lua.txt")).decode("utf-8", "replace")
        journal_emc = read(os.path.join(work, "emc.txt")).decode("utf-8", "replace")
        if "location: (none)" in journal_lua:
            failures.append("the game did not reach the level of the scenario")

        # S3: the frames of the two runs are the same
        frames_emc = read(os.path.join(work, "emc.ppm"))
        frames_lua = read(os.path.join(work, "lua.ppm"))
        if frames_emc != frames_lua:
            failures.append("the frames are not the same (%d and %d bytes)"
                            % (len(frames_emc), len(frames_lua)))

        # S4: the journals of the two runs are the same
        if journal_emc != journal_lua:
            lines_emc = journal_emc.splitlines()
            lines_lua = journal_lua.splitlines()
            index, one, two = first_difference(lines_emc, lines_lua)
            failures.append("the journals are not the same: the line %d: the EMC says %r, "
                            "the Lua says %r" % (index + 1, one, two))

        # S5: the logs of the two runs are the same
        for what, text_emc, text_lua in (("the log of the game", out_emc, out_lua),
                                          ("the log of the host", err_emc, err_lua)):
            lines_emc = normalise(text_emc.splitlines())
            lines_lua = normalise(text_lua.splitlines())
            index, one, two = first_difference(lines_emc, lines_lua)
            if index is not None:
                failures.append("%s is not the same: the line %d: the EMC says %r, "
                                "the Lua says %r" % (what, index + 1, one, two))

        if failures:
            for line in failures:
                print("FAIL %s" % line)
            return 1

        print("the scenario: %d iterations, the frame of the screenshot: %d"
              % (ITERATIONS, SHOT_ITERATION))
        print("the game reached: %s" % [l for l in journal_lua.splitlines()
                                         if l.startswith("location:")][0])
        print("the check of the scenario of the scripts: ok")
        return 0
    finally:
        for name in os.listdir(work):
            path = os.path.join(work, name)
            try:
                if os.path.isdir(path):
                    os.rmdir(path)
                else:
                    os.remove(path)
            except OSError:
                pass
        os.rmdir(work)


if __name__ == "__main__":
    sys.exit(main())
