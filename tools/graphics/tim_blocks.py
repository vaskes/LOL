#!/usr/bin/env python3
"""The animation blocks of the cinematics of the game: the movies that the
TIM members open, the place of their draw and the mode of the draw.

A TIM member holds the instructions of a cinematic: the opcode 0x02 opens
the movie of an animation (the slot of the movie, the name of the file, the
place of the draw, the mode of the draw and the flags) and the opcode 0x06
draws the frames of the movie of a slot.

The data of the cinematics of the port (port/data/tim.json, the tool
tools/build_port_tim.py makes it) holds the chains of the instructions and
the strings of every TIM member.  This module walks the chains and tells
the blocks.

The mode of the draw is the one of the runtime (initAnimStruct of the TIM
interpreter, lolcore/game/script/script_tim.cpp): a movie is decoded
off-screen when the flag 0x10 of the flags of the opcode 0x02 is not set
(or when the movie has the buffer 2 of the offscreen), and it is drawn
into the page of the indices otherwise.

The picture of a frame of a movie that is drawn into the page is the
picture of the page with the deltas of the frame XORed over it (the
runtime, WSAMovie_v1::processFrame): the picture of the page under the
movie (the background of the full screen, the CPS of the same name) is a
part of the picture of the frame, and the pack of the colours has to bake
it (the wave W10.12).
"""

import json
import os

# The opcodes of the TIM that the runtime of the port reads
# (lolcore/game/script/script_tim.cpp).
OP_INIT_WSA = 0x02
OP_UNINIT_WSA = 0x03
OP_WSA_DISPLAY_FRAME = 0x06
OP_EXEC_OPCODE = 0x19

# The bits of the flags of the opcode 0x02 (initAnimStruct of the runtime,
# lolcore/game/script/script_tim.cpp).
FLAG_FADE = 0x02
FLAG_CPS = 0x04
FLAG_PAGE = 0x10

# The bits of the flags that are the mode of the draw of the frame (the
# bits 12 to 15 of the flags: the plot of the copy).
PLOT_SHIFT = 12
PLOT_MASK = 0xF

# The opcodes of the game that draw the frames of a movie (the tables of the
# opcodes, lolcore/game/script/script_lol.cpp).
LOL_OP_PROCESS_WSA_FRAME = 0x04
LOL_OP_DISPLAY_ANIM_FRAME = 0x0C

# The cinematics that the game opens with the table of the opcodes of the
# prologue and of the epilogue (the others are the cinematics of the game).
TIM_INTRO = "LOLINTRO.TIM"
TIM_OUTRO = "LOLFINAL.TIM"


def int16(value):
    """The value of a word of the TIM as the runtime reads it: the place
    of the draw of a movie is a signed word (the runtime, TIMInterpreter::
    cmd_initWSA: the slot of the movie keeps int16 values)."""
    return value - 0x10000 if value >= 0x8000 else value


def is_page_case(flags, offscreen):
    """The movie is drawn into the page of the indices.

    The runtime decodes the movie off-screen when the flag 0x10 of the
    flags of the opcode 0x02 is not set, and it draws it into the page of
    the indices otherwise (the buffer 2 of the offscreen is the offscreen
    again).
    """
    if offscreen == 2:
        return False
    return bool(flags & FLAG_PAGE)


def events(tim_name, tim):
    """The events of the chains of the instructions of one TIM.

    An event is a tuple: the kind of the event ("init" or "draw"), the
    block of the movie of the slot, and the frame that is drawn (the kind
    "init" has no frame).  The blocks are in the order of the game.
    """
    strings = tim.get("strings", [])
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
                    "x": int16(params[2]),
                    "y": int16(params[3]),
                    "offscreen": params[4],
                    "flags": flags,
                    "page": is_page_case(flags, params[4]),
                }
                current[slot] = block
                yield ("init", block, None, None)
            elif opcode == OP_UNINIT_WSA:
                current.pop(params[0], None)
            elif opcode == OP_WSA_DISPLAY_FRAME:
                block = current.get(params[0])
                if block is not None:
                    yield ("draw", block, params[1] if len(params) > 1 else 0,
                           "the opcode 0x06")
            elif opcode == OP_EXEC_OPCODE:
                # The opcode of the game: the first parameter is the number
                # of the opcode of the table of the cinematics.
                if not params:
                    continue
                lol_opcode = params[0]
                if tim_name == TIM_INTRO and lol_opcode == LOL_OP_PROCESS_WSA_FRAME:
                    block = current.get(params[1]) if len(params) > 1 else None
                    if block is not None:
                        yield ("draw", block, params[2] if len(params) > 2 else 0,
                               "the opcode 0x04")
                elif tim_name == TIM_OUTRO and lol_opcode == LOL_OP_DISPLAY_ANIM_FRAME:
                    block = current.get(params[1]) if len(params) > 1 else None
                    if block is not None:
                        yield ("draw", block, params[2] if len(params) > 2 else 0,
                               "the opcode 0x0C")


def blocks_of(tim_name, tim):
    """The blocks of the movies of one TIM: the list of the dictionaries."""
    blocks = []
    for event in events(tim_name, tim):
        if event[0] == "init":
            blocks.append(event[1])
    return blocks


def load_blocks(path):
    """The blocks of the movies of every TIM: the member of the movie and
    the block of its draw.

    The file of the data of the cinematics holds the TIM members by their
    name.  A movie that is opened by many TIM members is told by the
    first of them: the pack of the colours holds one picture of a member,
    and the picture is the one of the draw of the member.
    """
    blocks = {}
    if not path or not os.path.exists(path):
        return blocks
    with open(path, "r", encoding="latin-1") as handle:
        document = json.load(handle)
    for tim_name, tim in document.get("tim", {}).items():
        if not isinstance(tim, dict):
            continue
        for block in blocks_of(tim_name, tim):
            blocks.setdefault(block["wsa"], block)
    return blocks
