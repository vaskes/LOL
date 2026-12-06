#!/usr/bin/env python3
"""Build the data of the port for the text of the cinematics: the .DIP files
as a JSON document.

A file of the CD (for example LOLINTRO.DIP) holds the text of the strings of
a cinematic: a table of the offsets of the strings and the strings
themselves.  The runtime of the cinematics reads the file
(`TIMInterpreter::setLangData`) and the strings of the file are the text of
the lines of the cinematic.

The name of the file is the same in every language of the game (the layer of
the language holds its own copy of the file), so the data of the port holds
the strings of every language under the name of the file.

The bytes of the strings are the code page of the game: the JSON holds the
characters they stand for (Latin-1, the code page of the Western European
editions), and the runtime turns them back into the bytes of the game, so that
the game writes on the screen the same letters it wrote in 1994.

The usage:
    python3 tools/build_port_dip.py --pak-dir game/_iso/DATA \\
        --out port/data/dip.json
"""

import argparse
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
# the index of the PAK files is the tool of the graphics
sys.path.insert(0, os.path.join(HERE, "graphics"))

from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402

# The extension of the members of the wave.
EXTENSION = ".DIP"

# The layers of the languages of the game and the code of every language.
LANGUAGES = (("en", "ENG"), ("fr", "FRE"), ("de", "GER"))


def parse(raw):
    """The strings of the file of the text of the cinematics."""
    if len(raw) < 4:
        return None

    count_words = len(raw) // 2
    offsets = struct.unpack_from("<%dH" % count_words, raw, 0)
    count = offsets[0] // 2
    if count < 1 or 2 * count > len(offsets):
        return None

    strings = []
    for index in range(count):
        offset = offsets[index]
        # the string lies after the table of the offsets and inside the file
        if offset < 2 * count or offset >= len(raw):
            return None
        end = raw.find(b"\x00", offset)
        if end < 0:
            return None
        strings.append(raw[offset:end])

    return strings


def members(pak_dir, layer_dir, prefix):
    """The members of the layer of the language: the name and the bytes."""
    index = build_index(pak_dir)
    merge_layer(index, layer_dir)

    found = {}
    for pak in ordered_paks(index, (prefix,)):
        if not pak.startswith(prefix):
            continue
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not name.endswith(EXTENSION):
                    continue
                if name in found:
                    continue
                handle.seek(entry["offset"])
                found[name] = (pak, handle.read(entry["size"]))

    return found


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True,
                        help="the directory of the PAK files")
    parser.add_argument("--out", required=True,
                        help="the file of the data of the port")
    args = parser.parse_args(argv)

    dip = {}
    errors = []
    for code, layer in LANGUAGES:
        layer_dir = os.path.join(args.pak_dir, layer)
        if not os.path.isdir(layer_dir):
            continue

        prefix = layer.upper() + "/"
        for name, (source, raw) in sorted(members(args.pak_dir, layer_dir, prefix).items()):
            strings = parse(raw)
            if strings is None:
                errors.append("%s (%s)" % (name, source))
                continue

            # the bytes of the strings are the code page of the game: the
            # JSON holds the characters they stand for
            entry = dip.setdefault(name, {})
            entry[code] = [text.decode("latin-1") for text in strings]
            print("the text %-14s %3d strings, the language %s (%s)" %
                  (name, len(strings), code, source))

    document = {"version": 1, "dip": dip}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True,
                  ensure_ascii=True)

    print("the members of the text: %d" % len(dip))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))


if __name__ == "__main__":
    sys.exit(main())
