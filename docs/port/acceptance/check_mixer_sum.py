#!/usr/bin/env python3
"""The sum of the channels of the mixer: does it wrap around?

The port writes the samples that went to the device into the dump of the mixer
(`--dump-audio=PATH`).  The sum of the channels of the mixer is put into an
`int16_t`.  Before the fix of 21.11.2026 the sum was put in as it was: the
value wrapped around instead of being clamped, and the wrap was heard as a
click.

This script is the arbiter's own.  It reads the dump and it counts:

  * the samples at the limit: the samples whose value is at the limit of the
    `int16_t` (32767 or -32768).  A sample at the limit means the sum of the
    channels did not fit into the sample and was clamped: the sound was cut.
  * the jumps over zero: the changes of the sign between two neighbouring
    samples where BOTH samples are at least half of the scale.  A wrap in the
    `int16_t` always produces such a pair (+32767 becomes -32768 and the
    neighbour is just as loud), and a smooth signal never does: at 44.1 kHz it
    would need a slew of 1.4e9 per second.  The plain changes of the sign (the
    zero crossings of any sound) are counted separately, they are not the
    defect.

The control of the script: a wrap that is made on purpose must be found.  A
detector that cannot find a wrap it was given cannot say anything about the
wrap it did not find.

The usage:
    check_mixer_sum.py <the dump of the mixer> [--frames N]
"""
import array
import os
import struct
import sys

LIMIT = 32767
HALF = 16384


def read_dump(path):
    if not os.path.exists(path) or os.path.getsize(path) < 44:
        raise SystemExit("no dump: %s" % path)
    raw = open(path, "rb").read()
    rate = struct.unpack("<I", raw[24:28])[0]
    data = raw[44:]
    a = array.array("h")
    a.frombytes(data[:len(data) - (len(data) % 2)])
    return rate, a


def count_jumps(samples, half=HALF):
    """The changes of the sign between two loud neighbouring samples."""
    jumps = 0
    crossings = 0
    prev = samples[0]
    for x in samples[1:]:
        if (prev < 0 < x) or (x < 0 < prev):
            crossings += 1
            if abs(prev) >= half and abs(x) >= half:
                jumps += 1
        prev = x
    return jumps, crossings


def count_limit(samples):
    return sum(1 for x in samples if abs(x) >= LIMIT)


def report(name, rate, samples):
    at_limit = count_limit(samples)
    jumps, crossings = count_jumps(samples)
    peak = max(abs(x) for x in samples) if samples else 0
    rms = (sum(x * x for x in samples) / len(samples)) ** 0.5 if samples else 0.0
    loud = sum(1 for x in samples if abs(x) > 3000) / len(samples) * 100 if samples else 0.0
    print("=== %s ===" % name)
    print("  the samples      : %d (%.1f s at %d Hz)" % (len(samples), len(samples) / float(rate), rate))
    print("  the peak         : %d" % peak)
    print("  the rms          : %.1f" % rms)
    print("  the loud         : %.1f%% of the samples" % loud)
    print("  the samples at the limit   : %d" % at_limit)
    print("  the jumps over zero         : %d" % jumps)
    print("  the plain zero crossings    : %d (they are not a defect)" % crossings)
    return at_limit, jumps


def control(samples):
    """A wrap made on purpose must be found by the detector."""
    if len(samples) < 100:
        print("=== the control ===")
        print("  the dump is too short for the control")
        return None
    probe = array.array("h", samples)
    # a wrap: a loud sample becomes the loud sample of the opposite sign
    index = len(probe) // 2
    probe[index] = -32768
    probe[index - 1] = 32767
    jumps, _ = count_jumps(probe)
    print("=== the control ===")
    print("  a wrap made on purpose : the detector finds %d jumps" % jumps)
    if jumps < 1:
        print("  THE CONTROL IS RED: the detector cannot find a wrap it was given")
        return False
    print("  the control is green")
    return True


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args:
        raise SystemExit(__doc__)
    rate, samples = read_dump(args[0])
    at_limit, jumps = report(args[0], rate, samples)
    ok = control(samples)
    if ok is False:
        return 1
    if at_limit or jumps:
        print("\nFAIL: %d samples at the limit, %d jumps over zero" % (at_limit, jumps))
        return 1
    print("\nOK: the sum of the channels never reached the limit and never wrapped around")
    return 0


if __name__ == "__main__":
    sys.exit(main())
