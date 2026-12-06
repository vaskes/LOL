# DONE corr40 — the census of the draws sees the pages

The task of the executor is closed in two commits: the first carries the
patch of the tracing and the analysis of it, the second carries the census
that was counted with the patch.

* the task: corr40 (the wave W9, the census of the draws is counted again
  with the tracing of the pages), the executor
* the report of the executor: `docs/port/notes/W9-CENSUS-PAGES.md` (in the
  first commit, the numbers of the second are added to it), the note that is
  corrected by it: `docs/port/notes/W9-CENSUS-COPYREGION.md`
* the tools: `tools/graphics/analyze_draw_census.py` (the census), the
  tracing: `lolcore/game/graphics/screen.cpp` and `screen.h`

## The patch

* `Screen::notePageMember` takes the number of the page and writes one line
  in the log of the port:

  ```
  PAGE: page 4 member BACKGRND.CPS
  ```

  The line is written when the owner of the page changes, so that the log
  holds one line per change of the owner and not one line per load.

* `Screen::loadBitmap` passes the number of the page (`dstPage`) to it.

* `tools/graphics/analyze_draw_census.py` reads the prefix `PAGE:` and keeps
  the owner of every page, the members that were put into a page and the
  members of the pack that were put into a page and were never drawn.

## The numbers

The run of the executor (`/workspace/w9run/corr40final`, the script
`docs/port/playthrough/level1-walk.txt` on the virtual clock, the limits
`--quit-iterations=120000`, `--quit-frames=40000`, `timeout 600`, the log of
the port filtered while it is written): `rc=0`, the raw log 73921 bytes, the
filtered log 72730 bytes of 1500 lines (1000 `DRAW:`, 23 `PAGE:`, 238
`PAL:`, 238 `PALPUB:`), 238 dumps of the palette.

```
the draws in the log                                  1000
the draws of the members of the pack                     46
the publications of the port / of the host             238 / 238
the dumps of the host                                  238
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
```

The census is in `docs/port/census/` (`summary.json`, `report.txt`,
`members.tsv`, `census.tsv` and the palettes of the 22 members that carry
one of their own).  The six members that reach the screen only through a
page are the ones of the level that the party never came into: they are put
into the page 3 and moved into the screen by a copy of a region, which is not
traced.  Their 111 frames are the size of the blind spot of the tracing.

## The positive control

`FACE05.SHP` is in the census with **3 draws** and two palette keys
(`pub149` and `pub213`), and it is in the pages: the page 9 holds it
(`PAGE: page 9 member FACE05.SHP`).  The run opens the info screen of
Conrad, and `selectionCharInfoIntro` draws the figures of the member out of
the page 9 as shapes (`lolcore/game/sequence/sequences_lol.cpp:702`,
`drawShape`), which is a traced path.  The census names it with the palette
of the moment, so the positive control holds.

`FACE01.SHP` is never drawn in the run (0 draws, the key of the palette is
the fallback `pub065`), because the info screen of Michael is never opened.

## The 1000 `DRAW:` lines

The number of the `DRAW:` lines of the new run is **1000** — the same number
as in the logs of the previous wave (`/workspace/w9run/long2`,
`/workspace/w9run/tr`), with the same histogram (954 `CHARGEN.WSA` + 46
members of the pack), and the 1000 `DRAW:` lines of the new run are
**byte for byte the same lines** as the 1000 of `/workspace/w9run/long2`.
The task of the executor asked for the number to be measured again and for
the old number to be called an artefact of the collection of the log if the
new one is not 1000.  **The new number is 1000, so that statement is not
written here.**  The number 1000 is what the port emits on that script; it
is not the limit of the tracing — the same binary on the wall clock writes
2367 lines in 900 seconds (the analysis is in
`docs/port/notes/W9-CENSUS-PAGES.md`).

## The paths that stay uncovered

`Screen::copyRegion`, `Screen::copyPage`, `Screen::copyBlockToPage` and
`Screen_v2::wsaFrameAnimationStep` are **not** touched: they move the pixels
of a page and the copy itself is not traced.  For the members that reach the
screen only through one of them the pack takes the base variant, the frame
is baked under the base palette of the scene.

## The correction of the attribution

The portrait of the hero on the chargen screen comes through `copyRegion`
out of the **page 2** (`CHAR.CPS`) and the four previews out of the **page 4**
(`BACKGRND.CPS`); the **page 9** holds the shape container of `FACE01.SHP`,
which the game reads with `getPtrToShape()` and never copies as pixels.  The
previous note had the page 9 as the source of the portrait; it is corrected
in `docs/port/notes/W9-CENSUS-COPYREGION.md`.

The two rows of the manifest of the re-bake of `corr39` that name
`FACE01.SHP` on the chargen screen are a false attribution and stay in the
manifest: the acceptance of `corr39` is the comparison of the pixels, and
those pixels do match (the acceptance keeps its 53 frames, 26810 pixels,
0 differences).  What they do not prove is that the member was drawn there.

## The state of the task

| step | state |
|---|---|
| the patch of the tracing of the pages | done |
| the build (`make -f lolcore/Makefile all`) | green, rc=0 |
| the run of the port with the limit | done, rc=0, 1000 `DRAW:` |
| the census counted again | done, in `docs/port/census/` |
| the positive control (`FACE05.SHP`) | done, 3 draws, `pub149,pub213` |
| the pack with a variant per palette key | the next wave |
