#!/usr/bin/env python3
"""Build the data of the port for the text: the texts of the game as a
JSON document.

The text of the game (the files LANDS.ENG and LEVELxx.ENG, and their
siblings in French and in German) is a table of the offsets of the strings
with the strings themselves:

    the head of the file is a table of 16 bit little endian offsets: the
    entry of the index i is at the word i, and it is the offset of the
    string i in the file.  The number of the strings is the offset of the
    first string divided by two.  Every string ends with a zero byte.

The strings of 1994 are not plain text: they are packed.  The runtime
decodes them in two steps (Util::decodeString1 and Util::decodeString2 of
lolcore/game/engine/util.cpp): the first step turns the bytes with the
high bit into letters, the second one turns the escape 0x1B into the
character that follows it.

The data of the port holds the decoded strings as the text of the game:
the bytes of a string are the code page of the game (DOS 850, the table of
lolcore/platform/lol_text.cpp), and the JSON holds them as the Unicode
characters they stand for.  The runtime turns them back into the bytes of
the game, and the game writes on the screen the same letters it wrote in
1994.

The tool refuses to take a file whose text does not come back byte by byte
out of the Unicode of the JSON: the file of the port is written only when
the round trip is exact, entry by entry.

The usage:
    python3 tools/build_port_text.py --pak-dir game/_iso/DATA \
        --layer-dir game/_iso/DATA/ENG --out port/data/text.json
"""

import argparse
import json
import os
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
# the index of the PAK files is the tool of the graphics
sys.path.insert(0, os.path.join(HERE, "graphics"))

from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402

REPO = os.path.dirname(HERE)

# The tables of the game are read out of the sources of the port, so that
# the text of the port is decoded by the very same tables the runtime
# decodes the text of 1994 with.
UTIL_CPP = os.path.join(REPO, "lolcore", "game", "engine", "util.cpp")
TEXT_CPP = os.path.join(REPO, "lolcore", "platform", "lol_text.cpp")

# The extensions of the language of the game: the text of the game is in
# these files.
LANG_EXTENSIONS = (".ENG", ".FRE", ".GER")


def _extract_bytes_table(src_text, name):
    """The table of the bytes out of the source of the port."""
    match = re.search(r"static const uint8 %s\[\]\s*=\s*\{(.*?)\};" %
                      re.escape(name), src_text, re.S)
    if not match:
        raise ValueError("the table %s is not in the source of the port" % name)
    values = [int(x, 16) for x in
              re.findall(r"0x([0-9A-Fa-f]{2})", match.group(1))]
    return bytes(values)


def _extract_word_table(src_text, name):
    """The table of the code points out of the source of the port."""
    match = re.search(r"%s\[128\]\s*=\s*\{(.*?)\};" % re.escape(name),
                      src_text, re.S)
    if not match:
        raise ValueError("the table %s is not in the source of the port" % name)
    values = [int(x, 16) for x in
              re.findall(r"0x([0-9A-Fa-f]{4})", match.group(1))]
    return values


with open(UTIL_CPP, "r") as _handle:
    _UTIL_SRC = _handle.read()
DECODE_TABLE1 = _extract_bytes_table(_UTIL_SRC, "decodeTable1")
DECODE_TABLE2 = _extract_bytes_table(_UTIL_SRC, "decodeTable2")
assert len(DECODE_TABLE1) == 16, len(DECODE_TABLE1)
assert len(DECODE_TABLE2) == 128, len(DECODE_TABLE2)

with open(TEXT_CPP, "r") as _handle:
    _TEXT_SRC = _handle.read()
DOS850_HIGH = _extract_word_table(_TEXT_SRC, "kDos850High")
assert len(DOS850_HIGH) == 128, len(DOS850_HIGH)


def decode_string1(src):
    """Util::decodeString1 (lolcore/game/engine/util.cpp)."""
    out = bytearray()
    for byte in src:
        char = byte
        if char & 0x80:
            char &= 0x7F
            out.append(DECODE_TABLE1[(char & 0x78) >> 3])
            char = DECODE_TABLE2[char]
        out.append(char)
    return bytes(out)


def decode_string2(src):
    """Util::decodeString2: the escape 0x1B is the character after it."""
    out = bytearray()
    index = 0
    while index < len(src):
        byte = src[index]
        if byte == 0x1B:
            index += 1
            if index < len(src):
                out.append((src[index] + 0x7F) & 0xFF)
        else:
            out.append(byte)
        index += 1
    return bytes(out)


def dos850_to_unicode(byte):
    """The code point of a byte of the code page of the game."""
    if byte < 0x80:
        return byte
    return DOS850_HIGH[byte - 0x80]


def unicode_to_dos850(code):
    """The byte of the code page of the game of a code point, None when the
    code page does not have it."""
    if code < 0x80:
        return code
    for index in range(128):
        if DOS850_HIGH[index] == code:
            return 0x80 + index
    return None


def parse_lang_file(data):
    """The strings of a file of the text of the game.

    None when the file is not a file of the text of the game.
    """
    # the size of the file is not even: the last string of the file
    # has no padding behind it
    if len(data) < 4:
        return None

    count_words = len(data) // 2
    offsets = struct.unpack_from("<%dH" % count_words, data, 0)
    count = offsets[0] // 2
    if count < 1 or 2 * count > len(offsets):
        return None

    strings = []
    for index in range(count):
        offset = offsets[index]
        # the string lies after the table of the offsets and inside the file
        if offset < 2 * count or offset >= len(data):
            return None
        end = data.find(b"\x00", offset)
        if end < 0:
            return None
        strings.append(data[offset:end])

    return strings


def convert(raw):
    """The text of the port for one file of the text of the game.

    None when the file is not a file of the text of the game, or when the
    text does not come back byte by byte out of the Unicode.
    """
    strings = parse_lang_file(raw)
    if strings is None:
        return None

    texts = []
    for index, packed in enumerate(strings):
        decoded = decode_string2(decode_string1(packed))

        # the bytes of the string are the code page of the game: the JSON
        # holds the characters they stand for
        text = "".join(chr(dos850_to_unicode(byte)) for byte in decoded)

        # the round trip: the Unicode of the JSON must give the bytes of
        # the game back, byte by byte
        back = bytearray()
        for char in text:
            byte = unicode_to_dos850(ord(char))
            if byte is None:
                print("    the string %d has a character the code page of "
                      "the game does not have" % index)
                return None
            back.append(byte)
        if bytes(back) != decoded:
            print("    the string %d does not come back byte by byte" % index)
            return None

        texts.append(text)

    return texts


def lang_members(pak_dir, layer_dir):
    """The members of the game that hold the text of the game: the name of
    the member and the bytes.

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
                if not name.endswith(LANG_EXTENSIONS):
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

    members = lang_members(args.pak_dir, args.layer_dir)
    texts = {}
    errors = []
    for name, (source, raw) in sorted(members.items()):
        converted = convert(raw)
        if converted is None:
            errors.append("%s (%s)" % (name, source))
            continue
        texts[name] = converted
        print("the text of %-14s %5d strings (%s)" %
              (name, len(converted), source))

    if errors:
        print("the files that are not read: %d %s" % (len(errors), sorted(errors)))

    document = {"version": 1, "text": texts}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True,
                  ensure_ascii=False)

    print("the text of the game: %d files, %d strings" %
          (len(texts), sum(len(strings) for strings in texts.values())))
    print("the file of the port data: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
