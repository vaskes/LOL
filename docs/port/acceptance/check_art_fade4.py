"""The acceptance of the art of the factor of 4 under the fade and of the path
of the geometry of the figures of the pack (the wave W42.43).

The run writes two lines for every step of every fade:

  ARTFADE: seq=N step=K of=M mix=A/B cells=C pix=P sum=S max=X

  C  the number of the cells of the art of the factor of 4 on the screen
  P  the number of the pixels of the art of the factor of 4 on the screen
  S  the sum of the brightness of the pixels of the art
  X  the biggest brightness of the pixels of the art

and one line for every figure that the path of the geometry of the figures
of the pack has drawn:

  GEOM: member NAME frame F plot P src WxH dest WxH img S

The criteria:

  C1  the fade to the black takes the art of the factor of 4 to the black:
      the last step of such a fade holds the sum 0 and the max 0;
  C2  the fade from the black brings the art back from the black: the last
      step of such a fade is brighter than its first step;
  C3  the art of the factor of 4 follows the share of the fade: the sum of
      the art of every step is the sum of the frame before the fade scaled
      by the share of the fade, within the bound of the rounding of the mix
      (one unit for every pixel of the art);
  C4  the path of the geometry of the figures of the pack has drawn the
      figures of the level (the count is not zero), and the picture of the
      factor of 4 is the one of the figure (the img is 4).

The check: check_art_fade4.py <the log of the run>
"""

import re
import sys
import collections

BLACK_NUMBERS = (16, 32, 64, 128, 256, 512)


def black_hash(number):
    """The hash of the black palette: the palette holds zeroes, and the hash
    of it depends on the number of the colours only."""
    h = 0x811c9dc5
    for _ in range(number * 3):
        h = ((h ^ 0) * 0x01000193) & 0xffffffff
    return h


BLACK = set('%08x' % black_hash(n) for n in BLACK_NUMBERS)


def main(path):
    lines = open(path, errors='replace').read().splitlines()
    fades = {}
    geom = collections.Counter()

    for line in lines:
        m = re.match(r"FADEIN: seq (\d+) screen ([0-9a-f]+) target ([0-9a-f]+)", line)
        if m:
            seq = int(m.group(1))
            fades.setdefault(seq, {'screen': m.group(2), 'target': m.group(3), 'steps': []})
            continue
        m = re.match(r"ARTFADE: seq=(\d+) step=(\d+) of (\d+) mix=(\d+)/(\d+) "
                     r"cells=(\d+) pix=(\d+) sum=(-?\d+) max=(\d+)", line)
        if m:
            g = [int(v) for v in m.groups()]
            seq = g[0]
            fades.setdefault(seq, {'screen': '', 'target': '', 'steps': []})['steps'].append(tuple(g[1:]))
            continue
        m = re.match(r"GEOM: member (\S+) frame (\d+) plot (\d+) src (\d+)x(\d+) "
                     r"dest (\d+)x(\d+) img (\d+)", line)
        if m:
            g = m.groups()
            geom[(g[0], int(g[2]), int(g[7]))] += 1

    problems = 0

    print("=== the path of the geometry of the figures of the pack")
    if not geom:
        print("FAIL: the path of the geometry has drawn nothing")
        problems += 1
    for (member, plot, img), n in geom.most_common():
        print("   %-16s plot %2d  the picture of the factor %d : %d times" % (member, plot, img, n))
        if img != 4:
            print("FAIL: the figure %s has not the picture of the factor of 4" % member)
            problems += 1
    print("   the total: %d figures" % sum(geom.values()))

    print("=== the art of the factor of 4 under the fades")
    for seq in sorted(fades):
        f = fades[seq]
        steps = f['steps']
        if not steps:
            continue
        to_black = f['target'] in BLACK
        from_black = f['screen'] in BLACK
        kind = 'to the black' if to_black else ('from the black' if from_black else 'between the palettes')
        cells = steps[0][4]
        pix = steps[0][5]
        first = steps[0]
        last = steps[-1]
        print("seq %d: %-20s the steps %d, the art: %d cells, %d pixels" % (
            seq, kind, last[1], cells, pix))
        if not cells:
            print("    the art of the factor of 4 is not on the screen: the fade does not touch it")
            continue

        # C1: the fade to the black takes the art to the black.
        if to_black:
            ok = (last[6] == 0 and last[7] == 0)
            print("    C1 the art is black at the end: %s (the sum %d, the max %d)" % (
                'YES' if ok else 'NO', last[6], last[7]))
            if not ok:
                problems += 1

        # C2: the fade from the black brings the art back.
        if from_black:
            first_step = steps[1] if len(steps) > 1 else first
            ok = last[6] > first_step[6] and last[7] >= first_step[7]
            print("    C2 the art comes back from the black: %s (the sum %d -> %d, the max %d -> %d)" % (
                'YES' if ok else 'NO', first_step[6], last[6], first_step[7], last[7]))
            if not ok:
                problems += 1

        # C3: the art follows the share of the fade.
        if to_black or from_black:
            if to_black:
                base = first[6]
                expect = lambda num, den: base * (den - num) // den
            else:
                base = last[6]
                expect = lambda num, den: base * num // den
            worst = 0
            worst_step = 0
            for (step, of, mn, md, c, p, s, mx) in steps:
                if step == 0:
                    # The step 0 is the frame before the fade: it is the
                    # reference, not a step of the fade.
                    continue
                if c != cells or p != pix:
                    continue
                diff = abs(s - expect(mn, md))
                if diff > worst:
                    worst = diff
                    worst_step = step
            ok = worst <= pix
            print("    C3 the art follows the share of the fade: %s (the worst deviation %d at the step %d, the bound of the rounding %d)" % (
                'YES' if ok else 'NO', worst, worst_step, pix))
            if not ok:
                problems += 1

    if problems:
        print("FAIL: %d problems" % problems)
        return 1
    print("PASS: the art of the factor of 4 follows the fade, and the path of the geometry has drawn the figures")
    return 0


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("the log of the run is needed")
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
