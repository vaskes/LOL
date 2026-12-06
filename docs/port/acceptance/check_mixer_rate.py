#!/usr/bin/env python3
"""The rate of the mixer of the host: what frequency came out of it?

The mixer of the host writes the samples that went to the device into the
dump of the mixer (the option --dump-audio=PATH).  The defect A4: the mixer
played at 22050 Hz while the music of the pack is at 44100 Hz, so the mixer
read every second sample of the music and the band above 11 kHz was folded
down into it.

This script reads the dump and finds the peak of its spectrum.  The frequency
of the peak is the frequency that was heard.

The control of the script: a fold that is made on purpose must be seen.  The
runner (check_mixer_rate.sh) plays the same tone twice with the same binary:
once at the rate of the mixer of the game (44100 Hz) and once at 22050 Hz
(LOL_MIXER_RATE).  The second run must show the fold (15000 Hz -> 7050 Hz),
otherwise the detector cannot say anything about the first run.

The usage:
    check_mixer_rate.py <the dump of the mixer> [--expect HZ] [--tol HZ]
                        [--forbid HZ]
"""
import array
import math
import os
import struct
import sys


def read_dump(path):
    if not os.path.exists(path) or os.path.getsize(path) < 44:
        raise SystemExit("no dump: %s" % path)
    raw = open(path, "rb").read()
    rate = struct.unpack("<I", raw[24:28])[0]
    data = raw[44:]
    a = array.array("h")
    a.frombytes(data[:len(data) - (len(data) % 2)])
    return rate, a


def fft(values):
    """The FFT of a power of two: the spectrum of the window."""
    n = len(values)
    if n & (n - 1):
        raise SystemExit("the window must be a power of two: %d" % n)
    data = [complex(v, 0.0) for v in values]
    j = 0
    for i in range(1, n):
        bit = n >> 1
        while j & bit:
            j ^= bit
            bit >>= 1
        j |= bit
        if i < j:
            data[i], data[j] = data[j], data[i]
    length = 2
    while length <= n:
        angle = -2.0 * math.pi / length
        step = complex(math.cos(angle), math.sin(angle))
        for start in range(0, n, length):
            factor = complex(1.0, 0.0)
            half = length // 2
            for k in range(start, start + half):
                even = data[k]
                odd = data[k + half] * factor
                data[k] = even + odd
                data[k + half] = even - odd
                factor *= step
        length *= 2
    return data


def peak_of_spectrum(samples, rate):
    """The peak of the spectrum of the dump: (the frequency, the magnitudes)."""
    n = 16384
    if len(samples) < 2048:
        raise SystemExit("the dump is too short: %d samples" % len(samples))
    if len(samples) < n:
        n = 1 << int(math.floor(math.log(len(samples), 2)))
    start = (len(samples) - n) // 2
    window = samples[start:start + n]
    hann = [0.5 - 0.5 * math.cos(2.0 * math.pi * i / (n - 1)) for i in range(n)]
    values = [float(window[i]) * hann[i] for i in range(n)]
    spec = fft(values)
    magnitude = [abs(spec[k]) for k in range(n // 2)]
    low = int(200.0 * n / rate)
    best = max(range(low, len(magnitude)), key=lambda k: magnitude[k])
    delta = 0.0
    if 0 < best < len(magnitude) - 1:
        y0, y1, y2 = magnitude[best - 1], magnitude[best], magnitude[best + 1]
        denominator = y0 - 2.0 * y1 + y2
        if denominator != 0:
            delta = 0.5 * (y0 - y2) / denominator
    frequency = (best + delta) * rate / float(n)
    return frequency, magnitude, rate, n


def parse_args(args):
    """The paths of the dumps and the options with their values."""
    paths = []
    options = {}
    index = 0
    while index < len(args):
        arg = args[index]
        if arg.startswith('--'):
            if index + 1 < len(args):
                options[arg] = args[index + 1]
                index += 2
                continue
            options[arg] = None
            index += 1
            continue
        paths.append(arg)
        index += 1
    return paths, options


def main():
    paths, options = parse_args(sys.argv[1:])
    expect = float(options['--expect']) if options.get('--expect') else None
    forbid = float(options['--forbid']) if options.get('--forbid') else None
    tol = float(options['--tol']) if options.get('--tol') else 60.0
    if not paths:
        raise SystemExit(__doc__)

    rc = 0
    for path in paths:
        rate, samples = read_dump(path)
        print("=== %s ===" % path)
        if not samples:
            print("  the dump is empty")
            rc = 1
            continue
        frequency, magnitude, rate, n = peak_of_spectrum(samples, rate)
        print("  the rate of the mixer : %d Hz" % rate)
        print("  the samples           : %d (%.2f s)" % (len(samples), len(samples) / float(rate)))
        print("  the peak of the spectrum : %.1f Hz" % frequency)
        if expect is not None:
            if abs(frequency - expect) <= tol:
                print("  the tone of %.0f Hz is here (the tolerance is %.0f Hz): the band is kept"
                      % (expect, tol))
            else:
                print("  THE TONE OF %.0f Hz IS NOT HERE: the band was folded" % expect)
                rc = 1
        if forbid is not None:
            if abs(frequency - forbid) <= tol:
                print("  THE FOLDED TONE OF %.0f Hz IS HERE: the band was folded down" % forbid)
                rc = 1
            else:
                print("  the folded tone of %.0f Hz is not here" % forbid)
    if rc:
        print("\nFAIL: the rate of the mixer does not keep the band of the sound")
        return 1
    print("\nOK: the mixer keeps the band of the sound")
    return 0


if __name__ == "__main__":
    sys.exit(main())
