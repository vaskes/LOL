#!/usr/bin/env python3
"""The small variants of a figure are cut out of the best one (the wave W42.47).

The game draws the figures of the level at several distances (the banners
of the keep, the windows of the walls of the locations), and the pack of
the PNGs holds a picture for every one of them.  Every picture was made
by the model of the upscale out of its own source, and the source of the
small one is small: the upscale of a small source invents the detail that
the source does not hold, and the figure that is far from the camera is
the mush of it (the report of the operator of the 15th of December: the
bird on the wall of the keep is three different birds, made out of three
pixel sources).

This tool takes the other way: the best variant of a figure (the biggest
one) is the source of the small variants, and the small variants are cut
out of it (the picture of the big one is scaled down to the size of the
small one).  The figure that is far from the camera is the big figure,
made smaller, and not an invention of the model.

The tool reads the manifest of the factor of 4, finds the families of the
variants (the frames of a member whose sizes are proportional and whose
pictures are the same picture), and writes the picture of the factor of 4
of the small variants.  The picture of the factor of 1 is not touched: it
is the picture of 1994, and the gate of the factor of 1 must not move.
"""

import argparse
import csv
import os
import sys

from PIL import Image
import numpy as np


def load_rgba(path):
    return np.asarray(Image.open(path).convert('RGBA'), dtype=np.int16)


def match_error(big, small, size):
    """The mean error between the big picture scaled down and the small one."""
    bw, bh = big.shape[1], big.shape[0]
    sw, sh = size
    if bw < sw or bh < sh:
        return None
    scaled = np.asarray(Image.fromarray(big.astype(np.uint8)).resize((sw, sh), Image.LANCZOS),
                         dtype=np.int16)
    m = (small[:, :, 3] == 255) & (scaled[:, :, 3] == 255)
    if m.sum() < 4:
        return None
    cov = float(m.sum()) / max(1, int((small[:, :, 3] == 255).sum()))
    err = float(np.abs(scaled[:, :, :3][m] - small[:, :, :3][m]).mean())
    return err, cov


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument('--manifest', default='game/graphics/png/manifest_x4.tsv')
    parser.add_argument('--pack-root', default='game/graphics/png')
    parser.add_argument('--max-error', type=float, default=45.0)
    parser.add_argument('--max-ratio', type=float, default=4.0)
    parser.add_argument('--dry-run', action='store_true')
    args = parser.parse_args(argv)

    rows = []
    with open(args.manifest) as handle:
        reader = csv.reader(handle, delimiter='\t')
        next(reader, None)
        for row in reader:
            if len(row) < 14:
                continue
            rows.append(row)

    members = {}
    for row in rows:
        members.setdefault(row[1], []).append(row)

    changed = []
    for member, group in sorted(members.items()):
        variants = []
        for row in group:
            if not row[11]:
                continue
            variants.append({'frame': row[2], 'w': int(row[4]), 'h': int(row[5]),
                             'png': row[3], 'png_x4': row[11],
                             'w4': int(row[12]), 'h4': int(row[13])})
        if len(variants) < 2:
            continue
        cache = {}
        def picture(v):
            if v['png'] not in cache:
                cache[v['png']] = load_rgba(os.path.join(args.pack_root, v['png']))
            return cache[v['png']]
        pairs = []
        for small in variants:
            best = []
            for big in variants:
                if big is small or big['w'] <= small['w'] or big['h'] <= small['h']:
                    continue
                ratio = big['w'] / float(small['w'])
                if ratio > args.max_ratio:
                    continue
                aspect = (big['w'] / float(big['h'])) / (small['w'] / float(small['h']))
                if aspect < 0.85 or aspect > 1.18:
                    continue
                result = match_error(picture(big), picture(small), (small['w'], small['h']))
                if result is None:
                    continue
                err, cov = result
                best.append((err, cov, big))
            if not best:
                continue
            best.sort(key=lambda item: item[0])
            err, cov, big = best[0]
            if cov < 0.80 or err > args.max_error:
                continue
            if len(best) > 1 and err > best[1][0] * 0.7:
                continue
            pairs.append((small, big, err, cov))
        if not pairs:
            continue
        # the root of a family is the biggest variant of it
        roots = {}
        for small, big, err, cov in pairs:
            root = roots.get(big['frame'], big)
            if (root['w'] * root['h']) < (big['w'] * big['h']):
                root = big
            roots[big['frame']] = root
        for small, big, err, cov in pairs:
            root = roots.get(big['frame'], big)
            changed.append((member, small, root, err, cov))

    print('the families that were found: %d' % len(changed))
    for member, small, root, err, cov in changed:
        print('  %-16s the frame %-4s %3dx%-3d is cut out of the frame %-4s %3dx%-3d (the error %4.1f the cover %4.2f)'
              % (member, small['frame'], small['w'], small['h'], root['frame'], root['w'], root['h'], err, cov))

    if args.dry_run:
        return 0

    for member, small, root, err, cov in changed:
        src = os.path.join(args.pack_root, root['png_x4'])
        dst = os.path.join(args.pack_root, small['png_x4'])
        if not os.path.exists(src):
            print('  SKIP %s frame %s: the picture of the big one is not on the disk' % (member, small['frame']))
            continue
        image = Image.open(src).convert('RGBA')
        if image.size != (root['w4'], root['h4']):
            print('  SKIP %s frame %s: the picture of the big one is %dx%d and the manifest says %dx%d'
                  % (member, small['frame'], image.size[0], image.size[1], root['w4'], root['h4']))
            continue
        out = image.resize((small['w4'], small['h4']), Image.LANCZOS)
        out.save(dst)
        print('  WROTE %s frame %s: %dx%d' % (dst, small['frame'], small['w4'], small['h4']))

    return 0


if __name__ == '__main__':
    sys.exit(main())
