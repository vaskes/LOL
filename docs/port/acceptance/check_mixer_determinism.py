#!/usr/bin/env python3
"""The sound of the game does not depend on the speed of the machine.

The mixer of the host is on the virtual clock of the game: the mixed sound
of a run is the sound of the timeline of the game, and two runs of the same
scenario are the same sound, byte for byte.

Before the wave W25 the mixer was on the wall clock.  The game waits for the
voice (the dialogue of the game goes on when the voice is over), and the
voice was over when the thread of the mixer had mixed its samples: the
tempo of the dialogue was then the speed of the machine, and the gate of the
runtime of the scripts was red on some waves and green on others, with the
same build and the same scenario.

What is checked
    D1  the two runs of the same scenario mix the same sound, byte for byte.
    D2  the mixer is not late: it is on the clock of the game, and a step of
        it cannot be late.
    D3  THE CONTROL: the comparison of the instrument can see a difference
        of one sample.  A detector that cannot see the difference cannot
        certify that there is none.

The usage:
    check_mixer_determinism.py <the port> <the asset root> [the iterations]

The environment:
    SCENARIO  the scenario of the playthrough (the default is the click of
              the level 1)
"""
import os
import re
import subprocess
import sys
import tempfile
import wave

PORT = sys.argv[1] if len(sys.argv) > 1 else "build/bin/lolcore"
ROOT = sys.argv[2] if len(sys.argv) > 2 else "."
ITERATIONS = int(sys.argv[3]) if len(sys.argv) > 3 else 20000

SCENARIO = os.environ.get("SCENARIO", "docs/port/playthrough/level1_click.txt")

# the line of the log that says how late the mixer was: on the virtual clock
# of the game the mixer is not on the wall clock, and it cannot be late.
LATE_RE = re.compile(r"^lolcore: the mixer was late ([0-9]+) times")
# the line of the log that says that the mixer is on the clock of the game.
VIRTUAL_RE = re.compile(r"^lolcore: the mixer is on the virtual clock of the game")


def run(work, name):
    """One run of the port: the dump of the mixed sound and the log."""
    command = [PORT,
               "--path=%s" % ROOT,
               "--virtual-clock",
               "--input=%s" % SCENARIO,
               "--quit-iterations=%d" % ITERATIONS,
               "--dump-audio=%s" % os.path.join(work, name + ".wav")]
    proc = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return proc.returncode, proc.stdout.decode("utf-8", "replace")


def read_wav(path):
    """The sound of a run: the channels, the rate and the samples."""
    if not os.path.exists(path):
        return None, None, None
    with wave.open(path, "rb") as fh:
        return fh.getnchannels(), fh.getframerate(), fh.readframes(fh.getnframes())


def late_steps(lines):
    """How many times the mixer was late: on the clock of the game: never."""
    for line in lines:
        match = LATE_RE.match(line)
        if match:
            return int(match.group(1))
    return 0


def main():
    if not os.path.exists(PORT):
        print("the port is not there: %s" % PORT)
        return 1

    work = tempfile.mkdtemp(prefix="mixer-determinism-")
    try:
        code1, log1 = run(work, "one")
        code2, log2 = run(work, "two")

        failures = []
        if code1 != 0 or code2 != 0:
            failures.append("the port exits with %d and %d" % (code1, code2))

        lines1 = log1.splitlines()
        lines2 = log2.splitlines()

        # D2: the mixer is on the clock of the game, and it is not late.
        late = late_steps(lines1) + late_steps(lines2)
        if late:
            failures.append("the mixer was late %d times" % late)
        if not any(VIRTUAL_RE.match(line) for line in lines1):
            failures.append("the mixer did not say that it is on the virtual clock")

        channels1, rate1, samples1 = read_wav(os.path.join(work, "one.wav"))
        channels2, rate2, samples2 = read_wav(os.path.join(work, "two.wav"))
        if samples1 is None or samples2 is None:
            failures.append("the run has no dump of the sound")
        elif not samples1:
            failures.append("the dump of the sound is empty")
        else:
            # D3: the control of the instrument.  The comparison must see a
            # difference of one sample, or the zeros below mean nothing.
            changed = bytearray(samples1)
            changed[0] = (changed[0] + 1) % 256
            if bytes(changed) == samples1:
                failures.append("the control of the instrument does not see a difference")
            # D1: the two runs of the same scenario are the same sound.
            if (channels1, rate1) != (channels2, rate2):
                failures.append("the sound of the runs is not the same (%d channels and %d Hz, "
                                "%d channels and %d Hz)"
                                % (channels1, rate1, channels2, rate2))
            elif samples1 != samples2:
                failures.append("the mixed sound of the runs is not the same (%d and %d samples)"
                                % (len(samples1), len(samples2)))
            else:
                print("the mixed sound of the runs is the same: %d samples at %d Hz"
                      % (len(samples1), rate1))

        if failures:
            for line in failures:
                print("FAIL %s" % line)
            return 1

        print("the check of the determinism of the mixer: ok")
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
