#!/usr/bin/env python3
"""The check of the listings of the scripts of the game.

The scripts of the game (the .INF members of the packs of the CD) hold the
logic of the game in the pseudo assembly of Westwood (the EMC).  The tool
`tools/script_disasm.py` disassembles them into a listing that a human can
read; this check proves that the listing loses nothing: it covers every word
of the code and it is assembled back into the bytes of the original.

What is checked
    C1  the coverage: the listing covers 100 % of the words of DATA.  Every
        word of the code is either an instruction (with its immediate word)
        or the descriptor of a function (the mask of its trigger).  The
        addresses of the listing are consecutive: from 0 to the last word.
    C2  the round trip: the listing, assembled back by the tool, is equal
        to the bytes of DATA, word by word.  The assembler rebuilds the
        words from the mnemonics and the operands; the column of the raw
        words of the listing is not used.
    C3  the descriptors: the words that the listing marks as the mask of
        the trigger of a function are the words that the table ORDR of the
        original names.
    C4  the strings: the table of the names (the chunk TEXT) is the table
        of the offsets of the names, and the names follow it.
    C5  the freshness: the committed listing is the listing that the tool
        writes for the data of the CD that is in the tree now.

The exit code is 0 when every check passes, 1 otherwise.

    usage: python3 docs/port/acceptance/check_script_listing.py [repo root]
"""
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.abspath(os.path.join(HERE, "..", ".."))

sys.path.insert(0, os.path.join(ROOT, "tools"))
import script_disasm as dis  # noqa: E402
import script_inventory as inv  # noqa: E402

PILOT = ["ONETIME.INF", "ITEM.INF", "LEVEL1.INF"]
LISTINGS = os.path.join(ROOT, "docs", "port", "scripts")


def main():
    failures = []
    annot = dis.Annotator(ROOT)
    scripts = []
    for name, pak, data in dis.read_scripts(ROOT):
        if name.upper() in PILOT:
            scripts.append((name, dis.Script(name, pak, data).decode()))
    if len(scripts) != len(PILOT):
        failures.append("the scripts of the pilot: %d of %d" % (len(scripts), len(PILOT)))

    for name, script in scripts:
        path = os.path.join(LISTINGS, name + ".asm")
        if not os.path.exists(path):
            failures.append("%s: the listing is missing (%s)" % (name, path))
            continue
        with open(path, "r", encoding="utf-8") as fh:
            text = fh.read()

        # C1: the coverage
        words = dis.assemble(text)
        if len(words) != len(script.words):
            failures.append("%s: the listing covers %d words, the code has %d"
                            % (name, len(words), len(script.words)))
        covered = len(script.words) - len(script.data_words)
        if covered != len(script.words) - len(script.descriptors):
            failures.append("%s: the coverage of the words is wrong" % name)

        # C2: the round trip
        if words != script.words:
            for i, (a, b) in enumerate(zip(words, script.words)):
                if a != b:
                    failures.append("%s: the word %d: %04X != %04X" % (name, i, a, b))
                    break
            else:
                failures.append("%s: the listing is longer than the code" % name)

        # C3: the descriptors
        listed = {}
        for line in text.splitlines():
            if "the mask of the trigger" not in line:
                continue
            addr = int(line.split(":")[0], 16)
            index = int(line.rsplit("function", 1)[1].strip())
            listed[addr] = index
        if listed != script.descriptors:
            failures.append("%s: the descriptors of the listing are not the table ORDR" % name)

        # C4: the strings
        names, positions = dis.parse_text(script.text)
        if names:
            table = [struct.unpack(">H", script.text[2 * i:2 * i + 2])[0]
                     for i in range(len(names))]
            if table != positions:
                failures.append("%s: the table of the names is not the table of the offsets" % name)

        # C5: the freshness
        if text != dis.listing(script, annot):
            failures.append("%s: the committed listing is not the listing of the tool" % name)

        print("%-12s %5d words, %5d instructions, %4d descriptors, %4d names: %s"
              % (name, len(script.words), len(script.instructions),
                 len(script.descriptors), len(names),
                 "ok" if not failures else "see the failures"))

    if failures:
        print("")
        for line in failures:
            print("FAIL %s" % line)
        return 1
    print("")
    print("the check of the listings: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
