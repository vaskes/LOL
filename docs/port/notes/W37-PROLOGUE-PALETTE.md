# W37: the palette of the game and the colours of the prologue

## What the operator saw

* the logo of Westwood in the intro is drawn hollow, with the colours of
  the rainbow on its border;
* the title of the game and the landscape of the prologue are in the
  colours of the sepia, and not in the colours of the game of 1994;
* the guard of the keep is a black mask: the picture of the guard is
  drawn with the fallback of the pack, and the magenta of the fallback
  is transparent.

## The key of the palette was never published

The picture of a member of the pack is baked with the palette that was
in force when the member was drawn, and the key of that palette is the
name of the picture in the pack.  The key of the palette of the screen
is published at the fade of the port (Screen::fadePalette), and the key
that the game has loaded waits for it (Screen::setPaletteKey).

The fade of the palette of the game is another fade: the opcode of the
TIM that ramps the palette of the screen towards the palette it has
loaded (tlol_setupPaletteFade).  That fade never published the key, so
the key of the palette file that the game had loaded stayed pending, and
the figures of the pack kept the picture that was baked with the palette
that was in force before.

The prologue of the game is drawn with the palette of a file of the game:
the sunrise of the prologue is in black and white at first (BWPAL.PAL)
and in colour afterwards (COLPAL.PAL).  The files are in INTRO2.PAK, the
opcodes of the prologue call them by their name, and the key of the file
was set - but it was never published.  The sunrise was drawn with the
palette of the logo of Westwood, and the logo was drawn with the fallback
of the pack (the palette of BACKGRND.CPS).

The fix: the fade of the palette of the game is the mix of the frame of
the start of the fade with the frame of the end of it (the way the port
fades the frame in the true colour path), and the key of the palette
that the game has loaded is published at the start of the fade
(Screen::startPaletteFadeOfGame, Screen::stepPaletteFadeOfGame).

## The fallback of the pack came before the palette of the member

The lookup of the pack (Pack::find) answered with the fallback of the
member (the picture that was baked with the palette of the game) when
the member had no picture under the key that was asked for.  The caller
(Screen::findPackFigure) looks for the picture of the member under the
palette of the member before the fallback of the member, but it never
got there: the fallback of the member came first.

The fix: the lookup answers with the picture under the key that is named
and with nothing else, and the caller decides what the member is served
with.  A member that is drawn under a palette that the pack does not
know is served with the picture of the member under the palette of the
member, and not with the fallback of the pack.

## The census of the prologue

The census of the draws of the prologue gives the keys of the palettes
of the prologue: the palette files of the game (BWPAL.PAL, COLPAL.PAL,
BLUEPAL.PAL, TENTPAL.PAL), the palette of a member that carries one
(own:SUNRISE.CPS) and the palette of the screen (boot).  The census of
the keep is the same as it was: the keys of the keep did not change.

The pack is baked again with the two censuses: 287 pairs of the member
and the key, 30 members.

## The acceptance

* the logo of Westwood is blue with the orange border, as it is in the
  game of 1994;
* the sunrise of the prologue is in black and white at first and in
  colour afterwards, as it is in the game of 1994;
* the guard of the keep is in his colours, and not a black mask.
