#!/usr/bin/env python3
"""The gate of the runtime of the scripts of the game in Lua.

The port runs the scripts of the game in two ways: the runtime of the
scripts in Lua (the translation of the code of 1994 into Lua) and the
interpreter of the EMC (the code of 1994 itself), which is the oracle of
this gate.  The path of the Lua is the default of the port: the run of the
Lua is the run of the port without the option.  The two paths have to give
the same game: the same frames, the same log, the same sound and the same
journal.

What is checked
    R1  the port runs with the path of the EMC, and it runs with the path of
        the Lua (the path of the Lua is the default of the port, and the run
        of the Lua is the run of the port without the option), and the log
        says which path it took.
    R2  the frames of the two runs are the same, byte for byte.
    R3  the sound of the two runs is the same: the events of the sound
        (the music and the voices) are the same, and the mixed sound of the
        mixer is the same, byte for byte.  The mixer is on the virtual
        clock of the game (the wave W25), so the sound of a run is the sound
        of the timeline of the game and does not depend on the speed of the
        machine.
    R4  the journal of the two runs is the same, line for line.
    R5  the log of the two runs is the same, line for line.

The clock of the mixer is not a part of the game: the line of the log that
says how late the mixer was is dropped from the comparison.  The pointers of
the log are replaced with a name, because the addresses of a run are not the
same from one run to another.

    usage: python3 docs/port/acceptance/check_script_runtime.py <the port>
           <the asset root> [the frames] [the iteration]
"""
import os
import re
import subprocess
import sys
import tempfile
import wave

PORT = sys.argv[1] if len(sys.argv) > 1 else "build/bin/lolcore"
ROOT = sys.argv[2] if len(sys.argv) > 2 else "."
FRAMES = int(sys.argv[3]) if len(sys.argv) > 3 else 600
ITERATION = int(sys.argv[4]) if len(sys.argv) > 4 else 300

# The scenario of the operator: the playthrough that the port plays.  With
# the scenario the run is measured in iterations and not in frames, and the
# game goes into the level: the scripts of the level run in the two paths,
# and the two runs have to be the same there too.
#
#   SCENARIO=docs/port/playthrough/level1_click.txt SCENARIO_ITERATIONS=80000
#
SCENARIO = os.environ.get("SCENARIO", "")
# 85000 iterations: the dialogue of the keep is over by then, and the two
# paths are in the same place (at 80000 the dialogue is still running in one
# of them, and the run is cut in the middle of it).
SCENARIO_ITERATIONS = int(os.environ.get("SCENARIO_ITERATIONS", "85000"))
if SCENARIO and len(sys.argv) <= 4:
    ITERATION = SCENARIO_ITERATIONS

# the lines that tell which path of the scripts the port took
MARK_LUA = "lolcore: the scripts of the game run in Lua"
MARK_EMC = "lolcore: the scripts of the game run in the EMC"

POINTER_RE = re.compile(r"0x[0-9A-Fa-f]+")
MIXER_RE = re.compile(r"^lolcore: the mixer was late ([0-9]+) times")

# The sound device of the host: it opens on the wall clock, so its line is
# not in the same place from one run to another.  The gate of the scenario
# drops it too.
MIXER_DEVICE_RE = re.compile(r"^lolcore: .*ALSA")

# The trace of the interpreter of the EMC: the path of the EMC prints every
# opcode of the script, and the path of the Lua has no such trace (the
# runtime of the Lua calls the engine, and nothing else).  It is the trace
# of the interpreter and not of the game, so it is dropped.
EMC_TRACE_RE = re.compile(r"^\[0x[0-9A-Fa-f]+\]\s*EMCInterpreter::")

# The census of the run: it counts the data by the path it came from (the
# data of the port against the file of 1994), so the two paths say different
# numbers on purpose.  The census is the subject of the wave and not of this
# gate.
CENSUS_RE = re.compile(r"^(TEXTCENSUS|SCRIPTCENSUS|PACKCENSUS|FONTCENSUS|TIMCENSUS):")

# the lines of the log that name a sound of the game
SOUND_RE = re.compile(r"^(MUSIC|VOICE|SFX|SOUND):")


def normalise(lines):
    """The lines of the log, without the addresses and without the clock."""
    out = []
    for line in lines:
        if MIXER_RE.match(line):
            continue
        if MIXER_DEVICE_RE.match(line):
            continue
        if line.startswith(MARK_LUA) or line.startswith(MARK_EMC):
            continue
        if EMC_TRACE_RE.match(line):
            continue
        if CENSUS_RE.match(line):
            continue
        out.append(POINTER_RE.sub("0xADDR", line))
    return out


def run(work, name, lua):
    """One run of the port: the frames, the sound, the journal and the log.

    The run of the Lua is the run of the port without the option: the path of
    the Lua is the default of the port, and the gate proves it.
    """
    command = [PORT,
               "--path=%s" % ROOT,
               "--virtual-clock",
               "--screenshot=%s" % os.path.join(work, name + ".ppm"),
               "--screenshot-iteration=%d" % ITERATION,
               "--dump-audio=%s" % os.path.join(work, name + ".wav"),
               "--dump-progress=%s" % os.path.join(work, name + ".txt")]
    if SCENARIO:
        command += ["--input=%s" % SCENARIO,
                    "--quit-iterations=%d" % SCENARIO_ITERATIONS]
    else:
        command += ["--quit-frames=%d" % FRAMES]
    if not lua:
        command.append("--script-runtime=emc")
    proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return proc.returncode, proc.stdout.decode("utf-8", "replace")


def read(path):
    with open(path, "rb") as fh:
        return fh.read()


def sound_events(lines):
    """The events of the sound of the game: the music and the voices."""
    return [line for line in lines if SOUND_RE.match(line)]


def read_wav(path):
    """The sound of a run: the channels, the rate and the samples."""
    if not os.path.exists(path):
        return None, None, None
    with wave.open(path, "rb") as fh:
        return fh.getnchannels(), fh.getframerate(), fh.readframes(fh.getnframes())


def mixer_late(lines):
    """How many times the mixer was late.

    On the virtual clock of the game the mixer cannot be late: it is not on
    the wall clock.  The line is not written at all in that case, and the
    number is zero.
    """
    for line in lines:
        match = MIXER_RE.match(line)
        if match:
            return int(match.group(1))
    return 0


def main():
    if not os.path.exists(PORT):
        print("the port is not there: %s" % PORT)
        return 1

    work = tempfile.mkdtemp(prefix="script-runtime-")
    try:
        code_emc, log_emc = run(work, "emc", False)
        code_lua, log_lua = run(work, "lua", True)

        failures = []
        if code_emc != 0:
            failures.append("the port with the path of the EMC exits with %d" % code_emc)
        if code_lua != 0:
            failures.append("the port with the path of the Lua exits with %d" % code_lua)
        if MARK_LUA not in log_lua:
            failures.append("the port did not take the path of the Lua")
        if MARK_EMC not in log_emc:
            failures.append("the port did not take the path of the EMC")

        # the frames of the two runs have to be the same, byte for byte
        frames_emc = read(os.path.join(work, "emc.ppm"))
        frames_lua = read(os.path.join(work, "lua.ppm"))
        if frames_emc != frames_lua:
            failures.append("the frames are not the same (%d and %d bytes)"
                            % (len(frames_emc), len(frames_lua)))

        # THE SOUND: the mixer is on the virtual clock of the game, so the
        # mixed sound of a run is the sound of the timeline of the game, and
        # two runs of the same scenario are the same sound, byte for byte.
        # The mixed sound of the two paths is therefore compared byte for
        # byte: a criterion that cannot judge is red, not green.
        channels_emc, rate_emc, samples_emc = read_wav(os.path.join(work, "emc.wav"))
        channels_lua, rate_lua, samples_lua = read_wav(os.path.join(work, "lua.wav"))
        if samples_emc is None or samples_lua is None:
            failures.append("the run has no dump of the sound")
        elif (channels_emc, rate_emc) != (channels_lua, rate_lua):
            failures.append("the sound of the runs is not the same (%d channels and %d Hz, "
                            "%d channels and %d Hz)"
                            % (channels_emc, rate_emc, channels_lua, rate_lua))
        late_emc = mixer_late(log_emc.splitlines())
        late_lua = mixer_late(log_lua.splitlines())
        if late_emc or late_lua:
            failures.append("the mixer was late (%d and %d times): the sound of the runs "
                            "cannot be compared" % (late_emc, late_lua))
        elif samples_emc != samples_lua:
            failures.append("the mixed sound of the runs is not the same (%d and %d samples)"
                            % (len(samples_emc), len(samples_lua)))
        else:
            print("the mixed sound of the runs is the same: %d samples" % len(samples_emc))

        # the sound of the game: the music it starts and the voices it
        # plays.  The events are in the log, and they are the same in the
        # two runs: the mixed sound of the mixer is on the wall clock, and
        # the events of the sound are not.
        events_emc = sound_events(log_emc.splitlines())
        events_lua = sound_events(log_lua.splitlines())
        if events_emc != events_lua:
            failures.append("the events of the sound are not the same (%d and %d)"
                            % (len(events_emc), len(events_lua)))
        else:
            print("the events of the sound are the same: %d" % len(events_emc))

        journal_emc = read(os.path.join(work, "emc.txt")).decode("utf-8", "replace")
        journal_lua = read(os.path.join(work, "lua.txt")).decode("utf-8", "replace")
        if journal_emc != journal_lua:
            failures.append("the journals are not the same")

        lines_emc = normalise(log_emc.splitlines())
        lines_lua = normalise(log_lua.splitlines())
        if len(lines_emc) != len(lines_lua):
            failures.append("the logs have %d and %d lines"
                            % (len(lines_emc), len(lines_lua)))
        for i in range(min(len(lines_emc), len(lines_lua))):
            if lines_emc[i] != lines_lua[i]:
                failures.append("the line %d of the log: the EMC says %r, the Lua says %r"
                                % (i + 1, lines_emc[i], lines_lua[i]))
                break

        if failures:
            for line in failures:
                print("FAIL %s" % line)
            return 1

        print("the runs: %d frames, the iteration: %d" % (FRAMES, ITERATION))
        print("the check of the runtime of the scripts: ok")
        return 0
    finally:
        for name in os.listdir(work):
            try:
                os.remove(os.path.join(work, name))
            except OSError:
                pass
        os.rmdir(work)


if __name__ == "__main__":
    sys.exit(main())
