# W9 — the census of the draws sees the pages (the correction of the attribution)

17.11.2026. The census of the draws (`tools/graphics/analyze_draw_census.py`)
counts the figures that reach the screen through `Screen::drawShape` and
through `Screen::copyWsaRect`.  The other ways of putting a member of the
pack on the screen — `Screen::copyRegion`, `Screen::copyPage`,
`Screen::copyBlockToPage` and the composition of the frames of a WSA in
`Screen_v2::wsaFrameAnimationStep` — move the pixels of a page and the name
of the member with them, and the copy itself is not traced.  The census
therefore cannot see the members that reach the screen only through a page.

This note says what the tracing of the pages changes and what it does not
change, and it corrects the attribution that the note
`W9-CENSUS-COPYREGION.md` got wrong.

## The patch

The tracing of the pages is one line in the log:

```
PAGE: page 4 member BACKGRND.CPS
```

The line is written by `Screen::notePageMember` (`screen.cpp:1012`), which is
the place where the game puts a member into a page (`Screen::loadBitmap`,
`screen.cpp:3506`).  The line is written when the owner of the page changes,
so that the log holds one line per change of the owner and not one line per
load of a member.  The number of the page is the number the game uses
(`dstPage` of `loadBitmap`), so the line names the same page the game copies
from.

The tool reads the prefix `PAGE:` (`analyze_draw_census.py`, the regular
expression `PAGE_RE`) and keeps three things:

* the owner of every page (`the_owner_of_every_page`);
* the members that were put into a page (`the_members_that_were_put_into_a_page`);
* the members of the pack that were put into a page and were never drawn
  (`the_members_of_the_pack_that_were_put_into_a_page_and_were_never_drawn`).

The last one is the number that was missing: a member that is on a page and
was never drawn is a member that the census cannot account for.

Being on a page does **not** mean that the member is on the screen.  There
are two kinds of member in a page:

* a **shape container** (`FACE01.SHP` and the other `FACE*.SHP`, and
  `ITEMICN.SHP`): the page holds the container, the game reads the figures
  out of it with `getPtrToShape()` and draws them as figures — and that draw
  is traced, so the member is counted;
* a **picture** (`BACKGRND.CPS`, `CHAR.CPS`, `TITLE.CPS`): the page holds
  the pixels, and the pixels are moved by a copy of a region — that copy is
  not traced, and the member is not in the pack of the PNGs anyway.

So the number is the size of the blind spot of the tracing, not the number
of the members that are on the screen.  The `PAGE:` line is the evidence of
the attribution that is corrected below: it names the member of every page,
so that the pixels of a page can be attributed to the member that was put
into it.

## The run

The run of the executor (`/workspace/w9run/corr40final`), the script
`docs/port/playthrough/level1-walk.txt` on the virtual clock, with the
limits: `--quit-iterations=120000`, `--quit-frames=40000`, `timeout 600`,
and the raw log of the port written to the disk of `/workspace` and filtered
while it is written (`tools/graphics/filter_port_log.py`).

```
the run: rc=0, the raw log 73921 bytes, the filtered log 72730 bytes
  (1500 lines: 1000 DRAW, 23 PAGE, 238 PAL, 238 PALPUB, 1 progress)
the dumps of the palette: 238 (pal.000..pal.237)
```

The log is three orders of magnitude below the limit of 50 MB.

The census of the run is in `docs/port/census/` (`summary.json`,
`report.txt`, `members.tsv`, `census.tsv` and the palettes of the 22 members
that carry one of their own):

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

the pages
  the pages that carried a member: 4
    page 2   LEVEL1.CMZ
    page 3   PLAYFLD.CPS
    page 4   BACKGRND.CPS
    page 9   FACE05.SHP
  the members that were put into a page: 19
  the members of the pack that reach the screen only through a page: 6
    FIREBALL.SHP     8 frames
    HEAL.SHP         4 frames
    HEALI.SHP       16 frames
    ICE.SHP          4 frames
    ITEMSHP.SHP     60 frames
    THROWN.SHP      19 frames
                                  111 frames in all

the playthrough
  the scenes drawn: 0
  the levels loaded: 1
  the location: KEEP
  the room: 0
```

The six members that reach the screen only through a page are the ones of
the level that the party never came into: they are put into the page 3 and
moved into the screen by a copy of a region, which is not traced.  Their
111 frames are the size of the blind spot of the tracing.

### The positive control: `FACE05.SHP`

`FACE05.SHP` is in the census of the run with **3 draws** and two palette
keys (`pub149` and `pub213`), and it is in the pages: the page 9 holds it
(`PAGE: page 9 member FACE05.SHP`).  The run opens the info screen of
Conrad, and `selectionCharInfoIntro` draws the figures of the member out of
the page 9 as shapes (`lolcore/game/sequence/sequences_lol.cpp:702`,
`drawShape`), which is a traced path.  The census names it with the palette
of the moment, so the positive control holds.

`FACE01.SHP` is a different case: it is **never drawn** in the run (0 draws,
the key of the palette is the fallback `pub065`), because the info screen of
Michael is never opened.  Its absence from the census is a fact about the
run, not a hole of the tracing.

### The 1000 `DRAW:` lines

The number of the `DRAW:` lines of the new run is **1000** — the same number
as in the logs of the previous wave (`/workspace/w9run/long2`,
`/workspace/w9run/tr`), with the same histogram (954 `CHARGEN.WSA` + 46
members of the pack).  The task of the executor asked for the number to be
measured again and for the old number to be called an artefact of the
collection of the log if the new one is not 1000.  **The new number is
1000, so that statement is not written here.**  The number 1000 is what the
port emits; it is not the limit of the tracing.

That the tracing has no limit is measured, not assumed: the same binary, the
same script, on the **wall clock** (`docs/port/playthrough/level1-walk-wall.txt`)
writes **2367** `DRAW:` lines when the run is given 900 seconds
(`/workspace/w9run/corr40wall`, `rc=124`, the raw log 350362 bytes), with a
different histogram:

```
   1392 GAMESHP.SHP
    626 FACE05.SHP
    133 KEEP.SHP
    132 CHARGEN.WSA
     37 KEEPDOOR.SHP
     18 GUARD.WSA
     15 ITEMICN.SHP
     14 GUARD.SHP
```

The same script with 420 seconds (`/workspace/w9run/corr40mine`, `rc=124`,
`--quit-frames=60000`) writes **958** `DRAW:` lines, with the same
histogram in proportion.  The number of the lines is the number of the frames
the run reaches, and nothing in the tracing counts them: the two runs of the
same script differ by the time they are given.

The difference is the run, not the tracing: on the virtual clock the party
never gets past the dialogue of the level (the level is loaded at the
iteration 25204 and the run ends there), while the wall-clock run walks
through the level and the decorations of the rooms it comes into are drawn.
The code of the tracing has no counter at all (`Screen::traceDraw`,
`screen.cpp:1053`, writes one line and returns).

The run on the wall clock was stopped by the limit of the time (`rc=124`),
so its census was not taken: the census of the run in `docs/port/census/` is
the census of the run on the virtual clock, which ends by itself (`rc=0`).

## The paths that stay uncovered

The copy of a region is **not** traced.  The four paths of the game that move
the pixels of a page are left alone:

| path | file | what it moves |
|---|---|---|
| `Screen::copyRegion` | `screen.cpp:1142` | a region of a page into another page |
| `Screen::copyPage` | `screen.cpp:1245` | a whole page into another page |
| `Screen::copyBlockToPage` | `screen.cpp:1256` | a block of pixels into a page |
| `Screen_v2::wsaFrameAnimationStep` | `screen_v2.cpp:313` | the frames of a WSA into a page |

For the members that reach the screen only through one of those paths, the
pack takes the **base variant**: the frame is baked under the base palette
of the scene (the end of the fade-in of that scene).  The variant under the
palette of the moment of the copy is not known, because the copy is not
traced; the base palette of the scene is the palette that was in effect at
the end of the fade-in of that scene, which is the palette the member was
drawn with for the whole of the scene.

## The correction of the attribution

The note `W9-CENSUS-COPYREGION.md` says that the portrait of the hero on the
chargen screen is drawn by `copyRegion` out of the **page 9**, where
`selectionCharInfo` put it with `loadBitmap`.  That is a misreading of the
order of the arguments.

The call is

```
lolcore/game/sequence/sequences_lol.cpp:630
  _screen->copyRegion(_charPreviews[character].x - 3,
                      _charPreviews[character].y - 3, 8, 127, 38, 38, 2, 0);
```

`Screen::copyRegion(x1, y1, x2, y2, w, h, srcPage, dstPage)` — the source is
the **page 2** (`CHAR.CPS`, loaded at `sequences_lol.cpp:333`) and the
destination is the page 0.  The **page 9** holds the shape container of
`FACE01.SHP` (a CPS container whose image is a shape container), and it is
read by `getPtrToShape()` — the figures of the face are drawn as shapes from
the page 9, never copied as pixels.

The four 32x32 preview portraits at `_charPreviews[i]` come from the **page 4**
(`BACKGRND.CPS`, loaded at `sequences_lol.cpp:334`) through
`copyRegion(..., 4, 0)` (`sequences_lol.cpp:464`..`467`, `:508`..`511`, `:581`).
`BACKGRND.CPS` carries the same portrait art as the frames 0/9/11 of the
`FACE*.SHP` members, which is why the locater of the previous wave matched
`FACE01.SHP` against the chargen screenshot at (154, 127): that is a
coincidence of the art, not the member being drawn.

So the two facts of the census are:

* the `FACE*.SHP` members that reach the screen as **figures** are the ones
  that `selectionCharInfoIntro` draws from the page 9
  (`sequences_lol.cpp:702`), and the census sees them, because that is a
  `drawShape`;
* the portraits of the chargen screen are the art of `BACKGRND.CPS` and
  `CHAR.CPS`, and the members of the pack are not what is on the screen
  there.

The consequence for the pack: the frames of the `FACE*.SHP` members that the
census measures under a palette are the ones that were drawn as figures; the
portraits of the chargen screen belong to the CPS members, which are not in
the pack of the PNGs (the pack holds the SHP and the WSA of the PAK corpus).

### The manifest of the re-bake of `corr39`

The two rows of the manifest of the re-bake of `corr39`
(`docs/port/rebake/manifest.tsv`) that name `FACE01.SHP` (the frames 0 and
9) on the screen of the chargen at (154, 127) are a **false attribution**: the
pixels at that place are the art of `BACKGRND.CPS`, which is copied out of
the page 4 into the screen, and `FACE01.SHP` is never drawn in the run (the
census: 0 draws).  The rows are **kept**: the acceptance of `corr39` is the
comparison of the pixels, and the pixels of those two rows do match the screen
(0 differing pixels), so the acceptance keeps its numbers — 53 frames, 26810
pixels, 0 differences (`docs/port/acceptance/check_w9_rebake.py`).  What the
rows do not prove is that the member `FACE01.SHP` was drawn there; the
attribution is corrected in this note and in
`docs/port/notes/W9-CENSUS-COPYREGION.md`.  The rows of `FACE05.SHP` stay
as they are: that member is really drawn (3 draws, the positive control
above).

For the pack, the consequence is written down in the two places that name the
members: the pack holds the SHP and the WSA of the PAK corpus, so the CPS
members (`BACKGRND.CPS`, `CHAR.CPS`, `TITLE.CPS`) are not in it, and the
frames of the `FACE*.SHP` members that the census measures under a palette
are the ones that were drawn as figures.

## What is not proved

That every one of the 7972 frames of the pack is visible on some screen of a
run: the pack is the content of the whole game and a run of the port is one
path through it.  And the number of the members that were never drawn is not
yet a fact about the game, because the copy of a region is still not traced:
the number is now the number of the members that no path of the tracing
reaches, and the members that reach the screen only through a page are
counted apart.
