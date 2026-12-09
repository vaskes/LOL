#!/usr/bin/env python3
"""The pack of the colours: the movies that are drawn into the page.

A movie that is drawn into the page of the indices gets its deltas XORed
over the page by the runtime (the port, WSAMovie_v1::processFrame): the
picture of a frame is the picture of the page with the deltas XORed over
it, and the picture of the page under the movie is the background of the
full screen (the CPS of the same name).

The pack of the colours bakes the picture of the page under the movie with
the frames of the movie.  The pixels that the program of the frame writes
are the pixels of the frame: they carry the colour of the palette of the
scene, and they are opaque.  The pixels that the program of the frame does
not write keep the picture that was under them: they are transparent in
the picture of the pack, and the draw of the pack keeps what was under
them, and the draw of 1994 keeps the pixels of the page that the deltas
did not touch.

The measure of the wave W10.12: without the picture of the page the frames
of the pack were the differences between the pictures, and the title of the
game came out as a speckle of red, green and blue.
"""

# The size of the screen of the game: a bitmap of the game (a CPS) fills it.
SCREEN_W = 320
SCREEN_H = 200


def underlay_of(member, wsa, blocks, backgrounds):
    """The picture of the page under a movie that is drawn into the page.

    The blocks are the blocks of the cinematics (the tool tim_blocks.py
    reads them) and the backgrounds are the pictures of the CPS members (the
    indices of the page of the background of the full screen).

    The place of the draw is the place of the instruction of the TIM and the
    origin of the frame inside its rectangle (the runtime,
    WSAMovie_v2::displayFrame).
    """
    block = blocks.get(member)
    if not block or not block.get("page"):
        return None
    pixels = backgrounds.get(block.get("cps") or "")
    if pixels is None:
        return None
    x = block["x"]
    y = block["y"]
    if x == -1:
        x = 0
    if y == -1:
        y = 0
    x += wsa.x_add
    y += wsa.y_add
    width = wsa.width
    height = wsa.height
    if x < 0 or y < 0 or x + width > SCREEN_W or y + height > SCREEN_H:
        return None
    out = bytearray(width * height)
    for row in range(height):
        start = (y + row) * SCREEN_W + x
        out[row * width:(row + 1) * width] = pixels[start:start + width]
    return bytes(out)


def used_slots_page(frames, masks):
    """The slots of the palette that the frames of a movie that is drawn
    into the page use: the slots of the pixels that the programs of the
    frames write.

    The deltas of a frame change the page of the frame before it, and not
    the background of the full screen: the pixels that the program of the
    frame does not write keep the picture of the page, and they are
    transparent in the picture of the pack.
    """
    used = set()
    for frame, mask in zip(frames, masks):
        if frame is None:
            continue
        pixels = frame[2]
        for i, written in enumerate(mask):
            if written:
                used.add(pixels[i])
    return used


def frame_rgba_page(pixels, width, height, palette, mask):
    """The RGBA of a frame of a movie that is drawn into the page.

    The picture of the frame is the picture of the page with the deltas of
    the frame XORed over it.  The pixels that the program of the frame
    writes carry the colour of their slot of the palette of the scene, and
    they are opaque.  The pixels that the program does not write keep the
    picture of the page, and they are transparent in the picture of the
    pack: the draw of the pack keeps what is under them, and the draw of
    1994 keeps the pixels of the page that the deltas did not touch.
    """
    rgba = bytearray(width * height * 4)
    for i in range(width * height):
        idx = pixels[i]
        r, g, b = palette[idx] if idx < len(palette) else (255, 0, 255)
        o = i * 4
        rgba[o] = r
        rgba[o + 1] = g
        rgba[o + 2] = b
        if mask[i]:
            rgba[o + 3] = 255
    return bytes(rgba)
