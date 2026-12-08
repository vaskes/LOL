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

## Every buffer of the pages holds its own copy of the figures

The pages of the screen share their buffers (the page 0 and the page 1
are the same buffer, the page 2 and the page 3 are the buffer 2, and so
on), and every buffer holds its own copy of the figures of the pack: the
copy of a page is a copy of the figures too.

The recolouring of the screen after the change of the key of the palette
touched the buffer of the first page only.  The other buffers kept the
colours of the key that was in force before, and the copy of a page that
was made after the change of the key brought the old colours back to the
screen: the sunrise of the prologue was drawn with the palette of the
logo of Westwood (202, 153, 105) instead of the palette of the sunrise
(109, 93, 145).

The fix: the recolouring of the screen brings the colours of every buffer
of the pages back to the pictures of the key that is in force
(Screen::recolourBuffer).  The trace of the publication of the key shows
the four buffers of the prologue with the same colour at once now.

## The table of the colours of the primitives follows the key

The primitives of the game (the text of the dialogue, the copyright of
the title screen) are not figures of the pack: they are drawn with the
colours of the table of the colours of the game, and the table was baked
with the key of one run of the game (the key of the level).  The colours
of the text of the title screen were the colours of the palette of the
level: the copyright of the title screen was drawn with the colours of
the rainbow.

The fix: the pack builder bakes the table of every key of the palette
(the colours_by_key of the table of the colours of the game), and the
runtime takes the table of the key that is in force
(Screen::setColourTableForKey).  The tables of the 245 keys of the game
are in the table of the colours of the game now.

## The pack of the PNGs: the members with the same picture share one file

The builder writes one file for one picture: two members whose picture is
the same under a key share the file of the first of them, and the
manifest of the pack names the file of the first one for both.  The
picture is the same, so the screen is the same; the path of the manifest
is the path of the neighbour.  The members whose picture under the black
palette is the black picture of the whole screen are the members of the
picture of the black palette: the file CPS/BACKGRND.CPS/boot/frame_000.png
is the picture of every member of the pack under the black palette.

## The census of the prologue

The census of the draws of the prologue gives the keys of the palettes
of the prologue: the palette files of the game (BWPAL.PAL, COLPAL.PAL,
BLUEPAL.PAL, TENTPAL.PAL), the palette of a member that carries one
(own:SUNRISE.CPS) and the palette of the screen (boot).  The census of
the keep is the same as it was: the keys of the keep did not change.

The pack is baked again with the two censuses: 287 pairs of the member
and the key, 30 members.

## The measurements

The two paths of the port are measured against each other with the
virtual clock: the same number of frames of the game is the same moment
of the game in the two paths.  The screenshot of the host is the frame
of the true colour path as it is, and the frame of the 8 bit path with
the palette of the screen.

* frame 100 (the logo of Virgin): the two frames are the same, the
  difference is 0;
* the frames 400 to 1100 (the title screen and the landscape): the
  difference is 28 to 123 (the colours of the primitives and the small
  shift of the colours of the fade);
* the frames 1300 and 1400 (the sunrise and the bridge): the two paths
  show the same picture: the sky of the sunrise is white with the rays
  of the sun, the bridge is in the colours of the game.

The landscape of the prologue of the true colour path is the picture of
the pack that was baked with the palette of the sunrise
(CPS/SUNRISE.CPS/COLPAL.PAL/frame_000.png), and it is the same picture
as the landscape of ScummVM 2026.1.0.

## The acceptance

* the logo of Westwood is blue with the orange border, as it is in the
  game of 1994;
* the sunrise of the prologue is in black and white at first and in
  colour afterwards, as it is in the game of 1994;
* the guard of the keep is in his colours, and not a black mask.

## What is still open

* The logo of the title screen of the prologue ("LANDS of LORE / THE
  THRONE OF CHAOS") is the animation SUNRISE.WSA, and the picture of
  it is drawn with the colours of the rainbow in the two paths of the
  port: the palette of the title screen is never published while the
  logo is played.  The keys of the palette of the prologue are, in
  order: own:VIRGIN.CPS, boot, own:WESTWOOD.CPS, BWPAL.PAL, COLPAL.PAL,
  boot, own:BRIDGE.CPS, boot - the key of the title screen
  (own:TITLE.CPS) is never among them.  The fix belongs to the order of
  the publication of the keys of the prologue, and not to the pack.
* The frame of the screen of the true colour path is composed of the
  buffer of the first page, and the composition of the page that the
  engine copies into it carries the figures with it; the copy of the
  page is made before the publication of the key of the palette, so the
  page that is on the screen keeps the picture of the old key until the
  next copy of the page.

The wave W38: the delta of a frame of a WSA is the difference between the
picture of the frame and the picture that was under the frame.  The port
wrote the delta over the page as it was, so the logo of the prologue came
out grey with purple specks instead of gold.  The proof: the delta of
the first frame of SUNRISE.WSA, XORed over the landscape of SUNRISE.CPS,
gives the logo of the original game (the difference from the reference of
ScummVM 2026.1.0 is 13.8 per channel over the pixels of the logo, against
69.2 for the delta written as it is).
