#!/usr/bin/env python3
"""The key of the palette of every member of the pack.

The key is the number of the publication of the palette of the host that
the member was drawn under (the census of the draws, the dumps of the
palettes of the host), or "own" for a member that carries a palette of its
own.

The census of the draws names the members it has seen; a pack that holds
more members than the census (the members of the intro, that the census of
the level 1 has not seen) is read from the manifest of the pack: the
manifest of the pack of the true colour names the key of the palette of
every picture of it.

Usage:
    python3 tools/graphics/palette_keys.py --census docs/port/census \\
        --manifest game/graphics/png_colours/manifest.tsv \\
        --out docs/port/census/palette-keys.tsv
"""

import argparse
import os
import sys


def read_table(path):
    """Read a table with a header: the list of the rows as the lists of the
    columns and the names of the columns."""
    rows = []
    header = []
    with open(path) as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line:
                continue
            row = line.split("\t")
            if not header:
                header = row
                continue
            rows.append(row)
    return header, rows


def column(header, name):
    try:
        return header.index(name)
    except ValueError:
        raise SystemExit("the table has no column %s" % name)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--census", required=True,
                        help="the directory of the census of the draws")
    parser.add_argument("--manifest", default=None,
                        help="the manifest of a pack of the true colour")
    parser.add_argument("--out", required=True)
    parser.add_argument("--default-palette", default="pub454",
                        help="the key of the default game palette, given to the "
                             "members that the census has never seen drawn and that "
                             "carry no palette of their own.  pub454 is a "
                             "representative normal palette of the captured set "
                             "(brightness 82.6, 225 distinct colors) -- a proxy "
                             "until the palettes of the individual animations are "
                             "captured from the game state")
    args = parser.parse_args(argv)

    keys = {}

    path = os.path.join(args.census, "members.tsv")
    header, rows = read_table(path)
    member_col = column(header, "member")
    keys_col = column(header, "keys")
    # The state and the draws columns tell whether the census has ever seen
    # the member drawn.  A member that was never drawn has no palette of the
    # game captured for it, and the census files an arbitrary fallback key for
    # it -- a captured moment that has nothing to do with the member, which is
    # why such a member comes out broken.  Such a member, when it carries no
    # palette of its own, is given the default game palette instead, so that
    # its pictures are baked under a representative palette of the game.
    state_col = header.index("state") if "state" in header else None
    draws_col = header.index("draws") if "draws" in header else None
    for row in rows:
        member = row[member_col].upper()
        if not member:
            continue
        keys_of = [k for k in row[keys_col].split(",") if k]
        if not keys_of:
            continue
        # The first key of the member: the pack of the true colour holds
        # one picture per frame, and the colour of the picture is the
        # colour of the palette of the first key.
        key = keys_of[0]
        state = row[state_col].strip().lower() if state_col is not None and len(row) > state_col else ""
        draws = row[draws_col].strip() if draws_col is not None and len(row) > draws_col else ""
        if (state == "never" or draws == "0") and key != "own" and args.default_palette:
            key = args.default_palette
        keys[member] = key

    if args.manifest and os.path.exists(args.manifest):
        header, rows = read_table(args.manifest)
        member_col = column(header, "member")
        key_col = column(header, "palette_key")
        for row in rows:
            member = row[member_col].upper()
            if not member or member in keys:
                continue
            if len(row) <= key_col or not row[key_col]:
                continue
            keys[member] = row[key_col]

    with open(args.out, "w") as handle:
        handle.write("member\tkey\n")
        for member in sorted(keys.keys()):
            handle.write("%s\t%s\n" % (member, keys[member]))

    print("the keys of the palettes: %d members -> %s" % (len(keys), args.out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
