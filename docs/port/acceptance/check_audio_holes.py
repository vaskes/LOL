#!/usr/bin/env python3
"""The holes of the sound: the silences inside the sound.

The player heard the speech break in the middle of a phrase and continue.  The
cause was the backend of the host: when the buffer of the device was full, it
closed the device and lost the frame, and the device was opened again only
after 64 steps of the mixer (three seconds) - the sound was gone in between.

This script is the arbiter's own.  It reads the dump of the mixer (the samples
that went to the device) and it finds the silences that stand INSIDE the
sound: a silence that has sound before it and sound after it is a hole, not a
pause of the game.

The silence is measured in windows of 0.1 s: a window is silent when its peak
is under 64 (of 32767).

The usage:
    check_audio_holes.py <the dump of the mixer> [<the dump> ...]
"""
import array
import os
import struct
import sys

WINDOW = 0.1          # the length of a window, in seconds
SILENT = 64           # the peak under which a window is silent


def read_dump(path):
    raw = open(path, "rb").read()
    rate = struct.unpack("<I", raw[24:28])[0]
    data = raw[44:]
    a = array.array("h")
    a.frombytes(data[:len(data) - (len(data) % 2)])
    return rate, a


def windows(samples, rate):
    step = max(1, int(rate * WINDOW))
    peaks = []
    for i in range(0, len(samples) - step + 1, step):
        chunk = samples[i:i + step]
        peak = max(abs(x) for x in chunk)
        peaks.append(peak)
    return peaks, step


def holes(peaks):
    """The silent windows that have sound before them and after them."""
    found = []
    run = 0
    for i, peak in enumerate(peaks):
        if peak < SILENT:
            run += 1
        else:
            if run > 0 and i - run > 0 and i < len(peaks):
                found.append((i - run, run))
            run = 0
    return found


def main():
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    rc = 0
    for path in sys.argv[1:]:
        rate, samples = read_dump(path)
        peaks, step = windows(samples, rate)
        loud = sum(1 for p in peaks if p >= SILENT)
        found = holes(peaks)
        total = sum(run for _, run in found)
        longest = max((run for _, run in found), default=0)
        print("=== %s ===" % path)
        print("  the samples       : %d (%.1f s at %d Hz)" % (len(samples), len(samples) / float(rate), rate))
        print("  the windows       : %d of %.1f s" % (len(peaks), WINDOW))
        print("  the sound windows : %d (%.1f s)" % (loud, loud * WINDOW))
        print("  the holes         : %d" % len(found))
        print("  the silence in them: %.1f s" % (total * WINDOW))
        print("  the longest hole  : %.1f s" % (longest * WINDOW))
        if found:
            print("  the first holes   : %s" % ", ".join(
                "%.1f s at %.1f s" % (run * WINDOW, start * WINDOW)
                for start, run in found[:10]))
        if total * WINDOW > 1.0:
            print("  VERDICT: the sound has holes")
            rc = 1
        else:
            print("  VERDICT: the sound has no hole")
    return rc


if __name__ == "__main__":
    sys.exit(main())
