#!/usr/bin/env python3
"""Wave 0/1: LoL text chain decoder (clean-room port of ScummVM code).

Chain (verified in ScummVM tree):
  getLangString (engine/lol.cpp:1067): id&0x4000 -> LANDS.<lang>, else
  _levelLangFile; entry = buffer + LE16(buffer + (id&0x3FFF)*2);
  string = NUL-terminated; decodeString1 (engine/util.cpp:29) then
  decodeString2 (util.cpp:70); display CP is ISO-8859-1 -> UTF-8.

Tables decodeTable1/decodeTable2 are extracted at import time from the
READ-ONLY reference file engine/util.cpp (no manual transcription).
"""
import os
import re
import struct

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UTIL_CPP = os.path.join(REPO, "scummvm-2026.4.0", "engines", "kyra",
                        "engine", "util.cpp")


def _extract_table(src_text, name):
    m = re.search(r"decodeTable%s?\b" % re.escape(name), src_text)
    m = re.search(r"static const uint8 %s\[\]\s*=\s*\{(.*?)\};" % re.escape(name),
                  src_text, re.S)
    vals = [int(x, 16) for x in re.findall(r"0x([0-9A-Fa-f]{2})", m.group(1))]
    return bytes(vals)


with open(UTIL_CPP, "r") as _f:
    _src = _f.read()
DECODE_TABLE1 = _extract_table(_src, "decodeTable1")
DECODE_TABLE2 = _extract_table(_src, "decodeTable2")
assert len(DECODE_TABLE1) == 16, len(DECODE_TABLE1)
assert len(DECODE_TABLE2) == 128, len(DECODE_TABLE2)


def decode_string1(src: bytes) -> bytes:
    """Util::decodeString1 (util.cpp:29)."""
    out = bytearray()
    for b in src:
        c = b
        if c & 0x80:
            c &= 0x7F
            out.append(DECODE_TABLE1[(c & 0x78) >> 3])
            c = DECODE_TABLE2[c]
        out.append(c)
    return bytes(out)


def decode_string2(src: bytes) -> bytes:
    """Util::decodeString2 (util.cpp:70): 0x1B escape -> next byte + 0x7F."""
    out = bytearray()
    i = 0
    while i < len(src):
        b = src[i]
        if b == 0x1B:
            i += 1
            if i < len(src):
                out.append((src[i] + 0x7F) & 0xFF)
        else:
            out.append(b)
        i += 1
    return bytes(out)


def read_cstr(data: bytes, pos: int) -> bytes:
    end = data.find(b"\x00", pos)
    if end < 0:
        raise ValueError("NUL-terminated string not found at %d" % pos)
    return data[pos:end]


def decode_entry(data: bytes, offset: int) -> str:
    s = read_cstr(data, offset)
    s = decode_string2(decode_string1(s))
    return s.decode("iso-8859-1")


def split_table(data: bytes):
    """Header = uint16 LE offset table covering ids 0..T-1 with T = vals[0]/2
    (table occupies [0, vals[0])). Returns (T, vals)."""
    n = len(data) // 2
    vals = struct.unpack_from("<%dH" % n, data, 0)
    t = vals[0] // 2
    return t, vals


def is_table_format(data: bytes) -> bool:
    if len(data) < 8:
        return False
    t, vals = split_table(data)
    if t < 4 or 2 * t > len(vals):
        return False
    # offsets must point past the table and be non-decreasing
    return all(vals[i] >= 2 * t for i in range(t)) and all(
        vals[i] >= vals[i - 1] for i in range(1, t))


def decode_lang_file(data: bytes):
    """Decode a LANDS.<lang>/LEVELxx.<lang> payload.
    Returns (kind, entries): kind='table' -> list of {id, offset, text};
    kind='raw' -> plain latin1 text str."""
    if is_table_format(data):
        t, vals = split_table(data)
        entries = []
        for i in range(t):
            off = vals[i]
            if off == 0:
                continue
            entries.append({"id": i, "offset": off, "text": decode_entry(data, off)})
        return "table", entries
    return "raw", data.decode("iso-8859-1", "replace")


if __name__ == "__main__":
    import sys, json
    for p in sys.argv[1:]:
        data = open(p, "rb").read()
        kind, obj = decode_lang_file(data)
        print(p, "kind=", kind)
        if kind == "table":
            for e in obj[:5]:
                print(json.dumps(e, ensure_ascii=False))
            print("... entries:", len(obj))
        else:
            print(obj[:200])
