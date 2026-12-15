#!/usr/bin/env python3
"""The small marks of the pack of the factor of 4 (wave W42.58).

The model of the upscale makes the pictures of the factor of 4 out of the
pictures of the factor of 1 by the tiles of the network, and a mark of the
factor of 1 of one or three pixels has no body for it: the model smears the
mark into a faint spot, its alpha falls under the threshold of the port
(128 of 255), and the mark is gone from the picture.  The report of the
operator of the 16th of December: the map of the level of the port lost the
mark of the button/lever (AUTOBUT.SHP frame 73: three pixels of the factor
of 1, and not one pixel of the factor of 4 with the alpha of the mark).

The tool reads the pack of the factor of 1 and the pack of the factor of 4,
finds the pictures with a small body of the factor of 1 (up to --max-body
pixels with the alpha of the mark) where the picture of the factor of 4
does not hold the mark (the tile of 4x4 pixels of a pixel of the mark has
less than --min-solid pixels with the alpha 200), and writes the picture
of the factor of 4 as the nearest replication of the picture of the factor
of 1: the mark of 1994 at the scale of 4 keeps its own pixels.

    python3 tools/graphics/repair_x4_small.py --report=/tmp/repair.tsv    # dry run
    python3 tools/graphics/repair_x4_small.py --apply
"""
import argparse
import os
import sys

from PIL import Image
import numpy as np


def opaque_pixels(a1):
    """The (y, x) of the pixels of the mark of the factor of 1."""
    return np.argwhere(a1[:, :, 3] >= 128)


def lost(a1, a4, min_solid):
    """How many pixels of the mark of the factor of 1 have no solid tile of
    the factor of 4 under them."""
    bad = 0
    for y, x in opaque_pixels(a1):
        tile = a4[y * 4:(y + 1) * 4, x * 4:(x + 1) * 4]
        if int((tile[:, :, 3] >= 200).sum()) < min_solid:
            bad += 1
    return bad


def nearest4(image):
    """The nearest replication of the picture to the factor of 4."""
    w, h = image.size
    return image.resize((w * 4, h * 4), Image.NEAREST)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--pack-root', default='game/graphics/png')
    parser.add_argument('--x4-root', default='game/graphics/png_x4')
    parser.add_argument('--max-body', type=int, default=32,
                        help='the most pixels of the mark of the factor of 1')
    parser.add_argument('--min-solid', type=int, default=4,
                        help='the fewest pixels with the alpha 200 in a tile')
    parser.add_argument('--report', default='', help='the list of the pictures')
    parser.add_argument('--apply', action='store_true',
                        help='write the pictures of the factor of 4')
    args = parser.parse_args()

    found = []
    seen = 0
    for base, dirs, names in os.walk(args.x4_root):
        dirs.sort()
        for name in sorted(names):
            if not name.lower().endswith('.png'):
                continue
            x4_path = os.path.join(base, name)
            rel = os.path.relpath(x4_path, args.x4_root)
            x1_path = os.path.join(args.pack_root, rel)
            if not os.path.exists(x1_path):
                continue
            seen += 1
            with Image.open(x1_path) as i1:
                one = i1.convert('RGBA')
            m1 = np.asarray(one, dtype=np.int16)
            body = len(opaque_pixels(m1))
            if body == 0 or body > args.max_body:
                continue
            with Image.open(x4_path) as i4:
                four = i4.convert('RGBA')
            m4 = np.asarray(four, dtype=np.int16)
            bad = lost(m1, m4, args.min_solid)
            if bad == 0:
                continue
            found.append((rel, body, bad, one.size))
            if args.apply:
                nearest4(one).save(x4_path)
                print('the picture of the factor of 4 is made by the nearest replication: %s'
                      % rel)
    for rel, body, bad, size in found:
        print('%s  the mark %dx%d of %d pixels, lost %d' % (rel, size[0], size[1], body, bad))
    if args.report:
        with open(args.report, 'w', encoding='utf-8') as handle:
            for rel, body, bad, size in found:
                handle.write('%s\t%d\t%d\t%d\t%d\n' % (rel, size[0], size[1], body, bad))
    print('the pictures of the pack of the factor of 4: %d, the marks lost by the upscale: %d'
          % (seen, len(found)))
    if found and not args.apply:
        print('the dry run: --apply writes the pictures')
    return 0


if __name__ == '__main__':
    sys.exit(main())
