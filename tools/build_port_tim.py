#!/usr/bin/env python3
"""Build the data of the port for the TIM: the cinematics of the game as a
JSON document.

A TIM is an IFF file (a FORM chunk with the type AVFS) with two chunks
inside: the code (AVTL) and the strings (TEXT).

The code is a table of 16 bit words.  The first words of the table are the
entry points of the functions of the cinematic, and the rest of the table
is the code: an instruction is

    the length of the instruction in words, the delay in ticks,
    the opcode (the lower byte) and the flag (the higher byte),
    the parameters of the instruction

and the next instruction is the length of the instruction further.  The
functions of the table are the chains of the instructions: the entry point
of the first function is the number of the words of the head of the table,
the entry point of the second one is the word after the chain of the first
one, and so on.

The strings are a table of the offsets of the strings: the entry of the
index i is at the word i of the chunk, and it is the offset of the string
in the chunk.  The runtime reads the file names of the cinematics (the
palettes, the scenes, the overlays, the bitmaps) through this table.

The data of the port holds the strings as a list and the chains of the
instructions as a list of lists: every instruction is a flat array of the
opcode, the delay, the flag and the parameters.  The runtime builds the
table of the words and the table of the strings out of them, and the
cinematic runs exactly as it ran with the file of 1994.

The usage:
    python3 tools/build_port_tim.py --pak-dir game/_iso/DATA \
        --layer-dir game/_iso/DATA/ENG --out port/data/tim.json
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

TOOL_NAME = "tools/build_port_tim.py"

# The number of the functions the runtime holds (the TIM struct of the
# port: the kCountFuncs constant).
MAX_FUNCTIONS = 10


def parse_iff(raw):
    """The chunks of an IFF file: the tag of the chunk and its payload."""
    if len(raw) < 12 or raw[:4] != b"FORM":
        return None

    chunks = {}
    pos = 12
    while pos + 8 <= len(raw):
        tag = raw[pos:pos + 4]
        size = struct.unpack_from(">I", raw, pos + 4)[0]
        payload = raw[pos + 8:pos + 8 + size]
        chunks[tag] = payload
        pos += 8 + size + (size & 1)

    return chunks


def disassemble(words, start, end):
    """The instructions of a chain of the table of the words.

    None when the chain is broken: the length of an instruction must be
    at least three words, and the chain must end exactly at the end.
    """
    out = []
    pos = start
    while pos < end:
        size = words[pos]
        if size < 3 or pos + size > end:
            return None
        out.append([words[pos + 2] & 0xFF, words[pos + 1], words[pos + 2] >> 8] +
                   list(words[pos + 3:pos + size]))
        pos += size

    if pos != end:
        return None
    return out


def rebuild_words(chains):
    """The table of the words of a TIM out of the chains of the instructions.

    The head of the table holds the entry point of every function, and the
    chains of the instructions follow one another.
    """
    starts = []
    pos = len(chains)
    for chain in chains:
        starts.append(pos)
        pos += sum(len(instruction) for instruction in chain)

    words = list(starts)
    for chain in chains:
        for instruction in chain:
            # the instruction of the file: the length of the instruction,
            # the delay, the opcode and the flag, the parameters
            words.append(len(instruction))
            words.append(instruction[1])
            words.append(instruction[0] | (instruction[2] << 8))
            words += instruction[3:]

    return words, starts


def parse_strings(chunk):
    """The strings of the table of the TEXT chunk.

    The head of the chunk is the table of the offsets: the entry of the
    index i is at the word i, and it is the offset of the string in the
    chunk.  The table ends where the strings begin, and every entry of the
    table must point to a string of the chunk.
    """
    if not chunk:
        return None

    strings = []
    index = 0
    while index * 2 + 1 < len(chunk):
        offset = struct.unpack_from("<H", chunk, index * 2)[0]
        # the string must lie after the table and inside the chunk
        if offset < (index + 1) * 2 or offset >= len(chunk):
            break
        end = chunk.find(b"\x00", offset)
        if end < 0:
            break
        text = chunk[offset:end]
        if not text or any(c < 32 or c > 126 for c in text):
            break
        strings.append(text.decode("latin-1"))
        index += 1

    if not strings:
        return None

    # the strings of the chunk must be exactly the strings of the table
    area = chunk[index * 2:]
    if not area:
        return None
    joined = b""
    for text in strings:
        joined += text.encode("latin-1") + b"\x00"
    if not area.startswith(joined):
        return None

    return strings


def convert(raw):
    """The data of the port for one TIM.  None when the file is not one."""
    chunks = parse_iff(raw)
    if not chunks or b"AVTL" not in chunks:
        return None

    code = chunks[b"AVTL"]
    if len(code) < 4 or len(code) % 2:
        return None

    words = list(struct.unpack_from("<%dH" % (len(code) // 2), code, 0))
    count = len(words)

    # the head of the table: the entry point of the first function is the
    # number of the words of the head itself
    functions = words[0]
    if functions < 1 or functions > MAX_FUNCTIONS or functions > count:
        return None

    bounds = [words[i] for i in range(functions)]
    for i in range(functions - 1):
        if bounds[i + 1] <= bounds[i] or bounds[i] < functions:
            return None
    bounds.append(count)

    chains = []
    for i in range(functions):
        chain = disassemble(words, bounds[i], bounds[i + 1])
        if chain is None:
            return None
        chains.append(chain)

    # the check of the round trip: the table of the words that is built
    # out of the instructions must be the table of the file, byte by byte
    rebuilt, head = rebuild_words(chains)
    if rebuilt != words:
        return None

    strings = []
    if b"TEXT" in chunks:
        found = parse_strings(chunks[b"TEXT"])
        if found is None:
            return None
        strings = found

    return {"functions": functions, "strings": strings, "chains": chains}


def tim_members(pak_dir, layer_dir):
    """The TIM members of the game: the name of the member and the bytes.

    The containers are read in the order the engine opens them, so the
    first copy of a member is the copy the runtime reads.
    """
    index = build_index(pak_dir)
    layer_prefixes = []
    if layer_dir:
        merge_layer(index, layer_dir)
        layer_prefixes.append(
            os.path.basename(os.path.normpath(layer_dir)).upper() + "/")

    found = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not name.endswith(".TIM"):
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
    parser.add_argument("--layer-dir", default=None,
                        help="the layer of the language (the PAK files of it)")
    parser.add_argument("--out", required=True,
                        help="the file of the data of the port")
    args = parser.parse_args(argv)

    tims = {}
    errors = []
    for name, (source, raw) in sorted(tim_members(args.pak_dir, args.layer_dir).items()):
        data = convert(raw)
        if data is None:
            errors.append("%s (%s)" % (name, source))
            continue
        tims[name] = data
        print("the TIM %-14s %2d functions, %5d instructions, %3d strings (%s)" %
              (name, data["functions"],
               sum(len(chain) for chain in data["chains"]),
               len(data["strings"]), source))

    document = {"version": 1, "tim": tims}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    print("the TIM: %d" % len(tims))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))
    print("the file of the port data: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
