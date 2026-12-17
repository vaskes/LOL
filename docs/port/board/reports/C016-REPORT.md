# C016 — The subtitles of the prologue: not shown, and the letters are clipped

Status: diagnosis delivered, the fix is designed and NOT implemented (the
budget of the worker session ended before the patch; everything below is
measured on the kit, the fix is a plan with the call sites named).
Branch: `card/C016` (base `01874786`, the sha the worktree was cut from;
the card names base `7a11585` — the mismatch is recorded, not resolved).
Date: 2026-12-17.

## What was done

1. The worktree `/workspace/wt-C016` was cut from `origin/main`
   (`01874786`), the sources were copied to the kit `/tmp/pl/C016/src`
   (symlinks `game`, `port`, `docs/port/scripts` to the kit tree; the kit
   tree itself was not touched), built with
   `make -f lolcore/Makefile BUILD=buildC016 -j16` — rc=0.
2. The prologue was run on the kit in the operator's configuration (wide
   frame, `--content-scale=4`, `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`,
   `LOL_TRACE_TEXT=1`, `--trace-input`): 45000 iterations, rc=0.
3. The text moments were found in the trace and the region of the true
   colour layer was dumped at the iteration right after the last subtitle
   was drawn (`LOL_DUMP_REGION=0,150,320,200`, `--quit-iterations=1999`,
   `--screenshot-iteration=1999`) and at iteration 2500.
4. The screenshots were read with a colour census (PIL on the kit, the
   numbers only, no image in the repository).

## The numbers (before any fix)

The trace of the run (45000 iterations, wide, scale 4):

| measure | value |
|---|---|
| `TEXT:` glyph lines (`LOL_TRACE_TEXT`) | 638 |
| iterations with glyphs | 344; 1956..3173; 3686..5751 (25 distinct) |
| glyph rows (y) | 160: 497, 179: 95, 188: 46 |
| `tlol_displayText` calls in the 2500-iteration run | 10 |
| glyph bursts of those calls | (1,-1): 46 at y=188; (2,3): 29 at y=160; (3,3): 32+35 at y=160/179; (4,2): 25; (5,2): 25; (6,3): 31+18; (7,3): 31+21; the calls (0,-1), (0,2), (0,3): 0 glyphs (the restore only) |
| last glyph drawn | iteration 1998 (glyph 33 at 238,179) |

The dump of the true colour layer, region 0,150..320,200, at iteration
1999 — right after the last subtitle (call (7,3), 52 glyphs at y=160 and
y=179) was drawn, before the next `displayText`:

| measure | value |
|---|---|
| cells with mask==1 (the text art) in rows 160..199 | **0** |
| rows 160..177 | ~704 cells mask==0 in the glyph shapes, index==page: 240 (0xF0, the text colour) and 244/245 |
| rows 179..199 (the second text line) | **all 320 cells mask==2, scene art** (indexes 153, 156, 218, 150, 143 — the text is gone) |
| composed colour of the mask0/index240 cells | (97,174,242) on 164 cells — the text colour through the layer of the indices; the rest dark |

The screenshot at iteration 1999 (1664x936), the text band (columns
192..1472, rows 688..868): (97,174,242) on 2624 px — a part of the text
survives, in the layer of the indices, at the size of the cell (quarter
size); the census of the vision pass: the subtitles are not readable as a
whole line.

The dump at iteration 2500 (the same run shape, `--quit-iterations=2500`):

| measure | value |
|---|---|
| mask==0 cells in rows 160..199 | 1651, all with index==page (240: 1085, 245: 284, 244: 282) |
| composed rgb of those cells | (1,0,0) x70, (0,0,0) x45, (3,2,0) x18 — dark: palette entry 240 is dark at this moment |
| screenshot band, top colours | (1,0,0) x6636, (0,0,0) x5301, (6,0,0) x2121 — no text colour |

The scene behind the text is animated: right after the last
`displayText` the log shows `cmd_wsaDisplayFrame` with `RICH3.WSA` frames
cycling (9, 11, 7, 12, 9, 7, 11, ...) — the frames are drawn into page 8
(`_drawPage2 = 8`) every iteration while the text is up.

## The cause (with the call sites)

The text IS drawn (638 glyphs, the gate at `screen.cpp:6514` passes, the
font is the pack font), and it is erased before the frame is composed.
Three links of the chain, all measured above:

1. `Screen::drawCharArt` (`screen.cpp:6535`) writes the glyph art
   (mask=1, index=240) into the true colour buffers of the pages
   `{_curPage=0, _cinematicPage=8}` (the loop at 6552..6578), but
   `Screen::drawChar` (`screen.cpp:6506`) writes the glyph into the layer
   of the indices of `_curPage` (page 0) ONLY. The page 8 never holds the
   glyph in its layer of the indices.
2. The loop of `LoLEngine::showIntro` (`sequences_lol.cpp:258`) calls
   `Screen_v2::checkedPageUpdate(8, 4)` every iteration
   (`screen_v2.cpp:481`). For every changed word it calls
   `Screen::copyTrueColourCells(8, 0, ...)` (`screen.cpp:2657`). The
   stale rule at `screen.cpp:2717`
   (`stale = (srcMaskValue == 1) && (srcPageValue != srcIndexValue)`,
   `srcPageValue` = the layer of the indices of the SOURCE page 8) fires
   on every text cell of page 8 — page 8 holds the scene index there, not
   240 — so the copy sets `dstMask[0] = 0`: the text art of the visible
   buffer is erased in the same iteration the glyph was drawn. This is
   the measured `mask==0, index==page==240` signature of the dump at 1999.
3. The animated scene (`RICH3.WSA`, drawn into page 8 every iteration)
   also REPLACES the true colour cells of page 8 under the text
   (mask=2, the pixels of the scene); the same copy then carries the
   scene art over the text of page 0. This is the measured rows 179..199
   all mask==2 at 1999 — the second line of the subtitle is gone whole.

What the operator sees follows from the two layers that survive:

- the text that survives only in the layer of the indices is composed
  through `palette[page index]` at the size of the CELL (composeTrueColour,
  `screen.cpp:3621..3635` — one colour per 4x4 block): the letters are
  there but quarter size and partial — «обрезки букв»;
- when the palette of the scene takes over entry 240 (the transition
  between the pages; measured (1,0,0) at 2500), the same cells compose
  dark — «не показываются».

The restore block of `displayText` (`script_tim.cpp:467..482`) is NOT the
cause: it runs at the START of the next `displayText` (the empty calls
(0,-1), (0,2), (0,3) confirm it runs and erases), and the dump at 1999
was taken before any next call. The bounds of `drawCharArt`
(`screen.cpp:6571`) are not the cause either: the glyphs at y=160/179/188
are inside the field (188+12 <= 200). The dirty rect is set for the
character (`screen.cpp:6518`, `_curPage == 0`). `_fontIsPack` is true
(FONTCENSUS: 839 out of the atlas of the port, 0 out of the font of
1994). The conditions `_contentScale > 1` and `_textAsArt` hold (the
trace prints from inside `drawCharArt`).

## The fix (designed, NOT implemented — the budget ended)

The text of a cinematic is an overlay over the scene: the copy of the
page of the cinematics must not erase it, and the restore of the next
`displayText` must still be able to take it away. The writer layer
(`_tcWriter`, `screen.h:1974`) already names who wrote every cell; the
minimal fix in `lolcore/` uses it:

1. `screen.h`: a member `int _textWriterId = -1;` next to `_tcWriter`.
2. `Screen::drawCharArt` (`screen.cpp:6535`): lazily
   `_textWriterId = tcWriterId("text", 0)` (the registrar at
   `screen.cpp:1389`), and stamp `writers[cell] = _textWriterId` for
   every cell the glyph writes (both buffers, in the loop at 6564..6577).
3. `Screen::copyTrueColourCells` (`screen.cpp:2657`): at the top of the
   per-cell loop (before the pixels memcpy at 2704), skip the cell when
   `dstMask[d] != 0 && dstWriters[d] == _textWriterId` (size the
   `dstWriters` vector like `copyTrueColour` does at 2971..2972). The
   copy of the page then carries the scene around the text and leaves
   the text of the visible page untouched.

Why the invariants of the card hold by construction:

- the levels text (`_textAsArt == false`): the gate at `screen.cpp:6514`
  fails, `drawCharArt` is never called, no cell is ever stamped, the skip
  in `copyTrueColourCells` is inert (`_textWriterId` stays -1 in a run
  without cinematic text) — the path is byte for byte the same;
- the 8 bit path (`--content-scale=1`): the same gate fails — unchanged;
- the intro frames without text: no `drawCharArt`, no stamp, no skip —
  byte-identical (to be confirmed by the sha256 of the screenshots at
  the iterations without glyphs, e.g. 1500: the pre-fix shot is on the
  kit at `/tmp/pl/C016/shot_notext.bmp`);
- the restore of the next `displayText` still removes the old text:
  `copyBlockToPage` calls `clearTrueColourRect` (`screen.cpp:5905`,
  2521..2523: mask=0, writer=-1) and `copyTrueColour` overwrites the
  writers from page 3 (`screen.cpp:2960..2961`) — the stamp is gone
  before the new line is drawn.

Verification plan for the next worker (the recipe of 10-KIT-RECIPES.md,
the sources of `card/C016` into `/tmp/pl/C016/src`, own BUILD dir):

1. rebuild, run the prologue as above, dump the region at 1999: expect
   the mask==1 cells of rows 160..199 to equal the glyph census (the
   `TEXT:` lines of the last call: 52 glyphs) and the composed colour of
   them to be the text colour;
2. the screenshots at the iterations with the text (344, 1999, 2500) and
   the census of the text-colour pixels in the band;
3. the screenshot at an iteration without text (1500): sha256 equal to
   the pre-fix `/tmp/pl/C016/shot_notext.bmp`;
4. a save with a dialogue (the levels text): the screenshot sha256 equal
   to the pre-fix binary at the same iteration.

## The commands that reproduce

On the kit (`ssh llmhost1`), from the sandbox:

    cd /workspace/wt-C016
    tar czf - lolcore host tools docs README.md | ssh llmhost1 \
      'rm -rf /tmp/pl/C016/src && mkdir -p /tmp/pl/C016/src && tar xzf - -C /tmp/pl/C016/src \
       && cd /tmp/pl/C016/src && ln -sfn /home/vaskes/loltest/LOL/game game \
       && ln -sfn /home/vaskes/loltest/LOL/port port && rm -rf docs/port/scripts \
       && ln -sfn /home/vaskes/loltest/LOL/docs/port/scripts docs/port/scripts && mkdir -p saves run'
    ssh llmhost1 'cd /tmp/pl/C016/src && make -f lolcore/Makefile BUILD=buildC016 -j16'

The run with the trace (the scripts on the kit: `/tmp/pl/C016/run_*.sh`):

    cd /tmp/pl/C016/src
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv LOL_TRACE_TEXT=1 \
    ./buildC016/bin/lolcore --path=. --lang=en --virtual-clock --content-scale=4 \
      --saves=/tmp/pl/C016/saves --trace-input --quit-iterations=45000

The dump at the text moment (`LOL_DUMP_REGION=0,150,320,200` writes
`/tmp/tcregion.txt`, 6 bytes per cell: mask, index, page, composed RGB):

    ... --quit-iterations=1999 --screenshot-iteration=1999 \
        --screenshot=/tmp/pl/C016/shot_1999.bmp

Long runs: nohup + poll the `.rc` file (the 300 s limit of the sandbox).

## The files changed

None yet (the diagnosis only). The fix touches, by design:
`lolcore/game/graphics/screen.h` (one member) and
`lolcore/game/graphics/screen.cpp` (`drawCharArt`, `copyTrueColourCells`).

## The verdict / the finding

The subtitles are drawn and erased: the stale rule of
`copyTrueColourCells` (`screen.cpp:2717`) kills the text art on the
visible page because the page of the cinematics never holds the glyph in
its layer of the indices, and the animated scene of the storybook
(`RICH3.WSA`) replaces the text cells of that page with its own art every
iteration. The fix is designed above (the writer layer), it is not
implemented in this session — the budget ended; the next worker starts
from the plan and the verification recipe.

## Open questions

- The palette entry 240 goes dark in the transition between the pages
  (measured (1,0,0) at 2500 while the old text was still up): with the
  fix the text cells keep mask=1 and compose through `palette[240]` —
  whether the transition darkening is visible between the pages (the
  1994 behaviour had the same property through the layer of the indices)
  is to be measured by the census of the next worker.
- The card names base `7a11585`, the worktree was cut from `01874786`
  (the `origin/main` of the fetch of 17.12): the diagnosis was made on
  `01874786`.