#!/usr/bin/env python3
"""The samples at the limit of the int16_t: a clamp or a break?

The sum of the channels of the mixer does not always fit into a sample, and
it is clamped: a sample at the limit of the int16_t is a cut of the sound,
not a break of it.  A break is a jump over zero (a click), and the detector
of check_mixer_sum.py counts those separately.

This script prints the neighbourhood of every sample at the limit, so that a
clamp (a smooth rise to the limit and a smooth fall from it) can be told
from a break.

The usage:
    check_at_limit.py <the dump of the mixer> [--around N]
"""
import array
import os
import struct
import sys


def main():
    args = sys.argv[1:]
    paths = [a for a in args if not a.startswith('--')]
    around = 4
    if '--around' in args:
        around = int(args[args.index('--around') + 1])
    if not paths:
        raise SystemExit(__doc__)
    path = paths[0]
    raw = open(path, 'rb').read()
    rate = struct.unpack('<I', raw[24:28])[0]
    data = raw[44:]
    a = array.array('h')
    a.frombytes(data[:len(data) - (len(data) % 2)])
    limit = []
    for index, value in enumerate(a):
        if abs(value) >= 32767:
            limit.append(index)
    print('=== %s ===' % path)
    print('  the rate of the mixer : %d Hz' % rate)
    print('  the samples           : %d' % len(a))
    print('  the samples at the limit : %d' % len(limit))
    for index in limit[:40]:
        low = max(0, index - around)
        high = min(len(a), index + around + 1)
        neighbours = ', '.join(str(a[i]) for i in range(low, high))
        print('    at %.3f s: %s' % (index / float(rate), neighbours))
    return 0


if __name__ == '__main__':
    sys.exit(main())
