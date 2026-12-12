#!/usr/bin/env python3
"""The two kinds of the movies of the game.

A movie of the cinematics is drawn in one of two ways:

  * the movie is drawn over the background of the full screen (the flag
    0x04 of the opcode 0x02 of the TIM): the background is the member
    CPS of the same name, and the frames of the movie are drawn over it.
    Such a movie is a full screen animation, and the pack holds the
    whole frame of the screen: the first frame is the background, and
    the frames after it are the background with the frame of the movie
    over it.  The place of the movie inside the frame is the place of
    the instruction of the TIM plus the x_add and the y_add of the
    member, and the picture of the frame is the picture of the page of
    1994 after the frame was drawn;

  * the movie is drawn over the picture that is already on the page: the
    frames of the movie are the deltas of the page, and the pack holds
    the delta of every frame with the mask of the pixels the program of
    the frame writes.  Such a movie is an animation of its own size, and
    the pack holds it frame by frame.

The module tells the kind of every member of the cinematics and builds
the full screen frames of a movie of the first kind.

The applier of the delta of a frame is the applier of the port
(Screen::wrapped_decodeFrameDeltaPage, lolcore/game/graphics/screen.cpp):
the program of the frame is walked over the picture of the screen, the
column of the program goes over the width of the movie, and the writes
that leave the rectangle of the movie land under it, the way of 1994.
"""

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from tim_blocks import load_blocks  # noqa: E402
from wsa_port import decode_frame4_into  # noqa: E402

# The size of the screen of the game: a bitmap of the game (a CPS) fills it.
SCREEN_W = 320
SCREEN_H = 200

# The kinds of a movie.
KIND_COMPOSITE = 1    # the movie is drawn over the background of a CPS
KIND_PLAIN = 2        # the movie is an animation of its own size


def is_page_member(member, page_of):
    """The page membership of a member -- the one rule of the builder and
    of the gates.

    The scene table says it (the flags of the draw of the script carry
    the page bit), and the history menu says it by name: the engine
    opens every HIST movie with the page bit (open(name, 3, &pal)) and
    XORs the pictures of the pack into the page of the history
    (displayPackDeltas, applyPackDelta), so the builder holds their
    deltas and the gates measure them as deltas.  FIRE.WSA is not a
    member of the history by name: it keeps its base picture.
    """
    if (page_of or {}).get(member):
        return True
    return member.startswith("HIST") and member.endswith(".WSA")


def kinds_of(tim_path, corpus=None):
    """The kind of every member of the cinematics.

    The kind of a member is the kind of the block of its draw: a member
    that is drawn over the background of a CPS is a full screen
    animation, and every other member is an animation of its own size.
    A member that the cinematics draw in two ways would be a problem:
    the measure of the corpus says that no member is such.

    The corpus is the set of the members of the delivery of the game.
    A movie whose background is not in the delivery is not a full screen
    animation: the runtime of 1994 draws the background only when the
    member is there (the movie TIM.WSA is such a movie), and the movie
    is drawn over the picture that is already on the page.
    """
    kinds = {}
    blocks = load_blocks(tim_path)
    for name, block in blocks.items():
        composite = bool(block.get("cps"))
        if composite and corpus is not None and block["cps"] not in corpus:
            composite = False
        kinds[name] = KIND_COMPOSITE if composite else KIND_PLAIN
    return kinds


def place_of(block, x_add, y_add):
    """The place of the movie inside the frame of the screen.

    The place of the instruction of the TIM is the place of the movie
    (the runtime, TIMInterpreter::initAnimStruct: a place of -1 is the
    place 0), and the x_add and the y_add of the member are added to it
    (the runtime, WSAMovie_v2::displayFrame).
    """
    x = block.get("x", 0)
    y = block.get("y", 0)
    if x == -1:
        x = 0
    if y == -1:
        y = 0
    return x + x_add, y + y_add


def _put(canvas, x, y, pitch, pos, values, no_xor):
    """Write the values of a run of the program into the screen.

    The port does not watch the bounds of the rectangle of the movie:
    the program of the frame writes the pixels one after the other, the
    column of the program goes over the width of the movie, and the
    pixels that leave the rectangle land under it.
    """
    if len(values) == 0:
        return
    height, width = canvas.shape
    index = np.arange(pos, pos + len(values), dtype=np.int64)
    rows = index // pitch
    cols = index % pitch
    ys = y + rows
    xs = x + cols
    inside = (ys >= 0) & (ys < height) & (xs >= 0) & (xs < width)
    if not np.any(inside):
        return
    vals = np.asarray(values, dtype=np.uint8)
    if no_xor:
        canvas[ys[inside], xs[inside]] = vals[inside]
    else:
        canvas[ys[inside], xs[inside]] ^= vals[inside]


def apply_delta_screen(canvas, x, y, pitch, delta, no_xor):
    """The delta of a frame laid over the picture of the screen.

    The port, Screen::wrapped_decodeFrameDeltaPage: the program of the
    frame is walked, and the values it holds are written over the
    picture of the screen (or XORed over it).
    """
    sp = 0
    size = len(delta)
    pos = 0
    while sp < size:
        code = int(delta[sp])
        sp += 1
        if code == 0:
            if sp + 2 > size:
                break
            length = int(delta[sp])
            sp += 1
            fill = int(delta[sp])
            sp += 1
            values = np.full(length, fill, dtype=np.uint8)
            _put(canvas, x, y, pitch, pos, values, no_xor)
            pos += length
        elif code & 0x80:
            code -= 0x80
            if code != 0:
                pos += code
            else:
                if sp + 2 > size:
                    break
                subcode = int(delta[sp]) | (int(delta[sp + 1]) << 8)
                sp += 2
                if subcode == 0:
                    break
                if subcode & 0x8000:
                    subcode -= 0x8000
                    if subcode & 0x4000:
                        length = subcode - 0x4000
                        if sp >= size:
                            break
                        fill = int(delta[sp])
                        sp += 1
                        values = np.full(length, fill, dtype=np.uint8)
                        _put(canvas, x, y, pitch, pos, values, no_xor)
                        pos += length
                    else:
                        values = delta[sp:sp + subcode]
                        sp += subcode
                        _put(canvas, x, y, pitch, pos, values, no_xor)
                        pos += len(values)
                else:
                    pos += subcode
        else:
            values = delta[sp:sp + code]
            sp += code
            _put(canvas, x, y, pitch, pos, values, no_xor)
            pos += len(values)
    return pos


def composite_planes(wsa, background, x, y, screen_w=SCREEN_W, screen_h=SCREEN_H):
    """The picture of the screen for every frame of a movie of the first kind.

    The background is the picture of the indices of the CPS of the same
    name, and the frames of the movie are laid over it the way of 1994:
    the base picture of the member is written over the background (or
    XORed over it when the member carries the flag of the XOR), and the
    deltas of the frames after it are XORed over it.

    The list holds one frame more than the member has frames: the last
    entry of the table of the frames of the member is the delta that
    brings the picture of the last frame back to the picture of the
    frame 0, and the runtime of 1994 walks it when the movie loops.
    """
    canvas = np.frombuffer(background, dtype=np.uint8).reshape(screen_h, screen_w).copy()
    frames = []
    delta = np.zeros(wsa.delta_buffer_size, dtype=np.uint8)

    for index in range(wsa.num_frames + 1):
        if index == 0:
            # The frame 0 of the movie is the background alone: the base
            # picture of the member is not a part of the picture of the
            # page of the draw (the runtime of 1994 writes it into the
            # page of the visible screen, and the base picture of the
            # corpus is empty).
            #
            # The base picture is decoded all the same: the port decodes
            # it when the member is opened, and the back references of
            # the program of the frame 1 may point into its bytes.
            if wsa.first_frame:
                decode_frame4_into(wsa.frame_data, delta)
            frames.append(canvas.copy())
            continue
        source = wsa.frame_program(index)

        decode_frame4_into(source, delta)
        apply_delta_screen(canvas, x, y, wsa.width, delta, False)
        frames.append(canvas.copy())

    return frames
