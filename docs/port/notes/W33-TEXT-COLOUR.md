# W33-TEXT-COLOUR: the colour of the text in the true colour path

*Target.*  Two defects of the text of the game, reported by the operator on
07.12.2026:

  * the name of an item that is taken in the hand is not printed in the
    window above the portraits of the party;
  * the subtitle of the speech of a character appears after the speech and
    lasts a moment, and it should appear with the beginning of the speech
    and last until the end of it.

*Criterion.*  The census of the text (`LOL_TEXT_CENSUS=1`) writes the
colour of every text that the game prints and the colour that each of the
two palettes of the screen holds for it: the palette of 6 bits (the one
the path of 1994 gives to the host) and the palette of 8 bits (the one the
true colour path composes the frame of the pack with).  The criterion is
red when the two palettes hold a different colour for the text.

## What the wave found

The game prints the text of the dialogue and the messages of the game with
the special colour 192, and it puts the colour of the text into that entry
itself:

  * the text of the dialogue (`TextDisplayer_LoL::printDialogueText2`) is
    printed with the colour 192, and the game puts the colour of the text
    (254, white) into that entry with `Screen_LoL::copyColor`;
  * a message (`TextDisplayer_LoL::printMessage`) is printed with the
    colour 192 as well, and the game puts the colour of the message (the
    colour of its kind: 254, 0xA2, 0x84, 0x97, 0x9F) into that entry with
    the same call.

The entry 192 is special: the text fades out through it
(`LoLEngine::fadeText` fades the colour 192 towards the colour 252, the
colour of the box of the dialogue), and the fade of the text must not
touch the rest of the screen.

`Screen_LoL::copyColor` copied the colour into the palette of 6 bits of
the screen and published the entry to the host, and it did not touch the
palette of 8 bits:

    void Screen_LoL::copyColor(int dstColorIndex, int srcColorIndex) {
        ... memcpy(d, s, 3); ...
        publishPalette(ci, dstColorIndex, 1);
    }

The palette of 8 bits is the palette that the true colour path composes
the frame with (`Screen::composeTrueColour` takes the colour of a pixel of
the page of the indices from `_screenPalette8`).  The path of 1994
(`--no-pack`) gives the page of the indices to the host and the host
paints it with the palette that the game published, so the path of 1994
sees the copied colour.  The true colour path (the path of the pack, the
default of the port) did not.

The colour of the entry 192 in the palette of the scene is black, and the
box of the dialogue is dark brown: the text was black on a dark brown box,
and it was not seen.  The palette of the scene, as the port published it
(the dumps of the palette of the host of a run of the wave):

    entry 192    0, 0, 0        (black)
    entry 252   64, 44, 36     (the box of the dialogue)
    entry 254  255, 255, 255  (the colour of the text)

The text became visible only when another path published the whole
palette again: the fade of the text (`Screen_LoL::fadeColor` calls
`Screen::setScreenPalette`, and that call writes the palette of 8 bits).
That is why the subtitle of the speech appeared when the speech was over
and lasted a moment: the fade of the text begins when the portrait of the
speaker stops its animation (the end of the speech), the palette was
written again, the text took the colour of the entry 192 (white), and the
fade took it to the colour of the box in 60 ticks.

## The fix

`copyColor` writes the entry of the palette of 8 bits as well:

    memcpy(_screenPalette8 + dstColorIndex * 3, ci, 3);

The palette of the scene is not touched: the colours of the scene are the
colours of the figures of the pack, and the colour of the text is not a
colour of the scene.

The audit of the palettes of the whole tree shows that `copyColor` was
the only place that changed the palette of 6 bits of the screen without
the palette of 8 bits: `setScreenPalette` writes both, and `fadeColor`
writes the palette through `setScreenPalette`.

## The measure

The census of the text, the run on the wall clock.  The field of the level
1 opens on the wall clock only (on the virtual clock the run parks in the
dialogue of the level, as the oracle does); the item of the party
inventory is taken in the hand at the iteration 7205108 of the run.

The scenario of the measurement: the title, the menu, the hero, the info of
the hero, the space that stops the speech of the level, and then the clicks
of the nine slots of the party inventory (the slots are at y=180, the
first at x=107, the last at x=275), spread over the iterations 6500000,
7000000, 7500000, 8000000, 8500000 and 9000000, so that one of the clicks
lands in the field however the dialogue of the level runs.

Before the fix (the build with the census and without the fix):

    COPYCOLOR: colour 192 <- 254 palette8 0 0 0
    PAL: the host got 1 colours at 192: FF FF FF 00 C8 02
    TEXTCOLOR: dim 3 colour 192 palette8 0 0 0 palette6 255 255 255

The palette of 6 bits holds white for the entry 192 (the path of 1994 sees
the white), and the palette of 8 bits holds black (the true colour path
composes the frame of the pack with it).  The text of the message is black
on the dark brown box of the window, and it is not seen.

After the fix:

    COPYCOLOR: colour 192 <- 254 palette8 0 0 0
    PAL: the host got 1 colours at 192: FF FF FF 00 C8 02
    TEXTCOLOR: dim 3 colour 192 palette8 255 255 255 palette6 255 255 255

Both palettes hold white for the entry 192 now, and the text of the message
is white from the first frame of the message to the end of it.

The second symptom of the operator is the same defect seen from the other
side: the fade of the text (which begins when the portrait of the speaker
stops its animation, that is when the speech is over) published the whole
palette again before the fix, and the text took the colour of the entry
192 then.  That is why the subtitle of the speech appeared after the
speech and lasted a moment.  Now the text holds its colour from the
beginning of the speech, and the fade takes it to the colour of the box of
the window in 60 ticks, the way the game wants it.

The two paths of the port now colour the text of the dialogue and of the
messages the same way: the path of 1994 (`--no-pack`) and the true colour
path (the pack of the PNGs, the default of the port).

## The gates

* The canonical frame of the port (the frame 8772 of the run of the
  scenario of the level 1) is the same in both paths and it is the same as
  it was before the wave: md5 `47cf613c8a59ed778e763698859b7484` (the pack
  and the path of 1994 give one picture).  The census of the text does not
  change it: the canonical run calls `copyColor` zero times.
* The gate of the pack of the wave W9:

      python3 docs/port/acceptance/check_w9_pack.py \
              game/graphics/png/manifest.tsv game/graphics/png

  ALL PASSED (0 failures).

* The gate of the wave W24 with the interactive path of the game (the
  window of the operator), both modes:

      BUILD=build103 bash tools/check_no_original.sh /opt/lol
      BUILD=build103 bash tools/check_no_original.sh /opt/lol --without-original

  rc=0 in both modes.  The interactive run opened no file of the original
  delivery ("the run opened no file of the original delivery: ok"), and the
  criterion of the wave W24 holds ("the criterion of the wave W24: ok").
