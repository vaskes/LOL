#!/usr/bin/env python3
"""PAK indexer for the Lands of Lore (DOS) PAK corpus.

The PAK container format is the one the port reads in
``lolcore/game/resource/resource_intern.cpp`` (ResLoaderPak::load):

  uint32 firstFileOffset (little endian)
  repeated:
      char[] name (NUL terminated)
      uint32 endOffset (little endian)
  an empty name terminates the list

The data of member *i* is the byte range [start_i, end_i); ``start_i`` is the
end offset of the previous member (the first member starts at
``firstFileOffset``).

This tool only indexes the containers - it decodes nothing.

Usage:
    python3 tools/graphics/pak_indexer.py <dir-with-PAKs> [-o index.json]

The game is in two layers: the corpus (DATA) and the layer of the language
(DATA/ENG).  ``merge_layer()`` adds the layer to the index of the corpus.
"""

import argparse
import json
import os
import struct
import sys

PAK_SUFFIXES = (".PAK", ".APK")


def read_cstring(data, pos):
    end = data.find(b"\x00", pos)
    if end < 0:
        return None, pos
    return data[pos:end].decode("latin-1"), end + 1


def index_pak(path):
    """Return the list of the members of one PAK file."""
    with open(path, "rb") as f:
        data = f.read()
    file_size = len(data)
    if file_size < 4:
        return []

    start_offset = struct.unpack_from("<I", data, 0)[0]
    pos = 4
    switch_endian = False
    if start_offset > file_size:
        # the port tolerates a big endian container as well
        switch_endian = True
        start_offset = struct.unpack_from(">I", data, 0)[0]

    entries = []
    while pos < file_size:
        name, pos = read_cstring(data, pos)
        if name is None or name == "":
            break
        if pos + 4 > file_size:
            break
        if switch_endian:
            end_offset = struct.unpack_from(">I", data, pos)[0]
        else:
            end_offset = struct.unpack_from("<I", data, pos)[0]
        pos += 4
        if end_offset == 0 or end_offset > file_size:
            end_offset = file_size
        size = end_offset - start_offset
        if size > 0:
            entries.append({
                "name": name,
                "offset": start_offset,
                "size": size,
            })
        start_offset = end_offset
        if start_offset >= file_size:
            break
    return entries


# The containers of the prologue, in the order the engine opens them
# (LoLEngine::setupPrologueData).
PROLOGUE_CONTAINERS = [
    "GENERAL.PAK", "INTROVOC.PAK", "STARTUP.PAK",
    "INTRO1.PAK", "INTRO2.PAK", "INTRO3.PAK", "INTRO4.PAK", "INTRO5.PAK",
    "INTRO6.PAK", "INTRO7.PAK", "INTRO8.PAK", "INTRO9.PAK",
    "HISTORY.PAK",
]


def container_rank(pak, layer_prefixes=()):
    """The rank of a container: the lower the number, the earlier the port
    reads a member that is in two containers.

    The common layer comes before the layer of the language.  The archives
    of the resources of the port are asked with the priority of their
    layer (Resource::loadPakFile), so a member that is in both layers is
    the member of the common layer: the game asks for the icons of the
    items, and the member of the common layer has a hundred and thirty
    eight of them, while the member of the layer of the language is the
    one of the intro (it has two).

    The order of the loading of the containers is the order of the list of
    the files of the game, and it is not the order of the search.
    """
    for prefix in layer_prefixes:
        if pak.startswith(prefix):
            name = pak[len(prefix):]
            if name == "GENERAL.PAK":
                # the general files of the layer come after the ones of
                # the common layer
                return 1000
            if name in PROLOGUE_CONTAINERS:
                return 1001 + PROLOGUE_CONTAINERS.index(name)
            # the containers of the finale are opened at the end of the game
            return 2000
    if pak == "GENERAL.PAK":
        # the protected files of the common layer are asked first
        return 0
    # the containers of the levels and of the common layer come before the
    # containers of the layer of the language
    return 500


def ordered_paks(index, layer_prefixes=()):
    """The containers of the index in the order the engine opens them."""
    return sorted(index["pak_files"],
                  key=lambda pak: (container_rank(pak, layer_prefixes), pak))


def merge_layer(index, data_dir, prefix=None):
    """The PAKs of another layer of the game (the layer of the language).

    The members of the layer are added to the index under the name of the
    layer (``ENG/INTRO1.PAK``).  The index of the corpus keeps its own
    members: the layer only adds what the corpus does not have, and the
    bytes of a member that is in both are the bytes of the corpus.

    The order in which the engine opens the containers is not the order of
    the index: see ``container_rank`` and ``ordered_paks``.
    """
    other = build_index(data_dir)
    if prefix is None:
        prefix = os.path.basename(os.path.normpath(data_dir)).upper() + "/"
    for name, info in other["pak_files"].items():
        index["pak_files"][prefix + name] = info
        for entry in info["entries"]:
            index["flat_index"].append({
                "pak": prefix + name, "name": entry["name"],
                "offset": entry["offset"], "size": entry["size"],
            })
    index["total_paks"] = len(index["pak_files"])
    index["total_entries"] = len(index["flat_index"])
    return index


def build_index(data_dir):
    pak_files = {}
    flat = []
    for name in sorted(os.listdir(data_dir)):
        if not name.upper().endswith(PAK_SUFFIXES):
            continue
        path = os.path.join(data_dir, name)
        if not os.path.isfile(path):
            continue
        entries = index_pak(path)
        if not entries:
            continue
        pak_files[name] = {
            "path": path,
            "file_size": os.path.getsize(path),
            "entries": entries,
        }
        for e in entries:
            flat.append({"pak": name, "name": e["name"],
                         "offset": e["offset"], "size": e["size"]})
    return {
        "description": "Complete file index for the Lands of Lore DOS PAK corpus",
        "source_path": os.path.abspath(data_dir),
        "total_paks": len(pak_files),
        "total_entries": len(flat),
        "pak_files": pak_files,
        "flat_index": flat,
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description="Index the LoL DOS PAK corpus")
    parser.add_argument("pak_dir", help="the directory that holds the .PAK files")
    parser.add_argument("-o", "--output", default=None,
                        help="where to write the index JSON (default: stdout summary only)")
    args = parser.parse_args(argv)

    if not os.path.isdir(args.pak_dir):
        print("not a directory: %s" % args.pak_dir, file=sys.stderr)
        return 2

    index = build_index(args.pak_dir)
    if args.output:
        with open(args.output, "w") as f:
            json.dump(index, f, indent=2)
    print("PAKs: %d, members: %d" % (index["total_paks"], index["total_entries"]))
    if args.output:
        print("index: %s" % args.output)
    return 0


if __name__ == "__main__":
    sys.exit(main())
