#!/usr/bin/env python3
"""The pack of the colours: the movies that are drawn into the page.

A movie that is drawn into the page of the indices gets its deltas XORed
over the page by the runtime (the port, WSAMovie_v1::processFrame): the
page is XORed with the values of the delta of the frame, and the pixels
the program of the frame does not write keep the picture of the page.

The pack of the colours holds the delta of every frame of such a movie:
the colour of a pixel of the picture of the pack is the colour of the
value of the delta, and the runtime finds the value with the palette the
picture was baked with.  The pixels that the program of the frame does not
write are transparent in the picture of the pack, and the runtime keeps
the picture of the page there.

The measure of the wave W10.12: the pack of the colours held the picture
of the page under the movie (the CPS of the same name) with the frames of
the movie, and the runtime drew that picture over the page.  The page
under the movie is not the CPS of the same name: it is the picture that
the movies drawn before it left on the page, and the pack cannot know it.
The measure of the wave W10.13: the runtime lays the delta of the frame
over the page the way of 1994, and the page of the pack and the page of
1994 are the same page.
"""

# The size of the screen of the game: a bitmap of the game (a CPS) fills it.
SCREEN_W = 320
SCREEN_H = 200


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
