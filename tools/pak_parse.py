#!/usr/bin/env python3
"""PAK parser for Lands of Lore archives.

Port of ScummVM engines/kyra/resource/resource_intern.cpp ResLoaderPak::load
(lines ~292-355) + readString (234-242). Reference is READ-ONLY; this is a
clean-room parse implementation.

Format (LE by default; BE if first uint32 > filesize as signed):
  [0..4)  uint32 = start offset of first data block
  then a list:  name (ASCII bytes up to NUL) + uint32 LE = END offset of that
  block; first block starts at the header offset; list ends at empty name
  (NUL NUL) or when an end offset equals filesize.
  Entry bytes = [startoffset, endoffset).
"""
import struct


class PakError(Exception):
    pass


def _read_string(data, pos):
    """readString: bytes up to (and consuming) the NUL. Returns (str, newpos)."""
    start = pos
    while pos < len(data) and data[pos] != 0:
        pos += 1
    if pos >= len(data):
        raise PakError("eos while reading name string")
    return data[start:pos].decode("ascii", "replace"), pos + 1


def parse_pak_bytes(data):
    """Parse a PAK buffer. Returns list of dicts:
    {name, offset, size} in list order."""
    filesize = len(data)
    if filesize < 4:
        raise PakError("file too small")

    pos = 0
    switch_endian = False
    startoffset = struct.unpack_from("<i", data, 0)[0]
    pos = 4
    if startoffset > filesize or startoffset < 0:
        switch_endian = True
        startoffset = struct.unpack(">i", startoffset.to_bytes(4, "little"))[0] \
            if startoffset >= 0 else struct.unpack(">i", struct.pack("<i", startoffset))[0]
    first_offset = startoffset

    entries = []
    first_file = True
    while pos < len(data):
        # code: startoffset < stream.pos() || > filesize || < 0 -> corrupted
        if startoffset < pos or startoffset > filesize:
            raise PakError(f"corrupted: startoffset {startoffset} < pos {pos}")

        name, pos = _read_string(data, pos)

        if name == "":
            if first_file:
                raise PakError("corrupted: empty name as first entry")
            break

        first_file = False
        fmt = ">i" if switch_endian else "<i"
        endoffset = struct.unpack_from(fmt, data, pos)[0]
        pos += 4

        if endoffset < 0 and pos != first_offset:
            raise PakError("corrupted: negative endoffset")
        if endoffset == 0 or pos == first_offset:
            endoffset = filesize

        if startoffset != endoffset:
            entries.append({
                "name": name,
                "offset": startoffset,
                "size": endoffset - startoffset,
            })

        if endoffset == filesize:
            break
        startoffset = endoffset

    return entries


def parse_pak_file(path):
    with open(path, "rb") as f:
        return parse_pak_bytes(f.read())


if __name__ == "__main__":
    import sys, json
    for p in sys.argv[1:]:
        ents = parse_pak_file(p)
        print(json.dumps({"file": p, "count": len(ents), "entries": ents},
                         ensure_ascii=False))
