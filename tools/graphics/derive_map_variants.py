#!/usr/bin/env python3
"""The small variant of a motif of the art of the maps is cut out of the best one.

The pack of the maps (game/graphics/maps_x4) holds the picture of the factor
of 4 of the primitives of the map of the locations: the ground of the
location and the panels of the walls.  Every primitive was made by the model
of the upscale out of its own source, and the emblem of a location is drawn
on the wall at more than one distance: the emblem of the keep is a bird, and
it is a bird on the panel of 80x64 and it is a bird on the panel of 128x96.
The bird of the small panel was made by the model out of the small source
and the bird of the big panel out of the big source, so the quality of the
bird falls when the camera steps back from it (the report of the operator of
the 15th of December: the scaling of the objects that are far from the
camera).

The reverse way: the bird of the small panel is cut out of the bird of the
big panel.  The picture of the factor 4 of the small panel is not made by
the model of the upscale: it is the picture of the factor 4 of the big
panel, cut and made smaller (the third bird is downscaled and cut into
pieces).

The table of the motifs is tools/graphics/map_motifs.tsv.  Every row holds
the picture of the factor 4 of the best variant of the motif, the rectangle
of the motif in it, the picture of the factor 4 of the small variant and the
rectangle of the motif in it.  The rectangles are in the cells of the game.

The gate of the tool: the cut is only made when the motif of the small
variant is the motif of the big variant made smaller.  The two panels of
the wall of the keep are not scaled copies of one another (the carving of
the far panel is not the carving of the near panel scaled: the tiles of the
wall are the tiles of 8x8 of 1994, and the emblem of the far panel is drawn
at another size in the art of 1994), so the correlation of the two motifs
is 0.47 and the tool refuses the cut.  The tool reports the correlation of
every motif of the table.

    python3 tools/graphics/derive_map_variants.py \
        --pack=game/graphics/maps_x4 \
        --motifs=tools/graphics/map_motifs.tsv [--dry-run]

The picture of the factor 1 is not touched: the art of the game of 1994 is
the art of 1994.
"""
import argparse
import csv
import os
import sys

from PIL import Image

try:
    import numpy as np
except ImportError:
    np = None


def read_motifs(path):
    rows = []
    with open(path) as handle:
        for row in csv.DictReader(handle, delimiter='\t'):
            if not row.get('big_png'):
                continue
            rows.append(row)
    return rows


def sharpness(image):
    """The energy of the high frequencies of a picture: the more of it, the
    sharper the picture is."""
    if np is None:
        return 0.0
    grey = np.asarray(image.convert('L')).astype(np.float32)
    if grey.size < 9:
        return 0.0
    dx = grey[:, 1:] - grey[:, :-1]
    dy = grey[1:, :] - grey[:-1, :]
    return float((np.abs(dx).mean() + np.abs(dy).mean()) / 2.0)


def correlation(imageA, imageB):
    """The normalised correlation of two pictures of the same size: the one
    of a picture with itself is 1, and the one of two pictures that have
    nothing in common is near 0."""
    if np is None:
        return 0.0
    a = np.asarray(imageA.convert('L')).astype(np.float32)
    b = np.asarray(imageB.convert('L')).astype(np.float32)
    if a.shape != b.shape or a.size < 9:
        return 0.0
    a = a - a.mean()
    b = b - b.mean()
    norm = float(np.sqrt((a * a).sum()) * np.sqrt((b * b).sum()))
    if norm <= 0.0:
        return 0.0
    return float((a * b).sum() / norm)


def motif_picture(pack, name, row, prefix):
    """The motif of the picture of the factor of 1: the rectangle of the
    table is in the cells of the game, and the picture of the factor of 1
    has one pixel for the cell."""
    path = os.path.join(pack, name)
    if not os.path.exists(path):
        return None
    image = Image.open(path).convert('RGBA')
    x = int(row[prefix + '_x'])
    y = int(row[prefix + '_y'])
    w = int(row[prefix + '_w'])
    h = int(row[prefix + '_h'])
    return image.crop((x, y, x + w, y + h))


def derive(pack, x4, row, scale, threshold, dry_run):
    big_path = os.path.join(x4, row['big_png'])
    small_path = os.path.join(x4, row['small_png'])
    for path in (big_path, small_path):
        if not os.path.exists(path):
            print('MISSING %s' % path)
            return None

    big = Image.open(big_path).convert('RGBA')
    small = Image.open(small_path).convert('RGBA')

    bx = int(row['big_x']) * scale
    by = int(row['big_y']) * scale
    bw = int(row['big_w']) * scale
    bh = int(row['big_h']) * scale
    sx = int(row['small_x']) * scale
    sy = int(row['small_y']) * scale
    sw = int(row['small_w']) * scale
    sh = int(row['small_h']) * scale

    # The gate of the tool: the motif of the small variant must be the
    # motif of the big variant made smaller, else the cut is a picture of
    # another drawing laid over the picture of 1994.
    corr = -1.0
    big_motif = motif_picture(pack, row['big_png'], row, 'big')
    small_motif = motif_picture(pack, row['small_png'], row, 'small')
    if big_motif is not None and small_motif is not None:
        corr = correlation(small_motif.convert('L'),
                           big_motif.resize(small_motif.size, Image.LANCZOS).convert('L'))
    if corr < threshold:
        print('%s -> %s: the correlation of the motifs is %.2f (the threshold '
              'is %.2f): the motif of the small panel is not the motif of the '
              'big panel made smaller, and the cut is refused' %
              (row['big_png'], row['small_png'], corr, threshold))
        return {
            'big': row['big_png'],
            'small': row['small_png'],
            'before': 0.0,
            'after': 0.0,
            'correlation': corr,
            'refused': True,
        }

    source = big.crop((bx, by, bx + bw, by + bh))
    piece = source.resize((sw, sh), Image.LANCZOS)

    before = sharpness(small.crop((sx, sy, sx + sw, sy + sh)))
    after = sharpness(piece)

    if not dry_run:
        small.paste(piece, (sx, sy), piece)
        small.save(small_path)

    print('%s -> %s: the piece %dx%d of the picture %dx%d at (%d,%d) is put at '
          '(%d,%d) of the size %dx%d; the correlation of the motifs %.2f; the '
          'sharpness of the motif %.2f -> %.2f' %
          (row['big_png'], row['small_png'], sw, sh, bw, bh, bx, by, sx, sy,
           small.width, small.height, corr, before, after))
    return {
        'big': row['big_png'],
        'small': row['small_png'],
        'before': before,
        'after': after,
        'correlation': corr,
        'refused': False,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--pack', default='game/graphics/maps_x4',
                        help='the pack of the art of the maps (the pictures of '
                             'the factor of 1)')
    parser.add_argument('--x4', default='',
                        help='the folder of the pictures of the factor of 4 '
                             '(the folder of the upscale is next to the pack)')
    parser.add_argument('--motifs', default='tools/graphics/map_motifs.tsv',
                        help='the table of the motifs')
    parser.add_argument('--scale', type=int, default=4,
                        help='the scale of the pictures of the factor 4')
    parser.add_argument('--threshold', type=float, default=0.70,
                        help='the least correlation of the motifs of a cut')
    parser.add_argument('--dry-run', action='store_true',
                        help='the pictures are not written')
    args = parser.parse_args()

    rows = read_motifs(args.motifs)
    if not rows:
        print('the table of the motifs is empty')
        return 1

    x4 = args.x4 or (args.pack.rstrip('/') + '_x4')
    if not os.path.isdir(x4):
        print('there is no such folder: %s' % x4)
        return 1

    results = []
    for row in rows:
        result = derive(args.pack, x4, row, args.scale, args.threshold, args.dry_run)
        if result is None:
            return 1
        results.append(result)

    gained = sum(r['after'] - r['before'] for r in results)
    refused = len([r for r in results if r['refused']])
    print('%d motifs, %d cuts refused, the sharpness of the motifs grows by '
          '%.2f in total' % (len(results), refused, gained))
    return 0


if __name__ == '__main__':
    sys.exit(main())
