#!/usr/bin/env python3
"""The rate of the mixer does not change the time of the sound.

The defect A4: the mixer of the host played at 22050 Hz while the music of
the pack is at 44100 Hz, so the mixer read every second sample of the music.
The duration of the sound was kept, but the band above 11 kHz was folded
down into it.

This script compares two dumps of the mixer of the same scenario (the run of
the game is deterministic, so the sound of the two runs is the same sound):
it builds the envelope of the sound (the loudness in blocks of 20 ms), it
finds the rests of the sound, and it aligns the two envelopes against each
other.  The verdict: the sound of the two dumps must be the same sound in
the same seconds.

The control of the script: an envelope that is stretched twice (the sound
that is twice as slow) must NOT correlate with the envelope of the other
dump.  A detector that cannot see the change of the speed cannot certify
that the speed did not change.

The usage:
    check_mixer_durations.py <the dump A> <the dump B> [--tol-ms N]
                             [--max-lag-ms N] [--min-rest-ms N]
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


def envelope(samples, rate, block_ms=20):
    """The loudness of the sound in blocks of block_ms milliseconds."""
    block = max(1, rate * block_ms // 1000)
    out = []
    for start in range(0, len(samples) - block + 1, block):
        total = 0
        for i in range(start, start + block):
            value = samples[i]
            total += value * value
        out.append(math.sqrt(total / float(block)))
    return out


def rests(env, block_ms, threshold, min_rest_ms):
    """The runs of silence of the envelope: (the start in ms, the length in ms)."""
    out = []
    start = None
    for index, value in enumerate(env):
        if value < threshold and start is None:
            start = index
        elif value >= threshold and start is not None:
            length = (index - start) * block_ms
            if length >= min_rest_ms:
                out.append((start * block_ms, length))
            start = None
    if start is not None:
        length = (len(env) - start) * block_ms
        if length >= min_rest_ms:
            out.append((start * block_ms, length))
    return out


def correlation(a, b):
    """The correlation of two envelopes (they are the same length)."""
    n = min(len(a), len(b))
    if n == 0:
        return 0.0
    mean_a = sum(a[:n]) / float(n)
    mean_b = sum(b[:n]) / float(n)
    num = 0.0
    den_a = 0.0
    den_b = 0.0
    for i in range(n):
        da = a[i] - mean_a
        db = b[i] - mean_b
        num += da * db
        den_a += da * da
        den_b += db * db
    if den_a <= 0.0 or den_b <= 0.0:
        return 0.0
    return num / math.sqrt(den_a * den_b)


def best_lag(a, b, max_lag):
    """The lag (in blocks) at which the two envelopes agree the best."""
    best = (-2.0, 0)
    for lag in range(-max_lag, max_lag + 1):
        if lag < 0:
            x = a[-lag:]
            y = b[:len(b) + lag]
        else:
            x = a[:len(a) - lag] if lag else a
            y = b[lag:]
        n = min(len(x), len(y))
        if n < 10:
            continue
        value = correlation(x[:n], y[:n])
        if value > best[0]:
            best = (value, lag)
    return best


def main():
    args = sys.argv[1:]
    paths = [a for a in args if not a.startswith('--')]
    tol_ms = 80
    max_lag_ms = 500
    min_rest_ms = 300
    i = 0
    while i < len(args):
        if args[i] == '--tol-ms' and i + 1 < len(args):
            tol_ms = float(args[i + 1])
            i += 2
        elif args[i] == '--max-lag-ms' and i + 1 < len(args):
            max_lag_ms = float(args[i + 1])
            i += 2
        elif args[i] == '--min-rest-ms' and i + 1 < len(args):
            min_rest_ms = float(args[i + 1])
            i += 2
        else:
            i += 1
    if len(paths) != 2:
        raise SystemExit(__doc__)

    loaded = []
    for path in paths:
        rate, samples = read_dump(path)
        env = envelope(samples, rate)
        peak = max(env) if env else 0.0
        threshold = max(20.0, peak * 0.005)
        loaded.append((path, rate, samples, env, threshold))

    for path, rate, samples, env, threshold in loaded:
        print('=== %s ===' % path)
        print('  the rate of the mixer : %d Hz' % rate)
        print('  the samples           : %d (%.2f s)' % (len(samples), len(samples) / float(rate)))
        print('  the threshold of the silence : %.1f' % threshold)

    (path_a, rate_a, samples_a, env_a, threshold_a) = loaded[0]
    (path_b, rate_b, samples_b, env_b, threshold_b) = loaded[1]
    max_lag = int(max_lag_ms // 20)

    value, lag = best_lag(env_a, env_b, max_lag)
    print('=== the alignment ===')
    print('  the best correlation : %.4f (the lag %d ms)' % (value, lag * 20))

    rest_a = rests(env_a, 20, threshold_a, min_rest_ms)
    rest_b = rests(env_b, 20, threshold_b, min_rest_ms)
    print('=== the rests of the sound ===')
    print('  %s: %d rests' % (os.path.basename(path_a), len(rest_a)))
    for start, length in rest_a[:12]:
        print('    %8.2f s  %6.2f s' % (start / 1000.0, length / 1000.0))
    print('  %s: %d rests' % (os.path.basename(path_b), len(rest_b)))
    for start, length in rest_b[:12]:
        print('    %8.2f s  %6.2f s' % (start / 1000.0, length / 1000.0))

    rc = 0
    if value < 0.9:
        print('  THE SOUND OF THE TWO DUMPS IS NOT THE SAME SOUND (the correlation %.4f)' % value)
        rc = 1
    else:
        print('  the sound of the two dumps is the same sound (the correlation %.4f)' % value)
    if abs(lag * 20) > tol_ms:
        print('  THE SOUND IS SHIFTED BY %d ms' % (lag * 20))
        rc = 1
    else:
        print('  the shift of the sound is %d ms' % (lag * 20))

    print('=== the control: the sound that is twice as slow ===')
    stretched = []
    for value_item in env_a:
        stretched.append(value_item)
        stretched.append(value_item)
    control_value, control_lag = best_lag(stretched, env_b, max_lag)
    print('  the stretched envelope : the correlation %.4f (the lag %d ms)'
          % (control_value, control_lag * 20))
    if control_value > 0.9:
        print('  THE CONTROL IS RED: the detector cannot see the change of the speed')
        rc = 1
    else:
        print('  the control is green: the detector sees the change of the speed')

    if rc:
        print('\nFAIL: the rate of the mixer changes the time of the sound')
        return 1
    print('\nOK: the rate of the mixer keeps the time of the sound')
    return 0


if __name__ == "__main__":
    sys.exit(main())
