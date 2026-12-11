#!/usr/bin/env python3
"""The default game palette for the members the census has never seen drawn.

A member that the census of the draws has never seen drawn has no palette of
the game captured for it: the census files an arbitrary fallback key for it,
and a picture baked under that fallback comes out broken -- the colours of a
moment of the game that have nothing to do with the member.  The pack gives
such a member the default game palette instead (see --default-palette of
tools/graphics/palette_keys.py).

This tool picks that default out of the palettes the census has captured (the
dumps of the host, pal.NNN): a palette of a normal scene, and not a moment of
a fade or of a flash.  It reads every dump, measures its brightness and its
number of distinct colours, leaves out the dark and the bright outliers, and
takes the palette in the middle of the band of the normal palettes -- the most
representative one.  The key it prints (pubNNN) is the value to give to
--default-palette of tools/graphics/palette_keys.py.

This is a proxy.  The honest palette of an animation is the palette of the
game at the moment it appears; the way to that is to capture the palettes from
the game state (a run over the scenes, or the savegames taken before the
animations).  Until then, the most representative captured palette is the
best static stand-in.

The usage:
    python3 tools/graphics/pick_default_palette.py \
        --palette-dir docs/port/census/palettes
"""

import argparse
import glob
import os


def read_palette(path):
    """The bytes of a dump of the host: 768 bytes, 256 colours of 3 bytes."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) != 768:
        return None
    return data


def measure(data):
    """The brightness (the mean of all the bytes) and the count of distinct colours."""
    bright = sum(data) / float(len(data))
    distinct = len(set((data[i * 3], data[i * 3 + 1], data[i * 3 + 2])
                       for i in range(256)))
    return bright, distinct


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--palette-dir", required=True,
                        help="the directory of the dumps of the host (pal.NNN)")
    parser.add_argument("--dark", type=float, default=48.0,
                        help="the brightness under which a palette is a moment of a fade")
    parser.add_argument("--bright", type=float, default=208.0,
                        help="the brightness over which a palette is a moment of a flash")
    args = parser.parse_args(argv)

    pal = {}
    for path in sorted(glob.glob(os.path.join(args.palette_dir, "pal.[0-9][0-9][0-9]"))):
        data = read_palette(path)
        if data is None:
            continue
        pal[int(os.path.basename(path)[4:7])] = measure(data)

    if not pal:
        raise SystemExit("no palette dumps in %s" % args.palette_dir)

    normal = {n: v for n, v in pal.items() if args.dark <= v[0] <= args.bright}
    if not normal:
        raise SystemExit("no palette in the normal band [%g..%g]" % (args.dark, args.bright))

    ordered = sorted(normal.items(), key=lambda kv: kv[1][0])
    pick = ordered[len(ordered) // 2]

    print("the palettes of the census: %d, in the normal band [%g..%g]: %d"
          % (len(pal), args.dark, args.bright, len(normal)))
    print("the default game palette: pub%03d  brightness=%.1f  distinct colours=%d"
          % (pick[0], pick[1][0], pick[1][1]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())