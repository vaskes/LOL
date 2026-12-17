# C016 — The subtitles of the prologue: not shown, and the letters are clipped

Status: the fix is IMPLEMENTED and the subtitles are verified shown — but the
standard 3000-frame gate of the scale of 4 MOVED (md5 `ca121fb6…` instead of
`89aa3d42…`): per the criterion of the card that is a regression, so the fix
is NOT delivered as done; the branch holds the fix and the numbers, and the
architect decides (the gate frame sits inside the text window and the base
gate image encodes the erased-text state — the options are the re-basing of
the gate hash or the rejection).
Branch: `card/C016` — the diagnosis `ec22ffbb`, the fix `5bc9a383`
(base `01874786`, the sha the worktree was cut from; the card names base
`7a11585` — the mismatch is recorded, not resolved).
Date: 2026-12-17 (the second run; the first run delivered the diagnosis).

## What was done

1. The fix of the design of the diagnosis was implemented in `lolcore/`
   (the writer layer stamp in `drawCharArt`, the skip in
   `copyTrueColourCells`, one member in `screen.h`) — commit `5bc9a383`.
2. The sources of the branch were copied to the kit `/tmp/pl/C016/src`
   (symlinks `game`, `port`, `docs/port/scripts` to the kit tree; the kit
   tree itself was not touched), built with
   `make -f lolcore/Makefile BUILD=buildC016 -j16` — rc=0; the pre-fix
   binary of the same sources was kept at `/tmp/pl/C016/lolcore_prefix`.
3. The verification runs of the card (the prologue in the operator's
   configuration, the dumps at 1999 and 2500, the screenshot without text
   at 1500, the scale of 1, the save with the dialogue, the two gates) —
   all the numbers below are measured on the kit, 17.12.2026, 21:00..21:15
   MSK; the images and the dumps stay on the kit (`/tmp/pl/C016/post/`,
   `/tmp/pl/C016/gate/`), the repository gets the numbers only.

## The cause (the diagnosis of the first run, kept)

The text IS drawn (638 glyphs in the 45000-iteration trace, the gate at
`screen.cpp:6514` passes, the font is the pack font), and it was erased
before the frame was composed. Three links, all measured in the first run:

1. `Screen::drawCharArt` (`screen.cpp:6535`) writes the glyph art
   (mask=1, index=240) into the true colour buffers of the pages
   `{_curPage=0, _cinematicPage=8}`, but `Screen::drawChar` (`screen.cpp:6506`)
   writes the glyph into the layer of the indices of `_curPage` (page 0)
   ONLY — the page 8 never holds the glyph in its layer of the indices.
2. `Screen_v2::checkedPageUpdate(8, 4)` (`screen_v2.cpp:481`, called every
   iteration by `LoLEngine::showIntro`, `sequences_lol.cpp:258`) calls
   `Screen::copyTrueColourCells(8, 0, ...)` (`screen.cpp:2657`). The stale
   rule at `screen.cpp:2717` (`stale = (srcMaskValue == 1) && (srcPageValue
   != srcIndexValue)`, the page value taken from the layer of the indices
   of the SOURCE page 8) fires on every text cell of page 8 — page 8 holds
   the scene index there, not 240 — so the copy set `dstMask[0] = 0`: the
   text art of the visible buffer was erased in the same iteration the
   glyph was drawn.
3. The animated scene (`RICH3.WSA`, drawn into page 8 every iteration) also
   REPLACED the true colour cells of page 8 under the text (mask=2), and
   the same copy carried the scene art over the text of page 0.

What the operator saw followed from the two layers that survived: the text
that survived only in the layer of the indices composed through
`palette[page index]` at the size of the CELL (quarter size — «обрезки
букв»), and when the palette of the scene took over entry 240 (measured
(1,0,0) at 2500) the same cells composed dark («не показываются»).

## The fix (implemented, commit `5bc9a383`)

The text of a cinematic is an overlay over the scene: the copy of the page
of the cinematics must not erase it, and the restore of the next
`displayText` must still be able to take it away. The writer layer
(`_tcWriter`) names the author of every cell; the fix uses it:

1. `screen.h`: the member `int _textWriterId = -1;` next to `_tcWriter`.
2. `Screen::drawCharArt`: lazily `_textWriterId = tcWriterId("text", 0)`
   (the registrar at `screen.cpp:1389`), and `writers[cell] =
   _textWriterId` for every cell the glyph writes, in both true colour
   buffers (the writers vector of the page is sized the way `packPicture`
   sizes it).
3. `Screen::copyTrueColourCells`: the `dstWriters` vector is sized the way
   `copyTrueColour` does it (2971..2972), and at the top of the per-cell
   loop (before the pixels memcpy) the cell is skipped when
   `dstMask[d] != 0 && dstWriters[d] == _textWriterId`.

One adjustment against the letter of the plan, measured as necessary: the
skip carries the guard `_textWriterId >= 0` as well. Without it, in a run
without the text of the cinematics (`_textWriterId == -1`) the condition
would match every cell with the writer -1 and a mask != 0 (the cells of
`coverTrueColourRect`, the cells of the geometry path at `screen.cpp:2462`
carry no writer) — the copy of the runs without the cinematic text would
change, against the invariant of the card. With the guard the runs without
the text are byte for byte the same (measured below: the frame at 1500 and
the scale of 1 are identical to the pre-fix binary). The invariants hold by
construction: the levels text (`_textAsArt == false`) never reaches
`drawCharArt`, no cell is stamped, the skip is inert; the restore of the
next `displayText` takes the text away (`copyBlockToPage` +
`copyTrueColour(3, _drawPage2, …)` + `copyTrueColour(3, 0, …)` at
`script_tim.cpp:467..482`; `copyTrueColour` overwrites the writers from
page 3 at `screen.cpp:3035..3036`, `clearTrueColourRect` resets them to -1
at `screen.cpp:2521..2523`).

## The numbers (before / after, the kit, 17.12.2026)

The dump of the true colour layer (`LOL_DUMP_REGION=0,150,320,200`, the
rows 160..199 of the field), the pre-fix vs the post-fix binary:

| measure | pre-fix | post-fix |
|---|---|---|
| dump at 1999, rows 160..199, mask counts | {0: 804, 2: 11996} | {1: 804, 2: 11996} |
| dump at 1999, writers of rows 160..199 | all `-` | `text#0`: 804 |
| dump at 2500, rows 160..199, mask counts | {0: 1651, 2: 11149} | {1: 1651, 2: 11149} |
| dump at 2500, writers of rows 160..199 | all `-` | `text#0`: 1651 |

The same cells, mask 0 -> 1: the 804 cells of the first line at 1999 and
the 1651 cells of the two lines at 2500 are the text art now, and they
compose in the text colour:

| measure | pre-fix | post-fix |
|---|---|---|
| composed rgb of the text cells at 1999 | mask=0, index 240: (97,174,242) on 164 cells, the rest dark | mask=1: (240 -> (97,174,242)) x532, (245 -> (64,113,161)) x148, (244 -> (72,125,178)) x124 = 804 |
| composed rgb of the text cells at 2500 | mask=0, index 240: (1,0,0) x70, (0,0,0) x45, (3,2,0) x18 — dark | mask=1: (240 -> (97,174,242)) x1085, (245 -> (64,113,161)) x284, (244 -> (72,125,178)) x282 = 1651 |

The coverage of the glyphs of the last `displayText` call (the `TEXT:`
lines of the run vs the mask==1 cells of the dump, the boxes 9x18 at the
glyph positions):

| measure | value |
|---|---|
| the last call at 1999 | (2,3): 29 glyphs, all at y=160 (the 46 glyphs at y=188 of the call (1,-1) were restored by it) |
| 1999: mask==1 cells vs the glyph boxes | 804 cells; 0 of the 29 boxes empty (4..54 cells per glyph); 753 of 804 strictly inside the 9x18 boxes, the rest at the edges of the boxes (the offsets -2..+8 of the glyph start — the proportional font) |
| the last call at 2500 | (7,3): 52 glyphs — 31 at y=160 + 21 at y=179 (the 52 of the card) |
| 2500: mask==1 cells vs the glyph boxes | 1651 cells; 0 of the 52 boxes empty (4..59 cells per glyph); 1638 of 1651 inside the boxes |

Correction to the diagnosis: the first run wrote that the dump at 1999 was
taken «right after the last subtitle (call (7,3), 52 glyphs)»; measured
now, the last call at 1999 is (2,3) — 29 glyphs at y=160, one line; the
call (7,3) of the 52 glyphs is the last one at 2500, where the dump shows
both lines (the rows 160..177 and 179..196).

The census of the text band of the screenshots (the band 192..1472 x
688..868 of the 1664x936 frame), pre-fix vs post-fix:

| measure | pre-fix | post-fix |
|---|---|---|
| band at 1999, the text colour (97,174,242) | 2624 px (1.14%) | 8512 px (3.69%) + (64,113,161) x2368 + (72,125,178) x1984 = 12864 px = 804 cells x 16 |
| band at 2500, the text colour | none — (1,0,0) x6636, (0,0,0) x5301 (dark) | (97,174,242) x17360 (7.53%) + (64,113,161) x4544 + (72,125,178) x4512 = 26416 px = 1651 cells x 16 |
| the whole frame at 2500, post vs pre | — | 26416 px differ, the bbox (324,708)-(1331,855) — exactly the text, the rest of the frame is byte for byte the same |

Every text cell composes: the px of the text colour equal the cells x 16
(the 4x4 block of the cell) at both iterations. The open question of the
first run is answered: at 2500 the palette entry 240 of the layer of the
indices is dark ((1,0,0)) — the transition between the pages — but the
cells of the mask=1 compose through the colour of the art, and the text
stays readable ((97,174,242) x17360 in the band).

The invariants of the card, the sha256 of the screenshots, pre vs post:

| run | pre-fix | post-fix | verdict |
|---|---|---|---|
| the frame without text, 1500 (`shot_notext.bmp`, the same shape as the first run: quit 1700, screenshot 1500) | `683c39995cd40eec3015a61ee6961f255cdbfc8cb4c162bb1c7da0d10237acc1` | the same | equal |
| the scale of 1 (the 8 bit path), 2500 | `35eef740a9bbc4c7ea4e596c2f19a1e6dcb6a5db96805d145c2be7a17bad5534` | the same | equal |
| the save with the dialogue, `lol.124`, the load of C024 (no-wide, screenshot 21200, quit 23000) | `4f916a973e132d29d3850d90b8b27863d1c888ca60e3442d873312a5b9f80518` | the same | equal |
| the scale of 4, 2500 (the text is up) | `06b341533c7c4bb5fdabf4797057ccd756f51ee163dec41d9dd6cf51a9bf8708` | `ff50d02b489ad667d0361943d02ea5b054b6a1f1dadea22e3d7873be0e36a3e2` | differs — the text is shown now (the 26416 px above) |

The save with the dialogue: `lol.124` (the save of C024) loads at the
iteration 17004 (the level MINE1); the run draws 1259 glyphs of the atlas,
against 872 of the same run shape without the load (the idle probe at the
title) — the 387 glyphs of the levels text are drawn, and the frame of the
post-fix binary is byte for byte the frame of the pre-fix binary. The save
`lol.101` (the save of C001) does NOT load on the current main: the same
load recipe ends with rc=0 at the title screen (the log of 225 lines, no
load line, no screenshot at 21200; the idle probe shows the screenshot
mechanism works at the title) — recorded as an observation, it is not a
part of this card.

The standard gates of 3000 frames (the recipe of `k_itemsgate.sh`, the kit
tree, `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`):

| gate | expected | measured | verdict |
|---|---|---|---|
| scale 1 (`--quit-frames=3000`) | md5 `ffc1cfd8c20c5fec824c791052b10793` | `ffc1cfd8c20c5fec824c791052b10793` | equal |
| scale 4 (`--content-scale=4 --quit-frames=3000`) | md5 `89aa3d426e201f8a29f529f149022761` | `ca121fb679e3561ef9bf63b4d76b1b53` | MOVED — the regression of the criterion of the card |

The control of the movement: the PRE-fix binary of the same sources on the
same gate gives `89aa3d426e201f8a29f529f149022761` (byte for byte the
expected hash) — the base does not drift, the movement is the fix. The
difference of the post-fix gate frame to the base: 12080 px, the bbox
(480,708)-(1179,779), the colours of the post-fix (0,182,141) x7824,
(0,121,93) x2432, (0,133,101) x1824 — the band of the subtitles. The gate
frame (the frame 3000 of the virtual clock) sits inside the text window of
the prologue (the last glyph of the trace of the first run: the iteration
5751; the frame 3077 was the iteration 5878), so the base gate image
encodes the state where the subtitles are ERASED — the bug of the card —
and any fix that shows the subtitles moves this gate. The two options are
the re-basing of the gate hash on the post-fix frame (the new correct
baseline) or the rejection of the fix; the worker does not take the
decision.

## The commands that reproduce

On the kit (`ssh llmhost1`), from the sandbox:

    cd /workspace/wt-C016
    tar czf - lolcore host tools docs README.md | ssh llmhost1 \
      'rm -rf /tmp/pl/C016/src && mkdir -p /tmp/pl/C016/src && tar xzf - -C /tmp/pl/C016/src \
       && cd /tmp/pl/C016/src && ln -sfn /home/vaskes/loltest/LOL/game game \
       && ln -sfn /home/vaskes/loltest/LOL/port port && rm -rf docs/port/scripts \
       && ln -sfn /home/vaskes/loltest/LOL/docs/port/scripts docs/port/scripts && mkdir -p saves run'
    ssh llmhost1 'cd /tmp/pl/C016/src && make -f lolcore/Makefile BUILD=buildC016 -j16'

(The pre-fix binary for the comparisons: `cp
/tmp/pl/C016/src/buildC016/bin/lolcore /tmp/pl/C016/lolcore_prefix` BEFORE
the rebuild; the driver of the runs: `/tmp/pl/C016/driver.sh`, the dumps:
`/tmp/pl/C016/dumps.sh`, the analysers: `/tmp/pl/C016/analyze_dump.py`,
`band_census.py`, `coverage.py`.)

The dump at the text moment (the post-fix binary):

    cd /tmp/pl/C016/src
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv LOL_TRACE_TEXT=1 \
    LOL_DUMP_REGION=0,150,320,200 \
    ./buildC016/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --saves=/tmp/pl/C016/saves \
      --quit-iterations=2500 --screenshot-iteration=2500 \
      --screenshot=/tmp/pl/C016/post/shot_2500.bmp
    # the dump: /tmp/tcregion.txt -> cp to /tmp/pl/C016/post/tcregion2500.txt

The gates (the recipe of `k_itemsgate.sh`, from the kit tree):

    cd /home/vaskes/loltest/LOL
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
    /tmp/pl/C016/src/buildC016/bin/lolcore --path=. --lang=en --virtual-clock \
      --quit-frames=3000 --screenshot=/tmp/pl/C016/gate/x1.bmp
    ... --content-scale=4 --quit-frames=3000 --screenshot=/tmp/pl/C016/gate/x4.bmp

## The files changed

`lolcore/game/graphics/screen.h` (+9: the member `_textWriterId`),
`lolcore/game/graphics/screen.cpp` (+32: `drawCharArt` the lazy id and the
stamp, `copyTrueColourCells` the sizing of `dstWriters` and the skip). The
commits: `ec22ffbb` (the diagnosis of the first run), `5bc9a383` (the fix).
Nothing else: the game data, `docs/port/scripts/`, `port/data/`, the kit
tree and `build-x4` are untouched.

## The verdict / the finding

The fix is implemented as the diagnosis designed it (one measured
adjustment: the guard `_textWriterId >= 0` in the skip, to keep the runs
without the cinematic text byte for byte the same) and the subtitles are
shown: the cells of the text keep the mask=1 and the writer `text#0`
(804 cells at 1999, 1651 at 2500 — every glyph of the last call covered),
they compose in the text colour ((97,174,242) and the two shades, the
12864 and the 26416 px of the band), the frames without the text, the
scale of 1 and the levels text are byte for byte the frames of the pre-fix
binary. But the standard gate of the 3000 frames of the scale of 4 moved
(`ca121fb6…` instead of `89aa3d42…`, the pre-fix control reproduces
`89aa3d42…`): the gate frame sits inside the text window, and the base
image holds the erased-text state. Per the criterion of the card the fix
is NOT delivered as done; the branch `card/C016` holds the fix and the
numbers for the decision of the architect (the re-basing of the gate or
the rejection). The push: the branch was pushed to gitea
(`http://192.168.10.6:3000/vaskes/LOL.git`, `ec22ffbb..cbcc21fa`); the
push to GitHub from the sandbox was refused (no credentials there —
`could not read Username for 'https://github.com'`), so gitea only.

## Open questions and next steps

- The gate of the 3000 frames of the scale of 4: the hash `89aa3d42…`
  encodes the erased-text frame. The re-basing on the post-fix frame
  (`ca121fb6…`, the 12080 px of the band of the subtitles) or the
  rejection of the fix — the decision of the architect. The gate of the
  scale of 1 (`ffc1cfd8…`) does not move.
- The correction of the diagnosis: the last call at 1999 is (2,3) — 29
  glyphs, one line; the call (7,3) of the 52 glyphs is on the screen at
  2500 (the acceptance of the card names the 52 glyphs — they are measured
  at 2500: 0 of the 52 boxes empty).
- The save `lol.101` does not load on the current main (the load recipe
  ends with rc=0 at the title, no load line in the log of 225 lines) — the
  observation for the architect (the save of C001; the levels text test
  was made on `lol.124`).
- The base of the card: the card names `7a11585`, the worktree was cut
  from `01874786` (the `origin/main` of 17.12) — recorded in the first
  run, unchanged.