#!/usr/bin/env python3
"""The palette gate: the colours of the game have to reach the screen the
way ScummVM lays them out.

The chain the game uses for a palette:

    the script names a .PAL file
        -> Screen::loadPalette(filename, pal)        (graphics/screen.cpp)
        -> Palette::loadVGAPalette()                 (6 bit per channel)
        -> Screen::setScreenPalette(pal)             (6 bit -> 8 bit)
        -> Host::setPalette(colors, start, count)    (the host of the port)

The step that decides the colours is the last one of the two ScummVM
formulas:

    screenPal[3 * i + 0] = (pal[i * 3 + 0] * 0xFF) / 0x3F;

(scummvm-2026.4.0/engines/kyra/graphics/screen.cpp:990, the same line in
lolcore/game/graphics/screen.cpp).

This tool proves the chain without an engine:

  * it reads the bytes of a .PAL file of the tree,
  * it lays them out with the formula of ScummVM,
  * it compares them byte for byte with the palette the host received
    (the dump of --dump-palette),
  * it shows what the host would write into a frame if it converted the
    colours a second time -- that is the defect this wave found.

usage:
    check_palette.py --pal FILE [--palette-dump FILE] [--source-root DIR]
"""

import argparse
import glob
import os
import re
import sys

VGA_BYTES_PER_COLOR = 3
VGA_MAX = 0x3F


def scummvm_palette(raw: bytes) -> bytes:
    """The colours of the screen, the way ScummVM lays them out."""
    out = bytearray()
    for i in range(0, len(raw) - VGA_BYTES_PER_COLOR + 1, VGA_BYTES_PER_COLOR):
        for c in raw[i:i + VGA_BYTES_PER_COLOR]:
            out.append((c & VGA_MAX) * 0xFF // VGA_MAX)
    return bytes(out)


def double_converted(palette: bytes) -> bytes:
    """What a host that converts the colours a second time would write."""
    out = bytearray()
    for value in palette:
        out.append((value * 0xFF) // VGA_MAX & 0xFF)
    return bytes(out)


def check_sources(source_root: str) -> bool:
    """Our formulas have to be the formulas of ScummVM."""
    ours = os.path.join(source_root, "lolcore/game/graphics/screen.cpp")
    theirs = os.path.join(source_root, "scummvm-2026.4.0/engines/kyra/graphics/screen.cpp")
    pattern = re.compile(r"\(pal\[i \* 3 \+ (\d)\] \* 0xFF\) / 0x3F")
    ok = True
    for path, name in ((ours, "lolcore"), (theirs, "scummvm")):
        if not os.path.exists(path):
            print("НЕТ ФАЙЛА: %s" % path)
            ok = False
            continue
        found = pattern.findall(open(path, encoding="utf-8", errors="replace").read())
        if sorted(found) != ["0", "1", "2"]:
            print("ФОРМУЛА %s: не найдена (найдено %s) в %s" % (name, found, path))
            ok = False
        else:
            print("ФОРМУЛА %s: 6->8 бит, каналы R,G,B — %s" % (name, path))
    return ok


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--pal", required=True, help="the .PAL file of the tree")
    parser.add_argument("--palette-dump", help="the dump of --dump-palette")
    parser.add_argument("--source-root", default=os.getcwd(),
                        help="the root of the repository (default: the working directory)")
    args = parser.parse_args()

    ok = check_sources(args.source_root)

    raw = open(args.pal, "rb").read()
    print("ФАЙЛ %s: %d байт (%d цветов x %d)" %
          (args.pal, len(raw), len(raw) // VGA_BYTES_PER_COLOR, VGA_BYTES_PER_COLOR))
    expected = scummvm_palette(raw)
    print("ПО ФОРМУЛЕ SCUMMVM (6->8 бит): первые 12 байт: %s" %
          " ".join("%02X" % b for b in expected[:12]))

    if args.palette_dump:
        pattern = args.palette_dump if args.palette_dump.endswith(".*") else args.palette_dump + ".*"
        dumps = sorted(glob.glob(pattern))
        files = [args.palette_dump] + dumps
        files = [f for f in files if os.path.exists(f)]
        if not files:
            print("ДАМПОВ ПАЛИТРЫ НЕТ: %s" % args.palette_dump)
            ok = False
        else:
            best = None
            exact = 0
            for f in files:
                got = open(f, "rb").read()
                if len(got) != len(expected):
                    continue
                diff = [i for i in range(len(got)) if got[i] != expected[i]]
                if not diff:
                    exact += 1
                if best is None or len(diff) < best[1]:
                    best = (f, len(diff), got)
            print("ДАМПОВ ПАЛИТРЫ: %d (из %s)" % (len(files), args.palette_dump))
            print("СОВПАДЕНИЙ С ФОРМУЛОЙ SCUMMVM БАЙТ В БАЙТ: %d" % exact)
            if best:
                f, n, got = best
                print("БЛИЖАЙШИЙ ДАМП %s: различающихся байт: %d из %d" % (f, n, len(expected)))
                if n:
                    for i in [i for i in range(len(got)) if got[i] != expected[i]][:6]:
                        print("  байт %d: хост %02X, формула %02X" % (i, got[i], expected[i]))
                    ok = False
                else:
                    print("  байт в байт совпадает с формулой ScummVM")

                broken = double_converted(expected)
                diff2 = [i for i in range(len(got)) if got[i] != broken[i]]
                print("ЕСЛИ БЫ ЦВЕТ ПЕРЕВОДИЛИ ВТОРОЙ РАЗ: различающихся байт: %d из %d" %
                      (len(diff2), len(broken)))
                for i in diff2[:6]:
                    print("  байт %d: второй перевод дал %02X, правильно %02X" %
                          (i, broken[i], expected[i]))

    print("ГЕЙТ ПАЛИТРЫ: %s" % ("ЗЕЛЁНЫЙ" if ok else "КРАСНЫЙ"))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
