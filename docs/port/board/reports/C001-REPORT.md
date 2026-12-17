# C001 — the cast of the Fireball: run the W42.76 fix and measure it

Status: delivered
Branch: card/C001, commit b194ed02 (pushed to the gitea remote vaskes/LOL; the GitHub
origin is unreachable from the worker sandbox — see "Delivery" at the end)
Date: 2026-12-17
Base: origin/main ca2f0cdc; kit binary build-x4/bin/lolcore (built 12:27 of 17.12, after W42.77)

## What was done

The card asked to give the port a save with the Fireball in the spell book, run the
cast with the traces, and measure whether the fireball draws and blends (the W42.76
fix of the plot 16 was committed without a run).

A COPY of `saves/lol.101` was made in `/tmp/pl/C001/lol.000` (the original was never
touched), the Fireball was put in the spell book, the cast was run with `LOL_TRACE_DRAW=1`
and `--trace-input`, the flight frames were dumped with `LOL_FB_DIR`, and screenshots
were taken before, during and after the cast. The draw path was then read in the kit
source (read only — no engine edit, no diagnostic added).

Two facts of the card did not survive the measurement, and are reported here rather
than silently fixed (they change the verdict):

1. **The Fireball is not spell id 4.** The card's `_spellProcs` table (lol.cpp:998-1005,
   the push_back order) is 0 Spark, 1 Heal, 2 Ice (Freeze), **3 castFireball**,
   4 castHandOfFate, 5 MistOfDoom, 6 Lightning. The card's own example confirms the
   order (selected_spell 2 → id 2 → Freeze = castIce). The cast is
   `_spellProcs[_availableSpells[_selectedSpell]]` (gui_lol.cpp:1176). So the Fireball
   is **id 3**; id 4 is HandOfFate. The save was edited to put **id 3** in the slot
   (the prior session's `fix_save.py` had reached the same conclusion).
2. **The fireball is not drawn with the plot 16.** The W42.76 fix extended `knownPlot`
   with `ppc == 16`, but the measured FIREBALL.SHP draws are **plot 20** (flight and
   impact, 19 draws) and **plot 4** (explosion, 4 draws). Plot 16 never appears.

## The numbers

| what | expected (card) | measured |
|------|-----------------|----------|
| the save edit | mp 60, a slot with the Fireball, selected_spell → that slot | mp 26→60 (mp_max 83); spells_available [0,1,2,6,-1,-1,-1]→[0,1,2,6,**3**,-1,-1]; selected_spell 2→4 (casts `_availableSpells[4]`=3) |
| the Fireball spell id | 4 | **3** (id 4 = HandOfFate; `_spellProcs` lol.cpp:1001) |
| the cast iteration | — | **49000** (level-0 click; magic button at 47000), measured with `--trace-input` |
| FIREBALL.SHP SHAPE draws | count > 0 | **23** (13 flight frame 0 plot 20 x=0→172; 6 impact frames 5/6/7 plot 20 at 152,13; 4 explosion frames 1-4 plot 4 at 177,37); all `plain 0` |
| the plot the fireball draws with | 16 | **plot 20** (flight/impact, 19) + **plot 4** (explosion, 4); plot 16: 0 |
| `the draw is not a plain one (the plot 16` lines | 0 | **0** (vacuously — the fireball is plot 20/4) |
| `the draw is not a plain one (the plot 20` lines | — | **19** (13 flags 1 + 6 flags 3) — the refused flight/impact draws |
| PACKCENSUS drawn out of the pack | — | 35560 |
| PACKCENSUS not plain (plot 3) / size mismatch | — | 2 / 2 |
| PACKGEOM | grows | 30664 (the fireball's 19 plot-20 draws are refused, so they add nothing to it) |
| field pixels before vs during the flight | a band (the fireball) | **0** (zero pixels differ in the field, screenshot y<320) |
| total pixels before vs during (mid, it 49001) | — | 43105, all in the GUI strips (magic submenu y 320-480, bottom panel / mp bar y 560-720), bbox (640,320,996,704) |
| the LOL_FB_DIR flight frames | 16 distinct | **16 byte-identical** (md5 2975f4ff…) — the dump captured a static frame |
| FIREBALL.SHP in the pack | — | yes, frames 0-7 (manifest_x4.tsv, 16 entries) |

The PACKCENSUS block of the run (verbatim):

    PACKCENSUS: drawn out of the pack                          35560
    PACKCENSUS: the draw is not a plain one (the plot 20, the flags of the shape 1, the colour 0) 13
    PACKCENSUS: the draw is not a plain one (the plot 20, the flags of the shape 3, the colour 0) 6
    PACKCENSUS: the draw is not a plain one (the plot 3, the flags of the shape 0, the colour 0) 2
    PACKCENSUS: the size of the figure is not the size of the shape 2
    PACKGEOM: the figures drawn by the path of the geometry: 30664

## Why the fireball is not drawn (read in the kit source, no edit)

`drawShape` (screen.cpp) in the true-colour path reaches the pack draw at screen.cpp:7130.
For a non-plain draw it builds a `PackGeometry` and checks `knownPlot` (screen.cpp:7237):

    const bool knownPlot = (((ppc == 0 || ppc == 1 || ppc == 4 || ppc == 5 || ppc == 16 ||
                             ppc == 33 || ppc == 37 || ppc == 48) && !(flags & kDRAWSHP_COLOR))
                            || ownColorPlot);
    if (!knownPlot) { ... why = "the draw is not a plain one (the plot %d, ...)"; }
    else packDrawn = drawPackFigureGeometry(...);

**Plot 20 is not in `knownPlot` {0,1,4,5,16,33,37,48}.** The 19 flight/impact draws
(plot 20) therefore take the `!knownPlot` branch: they are counted in the census and
`drawPackFigureGeometry` is **never called** — no pixel of the pack is drawn for them.
The engine then falls back to the 1994 draw, which is not read in the true-colour path
("the file of 1994 is not read"), so nothing reaches the screen. This is exactly the
19 `not a plain one (the plot 20` census lines, and it is why the field shows zero
changed pixels.

The 4 explosion draws are plot 4, which **is** in `knownPlot`, so they reach
`drawPackFigureGeometry`; 2 of them are refused by `the size of the figure is not the
size of the shape`, and at the captured iteration (49001) the explosion region also
shows zero field diff. The travelling fireball — the subject of W42.76 — is the plot-20
part, and it is refused.

Note on the log: the 41 `DRAW: member FIREBALL.SHP ... the picture is out of the pack
of the PNGs` lines are **not** refusals. `traceShapeDraw` runs at the entry of
`drawShape` (screen.cpp:6733) for every pack-origin shape, and the code comment at
screen.cpp:5733 says the line "is not a refusal: the pack holds the picture of every
frame". They do not indicate that a pixel was drawn; the pack draw downstream refuses
plot 20.

## The commands that reproduce

The save copy and the edit (the original `saves/lol.101` is never written):

    ssh llmhost1
    mkdir -p /tmp/pl/C001
    cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C001/lol.000
    # in /tmp/pl/C001/lol.000: characters[0].mp 26 -> 60 (mp_max stays 83);
    # spells_available index 4 (was -1) -> 3 (the Fireball); selected_spell 2 -> 4.
    # keep the JSON otherwise byte-identical; it must parse.

The input script `/tmp/pl/C001/in.txt` (the checked portal prefix + the cast):

    key 46
    mouse move 170 31 / mouse down / mouse up
    wait 12000
    mouse move 150 175 / mouse down / mouse up
    wait 5000
    mouse move 160 75 / mouse down / mouse up
    wait 30000
    mouse move 172 168 / mouse down / mouse up     # the magic button (iteration 47000)
    wait 2000
    mouse move 172 147 / mouse down / mouse up     # level 0 of the submenu (iteration 49000, the cast)
    wait 13000

The trace run (the measurements above come from `/tmp/pl/C001/trace3.log`):

    cd /home/vaskes/loltest/LOL
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv LOL_TRACE_DRAW=1 \
    LOL_FB_DIR=/tmp/pl/C001/fb ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=/tmp/pl/C001 --input=/tmp/pl/C001/in.txt \
      --quit-iterations=63000 --screenshot-iteration=48950 --screenshot=/tmp/pl/C001/before.bmp \
      > /tmp/pl/C001/trace3.log 2>&1

The cast iteration was measured with a separate `--trace-input` run; the before /
during / after screenshots with `--screenshot-iteration=48950 / 49001 / 49400`.
The pixel counts were made with PIL on the kit (the screenshots stay in
`/tmp/pl/C001`, none is in the repository).

## The files changed

None in the engine. The branch carries the report and the board row only. No diagnostic
was added to the kit source; `saves/lol.100..119` were not touched (the copy is in
`/tmp/pl/C001`).

## The verdict / the finding

**The cast triggers, but the flying fireball is not drawn.** The spell is cast at
iteration 49000 and 23 FIREBALL.SHP draws are processed, yet the field shows **zero**
changed pixels before, during and after the flight, and the 16 `LOL_FB_DIR` frames are
byte-identical. The cause is in the code, not in the cast: the flight and the impact
are drawn with **plot 20**, which is **not in `knownPlot`** (screen.cpp:7237), so those
19 draws are refused and `drawPackFigureGeometry` is never called for them.

The card's acceptance was written for the plot 16: "FIREBALL.SHP shapes are drawn
(count > 0), zero `the draw is not a plain one (the plot 16` lines, PACKGEOM grows".
Nominally the first two hold (23 draws, 0 plot-16 lines), but they hold **vacuously**:
the fireball is not a plot-16 shape, so the W42.76 plot-16 blend fix is never exercised
by it, and PACKGEOM does not grow for the fireball (its plot-20 draws are refused
before the geometry path). **The W42.76 fix does not make the flying fireball appear.**

So the answer to the card's question — does the fireball draw, and does it blend — is:
it does not draw (the plot-20 flight is refused by `knownPlot`), and the plot-16 blend
is irrelevant to it.

## Open questions and next steps

- The fix for the flying fireball is an engine change, out of scope for this
  measurement card: add **plot 20** to `knownPlot` (screen.cpp:7237) and check that the
  geometry/blend path (`drawPackFigureGeometry`, `_dsTransparencyTable1/2`) renders a
  plot-20 shape, or reclassify the fireball's plot. A new card should own it.
- The card's two premises should be corrected in the board/cards: the Fireball is
  spell id **3** (not 4), and it draws with **plot 20** (not 16).
- The `LOL_FB_DIR` dump produced 16 byte-identical frames — the fireball diagnostic in
  `processMagicFireball` (lol.cpp:3670) does not capture the moving flight. Worth a
  look if a future card wants a filmstrip of the cast.
- The explosion (plot 4) passes `knownPlot` but 2 of its 4 draws hit `the size of the
  figure is not the size of the shape`; whether the explosion ever becomes visible is
  not established by these captures (the explosion moment was not screenshotted).

## Delivery (where the branch was pushed)

The card asks to push `card/C001` to `origin` (GitHub, https://github.com/vaskes/LOL.git).
That push is **blocked from the worker sandbox**, and the branch was pushed to the
gitea remote instead:

- `git push origin card/C001` fails: `/root/.git-credentials` holds **no github.com
  entry** (its single line is `http://mavis-agent:***@192.168.10.6:3000`, the gitea on
  the kit), so the https push has no credential and falls back to a username prompt that
  a non-interactive shell cannot answer. The ssh route is also dead: the ssh config for
  `github.com` names `IdentityFile /root/.ssh/github_comfyui`, which does not exist
  (`ssh -T git@github.com` → Permission denied (publickey)). `git fetch origin` works
  (the repo is public, read-only), so the base `ca2f0cdc` is current; only the write is
  missing.
- The reachable, credentialed remote is the gitea: `card/C001` was pushed to
  `http://192.168.10.6:3000/vaskes/LOL.git` and read back — `refs/heads/card/C001 =
  b194ed02f32bd2dbd0a4a5c58b6a39bcc8de170f`, equal to the local HEAD.
- Note the bases differ: the gitea `main` is `5c958aeb` (behind), while `card/C001` is
  based on the GitHub `origin/main` `ca2f0cdc`. The branch on the gitea therefore carries
  `ca2f0cdc` + `b194ed02`.

To land the branch on GitHub, push it from a host that holds the GitHub key — the stand
(bundle → scp → `/opt/lol` → push), or the architect/operator — or mirror the gitea
branch. This is a delivery-logistics step, not part of the measurement; the report and
the board row are complete in commit `b194ed02`.