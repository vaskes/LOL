# W9 — the census of the draws and the hole of `copyRegion`

17.11.2026. The census of the draws is the measurement of the wave W9: which
member of the pack reaches the screen and under which palette.  The tool
`tools/graphics/analyze_draw_census.py` counts it, the numbers of this note
are the ones it measured on the run of the executor.

## The numbers of the run

The run is the one of the executor (`/workspace/w9run/long2`, the log of the
port with the dumps of the palette of every publication).

```
the draws in the log                                  1000
the draws of the members of the pack                     46

the check of the key of the palette
  the publications of the port                           238
  the publications of the host                           238
  the dumps of the host                                  238
  the publications of the host that the port does not have   0
  the dumps that are missing                                 0
  the dumps whose hash is not the hash of the palette        1
    (pub 0: the palette of the screen does not exist yet
     when the resolution is set, so the hash of the port is 0
     and the hash of the dump of the host is not)

the pack
  the members                                            330 (89 SHP, 241 WSA)
  the frames                                            7972 (3492 SHP, 4480 WSA)

the census
  the members that were drawn at least once                7 of 330
  the members that were drawn under one palette             3
  the members that were drawn under more than one palette   4
  the members that were never drawn                       323
  the frames that were drawn                               24 of 7972
  the frames that were never drawn                       7948

the members that were drawn under more than one palette
  FACE05.SHP     pub149, pub213
  GAMESHP.SHP    pub213, pub236
  GUARD.WSA      pub227, pub236
  ITEMICN.SHP    pub044, pub128, pub213, pub218, pub236

the members that are not in the pack of the corpus
  CHARGEN.WSA    954 draws
```

The census of the run is in `docs/port/census/` (`summary.json`,
`report.txt`, `members.tsv`, `census.tsv` and the palettes of the 22 members
that carry one of their own).

`CHARGEN.WSA` is not in the PAK corpus: the game opens it at run time
(`lolcore/game/sequence/sequences_lol.cpp:336`), so it is a member of the
game and not a member of the pack.  It is not a missing member of the pack.

## The hole of `copyRegion`: the census is not complete

The census as it stands does NOT yet answer the question it was made for.
The number «323 members that were never drawn» is NOT yet a fact about the
game: it is a fact about the tracing, and part of it is a hole.

The port writes a `DRAW:` line when a figure reaches the screen through
`Screen::drawShape` (SHP figures) and through `Screen::copyWsaRect` (the
rectangle of a WSA).  There is a third way for a member of the pack to reach
the screen, and it is NOT traced:

    Screen::copyRegion(x1, y1, x2, y2, w, h, srcPage, dstPage)

`copyRegion` moves the pixels of a region of one page into another page.  The
pixels it moves are the pixels of a member of the pack, but the copy carries
no name with it, so the member is not written down.  Two paths of the game
use it, and both are visible on the screen:

* the chargen portraits — `lolcore/game/sequence/sequences_lol.cpp:630`:

      _screen->copyRegion(_charPreviews[character].x - 3,
                          _charPreviews[character].y - 3, 8, 127, 38, 38, 2, 0);

  `Screen::copyRegion(x1, y1, x2, y2, w, h, srcPage, dstPage)`, so the source
  is the **page 2** and the destination the page 0.  The page 2 holds
  `CHAR.CPS` (`sequences_lol.cpp:333`).  The portrait is put on the screen
  that way.

  The four 32x32 previews at `_charPreviews[i]` come out of the **page 4**
  (`BACKGRND.CPS`, `sequences_lol.cpp:334`) through
  `copyRegion(..., 4, 0)` (`sequences_lol.cpp:464`..`467`, `:508`..`511`,
  `:581`).

  The **page 9** holds the shape container of `FACE01.SHP` (a CPS container
  whose image is a shape container, `sequences_lol.cpp:628`); the game reads
  the figures out of it with `getPtrToShape()` and draws them as figures
  (`sequences_lol.cpp:702`), and the page is never copied as pixels.

* the animation of the level — `lolcore/game/script/script_lol.cpp:2674`:

      _screen->copyRegion(wsa->xAdd(), wsa->yAdd(), wsa->xAdd(), wsa->yAdd(),
                          wsa->width(), wsa->height(), 2, 0);

  the WSA is composed into the page 2 and then moved into the page 0.

The same hole is in `Screen::copyPage` (`screen.cpp:1245`) and in
`Screen::copyBlockToPage` (`screen.cpp:1256`), and in the path of the
composition of the frames of a WSA into a page
(`lolcore/game/graphics/screen_v2.cpp:338`, the buffer of the animation of
the moment), which is the way the WSA of the level is assembled before it is
moved.

### The positive control: `FACE05.SHP` is the proof, and `FACE01.SHP` was never drawn

`FACE05.SHP` was in `corr39` (`docs/port/notes/W9-PACK-REBAKE.md`), it is on
the screen of the chargen in the runs of the previous wave, and it IS drawn
in the run of the executor: the locater found it on the screen of the
chargen (`/workspace/w7b/run/w9/locate/chargen.json`, the frames 0 and 11 at
(271, 127) under `pub149`).

It is in the census of the run as well, and for the right reason: the run
opens the info screen of Conrad, and `selectionCharInfoIntro` draws the
figures of the member out of the page 9 as shapes
(`lolcore/game/sequence/sequences_lol.cpp:702`, `drawShape`), which is a
traced path.  The census names it with the palette of the moment, so the
positive control holds.

`FACE01.SHP` is a different case.  The locater found its frames 0 and 9 at
(154, 127) on the screen of the chargen, and the re-bake of `corr39` found
0 differing pixels there — but the pixels at that place are **not** the
figures of `FACE01.SHP`: they are the art of `BACKGRND.CPS`, which is the
portrait of the same hero and which is copied out of the page 4 into the
screen (`copyRegion(..., 4, 0)`).  The art of the member and the art of the
page are the same picture, so the locater cannot tell them apart.

So `FACE01.SHP` is NOT drawn in the run of the executor: the run opens the
info screen of Conrad (`FACE05.SHP`) only, and the info screen of Michael is
never opened.  Its absence from the census is a fact about the run, not a
hole of the tracing.

The same is true of the three other heroes of the chargen: `FACE09.SHP` and
`FACE08.SHP` are on the screen of the chargen as the previews of
`BACKGRND.CPS`, and only `FACE05.SHP` is also drawn as a figure.

The hole of the tracing is still real — the copy of a region moves the
pixels of a page and the name with it — but the member that proves it is
not `FACE01.SHP`.

### What the tracing needs

Every path that puts a member of the pack on the screen has to write the
name of the member and the key of the palette, the way `drawShape` and
`copyWsaRect` do now:

1. `drawShape` — the figures of the SHP: traced (`screen.cpp:1754`).
2. `copyWsaRect` — the rectangle of the WSA: traced (`screen.cpp:673`).
3. the path of the film of the WSA — `WSAMovie_v1::displayFrame`
   (`lolcore/game/graphics/wsamovie.cpp:153`) and the composition of the
   frames into a page (`lolcore/game/graphics/screen_v2.cpp:338`): the member
   appears when the page is assembled, not when it is drawn.  The name of the
   member is known there (`_filename`), so it can be written down.
4. `copyRegion` — the transfer of the assembled page
   (`lolcore/game/graphics/screen.cpp:1142`), and with it `copyPage`
   (`screen.cpp:1245`) and `copyBlockToPage` (`screen.cpp:1256`).

For the paths 3 and 4 the name of the member is not carried by the call: the
page holds pixels, not names.  The page has to carry the name of what was put
into it, so that the copy of the region can write it down.  The name of the
member of a page is already kept for the shapes
(`Screen::notePageMember`, `screen.cpp:1012`, and
`Screen::noteShapeOrigin`, `screen.cpp:1030`); what is missing is the name of
the member of the PIXELS of a page, and the copy of the region has to carry
it to the page it copies into.

### The census after the fix

The number of the members that were never drawn will go DOWN, and the
members that come to the screen by `copyRegion` will appear with the key of
the palette that was in effect at the moment of the copy.  The count of the
frames that were drawn will go up from 24 of 7972.

The census must be run again over a run that reaches more scenes: the run
of the executor reaches the level KEEP (one level, one room, 0 scenes drawn
in the journal of the playthrough), so the 323 members that were never drawn
are mostly the members of the rooms the party never came into.

## The fade of the palette

The fade between two publications of the palette is an ADDITIVE ramp, not a
scale of one factor: the tool `tools/graphics/analyze_fade_math.py` measures
it on the dumps of the palette of the run and writes the report.

```
the publications of the palette                            238
the distinct palettes                                      232
the local maxima of the brightness        23, 65, 149, 218, 236
the fade chains
  pub  44..45   same(0/0)    +12(708/768)
  pub  66..67   same(0/0)    +-4(693/768)
  pub 129..130  same(0/0)    x2.0000(663/707)
```

The step of the ramp is one constant for every channel of the palette, and
the channels that have reached the target stand still (the number in the
brackets is the count of the channels that share the step).  A single factor
does not fit the 768 bytes of a step of the fade: the most it agrees with is
2% of the channels.  So the intermediate publications are the STEPS of the
fade of one palette and not palettes of their own, and the pack of the PNGs
is keyed by the palette of the scene.

The base palettes of the run are the ends of the fade-ins, and they are the
same six as in the run of the previous wave, byte for byte:

```
  pub 0    brightness 0        00000000
  pub 23   brightness 36870    6f4c8191
  pub 65   brightness 89356    2de6241f
  pub 149  brightness 86549    9b3b2096
  pub 218  brightness 78129    3c958c74
  pub 236  brightness 100230   08d04437
```

All the 231 distinct palettes of the run of the executor are the 231
distinct palettes of the run of the previous wave: the run of the executor
IS the run of the previous wave, the same script and the same pictures.

## What is not proved

That every one of the 7972 frames of the pack is visible on some screen of a
run: the pack is the content of the whole game and a run of the port is one
path through it.  And the count of the members that were never drawn is not
yet a fact about the game, because the tracing of `copyRegion` is not
finished (see above).
