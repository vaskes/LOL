#!/usr/bin/env python3
"""The inventory of the scripts of the game (the .INF members of the packs).

Every script of the game is an IFF file of the type EMC2 with three chunks:

  TEXT  the strings of the script (the bytes);
  ORDR  the table of the functions: for every function the index of the word
        of DATA where it begins (the values 0xFFFF are the free functions);
  DATA  the code: the words of the instructions and their immediates.

The words are big-endian (the port reads them with READ_BE_UINT16 in
lolcore/game/script/script.cpp).  One instruction is one word, plus one more
word when the immediate is 16-bit:

  the high byte of the word: the low five bits are the opcode (0..18, the
  table of lolcore/game/script/script.cpp), the three high bits are the form
  of the parameter:

    0x80  the absolute jump: the opcode is 0 (op_jmp) and the parameter is
          the 15-bit address of the word;
    0x40  the parameter is the signed byte of the low half of the word;
    0x20  the parameter is the next word of DATA;
    0x00  the parameter is 0.

This script reads every .INF of the packs of the CD and reports the volume of
the code, the number of the functions and the histogram of the instructions
and of the calls of the engine (the ids of op_sysCall).

Usage:
  python3 tools/script_inventory.py [--repo /opt/lol] [--top 25]
"""
import argparse
import collections
import os
import struct
import sys

REPO_DEFAULT = "/opt/lol"
REPO = REPO_DEFAULT

# the table of the interpreter (lolcore/game/script/script.cpp)
OPCODES = [
    "jmp", "setRetValue", "pushRetOrPos", "push", "push", "pushReg",
    "pushBPNeg", "pushBPAdd", "popRetOrPos", "popReg", "popBPNeg",
    "popBPAdd", "addSP", "subSP", "sysCall", "ifNotJmp", "negate", "eval",
    "setRetAndJmp",
]
OP_JMP = 0
OP_SYSCALL = 0x0E


def read_members(path):
    """The members of a pack: the parser of the tree (tools/pak_parse.py)."""
    sys.path.insert(0, os.path.join(REPO, "tools"))
    from pak_parse import parse_pak_bytes
    with open(path, "rb") as fh:
        raw = fh.read()
    return parse_pak_bytes(raw), raw


def read_iff(data):
    """The chunks of an IFF file: the FORM header and the sub-chunks."""
    if data[:4] != b"FORM":
        raise ValueError("not an IFF file")
    form_type = data[8:12]
    pos = 12
    chunks = {}
    while pos + 8 <= len(data):
        cid = data[pos:pos + 4]
        size = struct.unpack(">I", data[pos + 4:pos + 8])[0]
        chunks[cid] = data[pos + 8:pos + 8 + size]
        pos += 8 + size + (size & 1)
    return form_type, chunks


def words_of(payload):
    """The words of a chunk: big-endian, as the port reads them."""
    return list(struct.unpack(">%dH" % (len(payload) // 2), payload))


def decode(words, index):
    """One instruction at the word index: (opcode, parameter, size)."""
    code = words[index]
    high = code >> 8
    opcode = high & 0x1F
    if high & 0x80:
        opcode = OP_JMP
        param = code & 0x7FFF
        size = 1
    elif high & 0x40:
        param = code & 0xFF
        if param > 127:
            param -= 256
        size = 1
    elif high & 0x20:
        param = words[index + 1] if index + 1 < len(words) else 0
        size = 2
    else:
        param = 0
        size = 1
    return opcode, param, size


def scan(words):
    """The linear scan of the code: the histogram of the instructions."""
    hist = collections.Counter()
    calls = collections.Counter()
    index = 0
    count = 0
    while index < len(words):
        opcode, param, size = decode(words, index)
        name = OPCODES[opcode] if opcode < len(OPCODES) else "op%d" % opcode
        hist[name] += 1
        if opcode == OP_SYSCALL:
            # the port takes the id as an uint8 (op_sysCall: const uint8 id = _parameter)
            calls[param & 0xFF] += 1
        count += 1
        index += size
    return hist, calls, count


def packs_of(repo):
    """The packs of the CD of the tree."""
    packs = []
    for dirpath, dirnames, filenames in os.walk(os.path.join(repo, "game/_iso/DATA")):
        for fn in sorted(filenames):
            if fn.upper().endswith(".PAK"):
                packs.append(os.path.join(dirpath, fn))
    packs.sort()
    return packs


def census(repo):
    """The census of the scripts: the rows, the histogram, the calls, the totals."""
    global REPO
    REPO = repo
    rows = []
    hist = collections.Counter()
    calls = collections.Counter()
    totals = {"text": 0, "words": 0, "funcs": 0, "inst": 0}
    for pak in packs_of(repo):
        entries, raw = read_members(pak)
        for entry in entries:
            name = entry["name"]
            if not name.upper().endswith(".INF"):
                continue
            data = raw[entry["offset"]:entry["offset"] + entry["size"]]
            try:
                form_type, chunks = read_iff(data)
            except ValueError as exc:
                rows.append((name, "ERR %s" % exc))
                continue
            text = chunks.get(b"TEXT", b"")
            ordr = words_of(chunks.get(b"ORDR", b""))
            words = words_of(chunks.get(b"DATA", b""))
            h, c, count = scan(words)
            hist.update(h)
            calls.update(c)
            totals["text"] += len(text)
            totals["words"] += len(words)
            totals["funcs"] += len(ordr)
            totals["inst"] += count
            free = len([x for x in ordr if x == 0xFFFF])
            rows.append((name, "%s: text %d B, ordr %d functions (%d free), data %d words, %d instructions"
                         % (os.path.basename(pak), len(text), len(ordr), free,
                            len(words), count)))
    return rows, hist, calls, totals


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=REPO_DEFAULT)
    ap.add_argument("--top", type=int, default=25)
    args = ap.parse_args()

    rows, hist, calls, totals = census(args.repo)
    print("=== the scripts of the game ===")
    for name, info in rows:
        print("  %-14s %s" % (name, info))
    print("")
    print("the scripts: %d" % len(rows))
    print("the strings (TEXT): %d bytes" % totals["text"])
    print("the code (DATA): %d words" % totals["words"])
    print("the instructions (the linear scan): %d" % totals["inst"])
    print("")
    print("=== the instructions ===")
    for name, count in hist.most_common():
        print("  %-16s %6d" % (name, count))
    print("")
    print("=== the calls of the engine (op_sysCall) ===")
    print("  the distinct ids: %d" % len(calls))
    for ident, count in calls.most_common(args.top):
        print("  id %3d: %5d" % (ident, count))


if __name__ == "__main__":
    main()
