#!/usr/bin/env python3
"""Build the data of the port for the list of the files of the game: the
file FILEDATA.FDT as a JSON document.

A file of the CD (FILEDATA.FDT) holds the list of the files of the game: the
name of every file of the disc, in the order of the disc.  The runtime of the
game reads the file (Resource::loadFileList) and loads the archives of the
game (the files .PAK) out of it.

The data of the port holds the same list, and the runtime loads the archives
out of it: the file of the original game is not read any more (the wave W22).

The usage:
    python3 tools/build_port_filedata.py --iso-dir game/_iso/DATA \\
        --out port/data/filedata.json
"""

import argparse
import json
import os
import struct
import sys

# The name of the file of the list of the files of the game.
FDT = "FILEDATA.FDT"

# The size of the record of the list: the offset of the name (a word) and the
# room of the name in the record (the name itself lies at the offset, at the
# end of the file).
RECORD_SIZE = 20


def parse(raw):
    """The names of the files of the game, in the order of the disc.

    The file is a list of records: every record holds the offset of the name
    of the file and the room for the name; the names themselves lie at the
    end of the file, one after another.  The list ends with a word of zero.
    """
    names = []
    offset = 0
    while offset + 4 <= len(raw):
        name_offset = struct.unpack_from("<I", raw, offset)[0]
        if name_offset == 0:
            break
        if name_offset >= len(raw):
            raise ValueError("the offset of the name is out of the file: %d" % name_offset)

        end = raw.find(b"\x00", name_offset)
        if end < 0:
            raise ValueError("the name is not closed: the offset %d" % name_offset)

        name = raw[name_offset:end].decode("latin-1")
        if not name:
            raise ValueError("the name is empty: the offset %d" % name_offset)

        names.append(name)
        offset += RECORD_SIZE

    return names


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--iso-dir", required=True,
                        help="the directory of the files of the CD")
    parser.add_argument("--out", required=True,
                        help="the file of the data of the port")
    args = parser.parse_args(argv)

    path = os.path.join(args.iso_dir, FDT)
    if not os.path.exists(path):
        print("the file of the list of the files of the game is not there: %s" % path)
        return 1

    with open(path, "rb") as handle:
        raw = handle.read()

    try:
        names = parse(raw)
    except ValueError as error:
        print("the file of the list of the files of the game is not read: %s" % error)
        return 1

    if not names:
        print("the file of the list of the files of the game holds no name")
        return 1

    archives = [name for name in names if name.upper().endswith(".PAK")]
    print("the files of the game: %d, the archives of the game: %d" % (len(names), len(archives)))

    document = {"version": 1, "filedata": {"files": names}}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True,
                  ensure_ascii=True)

    print("the file of the port data: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
