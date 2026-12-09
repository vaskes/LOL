#!/usr/bin/env python3
"""The animation blocks of the cinematics of the game: the list of them.

The cinematics of the game are the TIM members: the instruction of a TIM
opens the movie of an animation (the opcode 0x02) and draws its frames
(the opcode 0x06).  A movie of a cinematic is drawn over the picture of
the page of the indices, and the picture of the page comes from the CPS
file of the same name (the bit 2 of the flags of the opcode 0x02): the CPS
holds the background of the full screen, and the WSA holds the frames of
the animation that are laid over it.

The slots of the movies are reused: a TIM opens a movie in the slot 1,
draws the frames of it, opens the next movie in the same slot and draws
the frames of that one.  The frames belong to the movie that the slot
holds at the moment of the draw, and the tool walks the chains of the
instructions in the order of the game to tell them apart.

The frames are drawn by three ways:
  * the opcode 0x06 of the TIM (the movie of the slot is drawn into the
    page of the draw);
  * the opcode 0x19 of the TIM (the opcode of the game): the prologue
    draws the frames of the movies with the opcode 0x04 of the table of
    the prologue (the process of the frame of the movie with the scale),
    and the epilogue draws them with the opcode 0x0C of the table of the
    epilogue (the frame of the movie into the page 2 and the copy of the
    rectangle of it into the page 0).

The usage:
    python3 tools/list_cinematics.py [--tim port/data/tim.json]
        [--index port/data/graphics-index.json]
        [--manifest game/graphics/png/manifest.tsv]
        [--keys docs/port/census/palette-keys.tsv]
        [--all] [--tsv FILE]
"""

import argparse
import json
import os
import sys

# The opcodes of the TIM that the runtime of the port reads
# (lolcore/game/script/script_tim.cpp).
OP_INIT_WSA = 0x02
OP_UNINIT_WSA = 0x03
OP_WSA_DISPLAY_FRAME = 0x06
OP_EXEC_OPCODE = 0x19

# The bits of the flags of the opcode 0x02 (initAnimStruct of the
# runtime, lolcore/game/script/script_tim.cpp).
FLAG_FADE = 0x02
FLAG_CPS = 0x04
FLAG_PALETTE = 0x10

# The bits of the flags that are the mode of the draw of the frame
# (the bits 12 to 15 of the flags: the plot of the copy).
PLOT_SHIFT = 12
PLOT_MASK = 0xF

# The opcodes of the game that draw the frames of a movie
# (the tables of the opcodes, lolcore/game/script/script_lol.cpp).
LOL_OP_PROCESS_WSA_FRAME = 0x04
LOL_OP_DISPLAY_ANIM_FRAME = 0x0C

# The cinematics that the game opens with the table of the opcodes of the
# prologue and of the epilogue (the others are the cinematics of the game).
TIM_INTRO = "LOLINTRO.TIM"
TIM_OUTRO = "LOLFINAL.TIM"


def flags_text(flags):
    """The flags of the opcode 0x02: the bits that the runtime reads."""
    parts = []
    if flags & FLAG_FADE:
        parts.append("fade")
    if flags & FLAG_CPS:
        parts.append("cps")
    if flags & FLAG_PALETTE:
        parts.append("own-palette")
    plot = (flags >> PLOT_SHIFT) & PLOT_MASK
    if plot:
        parts.append("plot%d" % plot)
    return ",".join(parts) if parts else "-"


def decode(tim_name, tim):
    """The animation blocks of one TIM: the list of them.

    A block is a dictionary: the slot of the movie, the name of the file
    of the movie, the name of the background of the full screen (the CPS
    of the same name), the frames that the cinematic draws and the flags.
    The blocks are in the order of the game.
    """
    strings = tim.get("strings", [])
    blocks = []
    # the block that every slot holds at the moment
    current = {}
    for chain in tim.get("chains", []):
        for instruction in chain:
            opcode = instruction[0]
            params = instruction[3:]
            if opcode == OP_INIT_WSA:
                slot = params[0]
                name = strings[params[1]] if params[1] < len(strings) else "?"
                flags = params[5] if len(params) > 5 else 0
                block = {
                    "tim": tim_name,
                    "slot": slot,
                    "name": name,
                    "cps": (name + ".CPS") if (flags & FLAG_CPS) else "",
                    "wsa": name + ".WSA",
                    "x": params[2],
                    "y": params[3],
                    "offscreen": params[4],
                    "flags": flags,
                    "frames": [],
                    "ways": [],
                }
                blocks.append(block)
                current[slot] = block
            elif opcode == OP_UNINIT_WSA:
                current.pop(params[0], None)
            elif opcode == OP_WSA_DISPLAY_FRAME:
                # the opcode of the runtime draws the frame of the movie of
                # the slot: the number of the slot is the number of the
                # movie of the animator
                block = current.get(params[0])
                if block is not None:
                    block["frames"].append((params[1] if len(params) > 1 else 0,
                                             "the opcode 0x06"))
            elif opcode == OP_EXEC_OPCODE:
                # the opcode of the game: the first parameter is the number
                # of the opcode of the table of the cinematics
                if not params:
                    continue
                lol_opcode = params[0]
                if tim_name == TIM_INTRO and lol_opcode == LOL_OP_PROCESS_WSA_FRAME:
                    block = current.get(params[1]) if len(params) > 1 else None
                    if block is not None:
                        block["frames"].append((params[2] if len(params) > 2 else 0,
                                                 "the opcode 0x04"))
                elif tim_name == TIM_OUTRO and lol_opcode == LOL_OP_DISPLAY_ANIM_FRAME:
                    block = current.get(params[1]) if len(params) > 1 else None
                    if block is not None:
                        block["frames"].append((params[2] if len(params) > 2 else 0,
                                                 "the opcode 0x0C"))
    return blocks


def load_index(path):
    if not path or not os.path.exists(path):
        return {}, {}
    with open(path, "r", encoding="latin-1") as handle:
        document = json.load(handle)
    return document.get("animations", {}), document.get("palettes", {})


def load_manifest(path):
    """The members of the pack: the number of the frames of every member."""
    members = {}
    if not path or not os.path.exists(path):
        return members
    with open(path, "r", encoding="latin-1") as handle:
        header = handle.readline().rstrip("\n").split("\t")
        index_member = header.index("member")
        index_frame = header.index("frame")
        for line in handle:
            columns = line.rstrip("\n").split("\t")
            if len(columns) <= index_frame:
                continue
            member = columns[index_member]
            members.setdefault(member, []).append(int(columns[index_frame]))
    return members


def load_keys(path):
    keys = {}
    if not path or not os.path.exists(path):
        return keys
    with open(path, "r", encoding="latin-1") as handle:
        handle.readline()
        for line in handle:
            columns = line.rstrip("\n").split("\t")
            if len(columns) >= 2:
                keys[columns[0]] = columns[1]
    return keys


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--tim", default="port/data/tim.json",
                        help="the file of the data of the cinematics")
    parser.add_argument("--index", default="port/data/graphics-index.json",
                        help="the file of the data of the graphics")
    parser.add_argument("--manifest", default="game/graphics/png/manifest.tsv",
                        help="the manifest of the pack of the PNGs")
    parser.add_argument("--keys", default="docs/port/census/palette-keys.tsv",
                        help="the file of the keys of the palettes")
    parser.add_argument("--all", action="store_true",
                        help="the blocks without the background of the full screen too")
    parser.add_argument("--tsv", default="",
                        help="the file of the table (the machine reads it)")
    args = parser.parse_args(argv)

    with open(args.tim, "r", encoding="latin-1") as handle:
        document = json.load(handle)

    animations, palettes = load_index(args.index)
    manifest = load_manifest(args.manifest)
    keys = load_keys(args.keys)

    tims = document.get("tim", {})
    rows = []
    for name in sorted(tims):
        for block in decode(name, tims[name]):
            if not block["cps"] and not args.all:
                continue
            rows.append(block)

    def pack_state(block):
        member = block["wsa"]
        animation = animations.get(member)
        if member in manifest:
            frames = len(manifest[member])
            if animation is None:
                return "in the pack (%d frames), not in the index" % frames
            return "in the pack (%d of %d frames)" % (frames, animation.get("frames", 0))
        if animation is not None:
            return "not in the pack (%d frames in the index)" % animation.get("frames", 0)
        return "not in the pack, not in the index"

    def index_flags(block):
        animation = animations.get(block["wsa"])
        if animation is None:
            return "-"
        flags = animation.get("flags", 0)
        parts = []
        if flags & 1:
            parts.append("a palette")
        if flags & 2:
            parts.append("xor")
        return ",".join(parts) if parts else "-"

    header = ["the TIM", "the slot", "the movie", "the background", "x", "y",
              "the flags", "the frames", "the way of the draw", "the palette of the member",
              "the pack"]

    print("\t".join(header))
    for block in rows:
        frames = block["frames"]
        numbers = ",".join(str(number) for number, _ in frames)
        if len(numbers) > 46:
            numbers = numbers[:43] + "..."
        ways = ",".join(sorted(set(way for _, way in frames)))
        print("\t".join([
            block["tim"],
            str(block["slot"]),
            block["wsa"],
            block["cps"] or "-",
            str(block["x"]),
            str(block["y"]),
            flags_text(block["flags"]),
            "%d: %s" % (len(frames), numbers),
            ways or "-",
            "%s (%s)" % (keys.get(block["wsa"], "-"), index_flags(block)),
            pack_state(block),
        ]))

    with_cps = [block for block in rows if block["cps"]]
    print()
    print("the blocks with the background of the full screen: %d" % len(with_cps))
    print("the blocks without it: %d" % (len(rows) - len(with_cps)))
    print("the members of the cinematics: %d" % len(tims))

    if args.tsv:
        with open(args.tsv, "w", encoding="latin-1") as handle:
            handle.write("\t".join(header) + "\n")
            for block in rows:
                frames = block["frames"]
                numbers = ",".join(str(number) for number, _ in frames)
                ways = ",".join(sorted(set(way for _, way in frames)))
                handle.write("\t".join([
                    block["tim"], str(block["slot"]), block["wsa"],
                    block["cps"] or "-", str(block["x"]), str(block["y"]),
                    flags_text(block["flags"]), "%d: %s" % (len(frames), numbers),
                    ways or "-",
                    "%s (%s)" % (keys.get(block["wsa"], "-"), index_flags(block)),
                    pack_state(block),
                ]) + "\n")
        print("the table is written: %s" % args.tsv)

    return 0


if __name__ == "__main__":
    sys.exit(main())
