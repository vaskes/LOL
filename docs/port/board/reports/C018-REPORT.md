# C018 — the report

Status: delivered (the second run: the symptom REPRODUCES — the cause is the viewport
scope of the panel (9x9 around the party) vs the atlas (the whole seen map); the fix is
a design decision, the options are presented, no change in lolcore)
Branch: card/C018b (the second run, base gitea main 70ad99e80); the first run: card/C018,
commit 82f2a3c8. The push to GitHub is refused in the sandbox (no credentials) — the
branch is pushed to the gitea http://192.168.10.6:3000/vaskes/LOL.git
Date: 2026-12-17 (both runs)

## The second run — the dynamic object (the card reopened by the clarification of 17.12)

### The clarification (the operator, 17.12)

«объекты на карте (ямы или порталы или стены) могут быть динамическими (т.е. появлятся
или исчезать от нажатий кнопок, панелей на полу и т.п.). И вот эти самые динамические
объекты в атласе показываются. а на миникарте нет. т.е. миникарта не обновляется.»

The first run measured the static scenario (lol.114, the portal mark on both pages). The
dynamic case was the card: a map object that appears or disappears at runtime must be on
the panel minimap (the frame overlay) like on the atlas page.

### The reproduction (the kit, /tmp/pl/C018b)

The sources of the branch (gitea main 70ad99e80) in /tmp/pl/C018b/src, the clean build
build-c18b and the diagnostic build build-c18b-diag (the hooks and the prints gated by
LOL_C018B_HOOK / LOL_C018B_DIAG, scratch, NOT committed); the symlinks game, port,
docs/port/scripts to the kit tree; the save lol.114 copied to lol.000; the flags
`--path=. --lang=en --virtual-clock --content-scale=4 --saves=/tmp/pl/C018b
--input=in-diag.txt --quit-iterations=45000 --screenshot-iteration=43000`,
LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv.

The real trigger found in the LEVEL15 scripts: `level15_inf_f260` (LEVEL15.INF.lua:2049,
the mask of the trigger 0x0040) calls `olol_updateBlockAnimations(229, 2, 45, 1)` →
`setWallType(229, 2, walls[2] == 45 ? 1 : 45)`; the button/floor-plate toggles of block
399 are `setWallType(399, -1, 60) <-> 72` (LEVEL15.INF.lua lines 382/436/454/512/530/588;
the same for 517/536/879). Wiring the real button input was too costly (the trigger place
would need the LEVEL15.WLL decode), so the scratch hook performs the SAME engine call the
script makes at a chosen iteration, the party standing in the field (block 53) and the
panel visible — the fallback the card allows.

The hook events (the engine state printed at each):

| iter | event | the engine call (the script's) | the state before -> after |
|------|-------|--------------------------------|---------------------------|
| 37050 | R0 | (the seen rings — updateAutoMap does flags \|= 7) | the rings of 229 and 399: 10 blocks flags \|= 7 |
| 37500 | R1 | setWallType(229, 2, 45) — the first press of f260 | b229 walls[2]: 55 (am 255) -> 45 (am 14, the brown mark) |
| 37650 | R1b | setWallType(399, -1, 60) — the button toggle | b399 walls: [72,72,72,72] (am 255, 0xC0 — hidden) -> [60,60,60,60] (am 63 — the block appears) |
| 38100 | R2a | setWallType(52, -1, 60) — the portal disappears | b52 walls [44,44,44,44] flags 39 -> [60,60,60,60] flags 7 |
| 38700 | R2b | setWallType(52, -1, 44) — the portal comes back | b52 walls [60...] flags 7 -> [44,44,44,44] flags 39 |

The base state measured at the hook time: b229 walls=[54,55,55,53] flags=7 (walls[2]=55,
automap 255); b261 flags=7 walls=[0,0,0,0] (automap 63); b399 walls=[72,72,72,72]
(automap 255 — the block is hidden from the map by the 0xC0 rule); b52 walls=[44,44,44,44]
flags=39 (the portal, automap 17). R0 is a disclosed intervention: it makes the blocks of
the two toggle sites seen (flags |= 7, exactly what updateAutoMap does when the party
visits a block) so that both maps have the right to draw them.

### The numbers

**The rebuild mechanism (the hash / the early return) — NOT the cause.** The hash is
stable while the party stands still (iter 37044/37047: hash 53C39CA8, early=1 — the early
return fires, no rebuild). Every dynamic change changes the hash and the early return does
NOT fire on the changed iteration (the overlay rebuilds): 37050 hash 0B319CA8 early=0 (R0),
37500 D7B39CA8 early=0 (R1), 37650 CA00A3BC early=0 (R1b), 38100 48FA71AC early=0 (R2a),
38700 CA00A3BC early=0 (R2b). The hash component diff prints exactly one changed block per
event: 37500 blocks=1 first=229 old=00300337 new=002A0337; 37650 blocks=1 first=399
old=004F0048 new=003B003C; 38100/38700 blocks=1 first=52. The hash covers the flags and
the 4 walls of all 1024 blocks — every dynamic change (walls or flags) is seen by it.

**The panel picture (the overlay canvas dumps, 1664x800, the pixel census +-40/12).**

| dump | md5 | the map window | the legend rows |
|------|-----|----------------|-----------------|
| before (37200, after R0, before R1/R1b) | 20dde8bb8d4b90a3975a50f3bc75dbfc | purple 192, floor 2800, wallstrip 816, paper 66304 | ink 6656, purple 192 |
| after-r1 (37800, after R1+R1b) | 20dde8bb8d4b90a3975a50f3bc75dbfc | IDENTICAL to before | IDENTICAL to before |
| after-r2a (38400, the portal disappears) | 783b15f2de9be2e442a27e59f017e71b | purple 192 -> 0, floor 2800 -> 2976, wallstrip 816 -> 832 | ink 6656 -> 4640 (the row removed), purple 192 -> 0 |
| after-r2b (39000, the portal comes back) | 20dde8bb8d4b90a3975a50f3bc75dbfc | IDENTICAL to before (the portal restored exactly) | IDENTICAL to before |

The dynamic changes OUTSIDE the window (R1: the mark of 229 at block 261; R1b: the block
399 appears) left the panel picture BYTE-IDENTICAL (the same md5). The change INSIDE the
window (R2a/R2b: the portal of block 52, next to the party) updated the panel correctly
(the mark and its legend row disappeared and came back).

**The viewport (why the panel did not change).** The VIEWPORT print (all four dumps):
anyBlock=1 col0=4 col1=23 row0=1 row1=13 startCol=15 startRow=1 mapFit=0 pc=21 pr=1. The
window is the 9x9 blocks cols 15..23 rows 1..9 (around the party (21,1), clamped to the
seen span cols 4..23 rows 1..13 — the span is wider than 9x9, so mapFit=0 and the window
mode is on). The changed blocks: 261 (col 5, row 8) — col 5 < 15, OUTSIDE (west); 399
(col 15, row 12) — row 12 > 9, OUTSIDE (south); 229 (col 5, row 7) — OUTSIDE; 52
(col 20, row 1) — INSIDE (the portal update is visible, as the dumps show).

**The atlas page (it shows the dynamic blocks).** The ATLASBLK print (the atlas block
loop, iter 41511): bl=261 drawn at page cell (54,106) — its direction-0 wall is
b229.walls[2]=45 (automap 14) → the brown mark of AUTOBUT 67..70; bl=399 drawn at (124,130)
with walls=[60,60,60,60] (the block APPEARED — before the change its walls 72 gave automap
255, the 0xC0 rule skips it). The atlas block loop (lol.cpp:5292..5339) draws EVERY seen
block (from mapGetStartPosX to 1024) — no window. The left-half diff against the first
run's atlas shot: 8827 sampled px (step 2), bbox (208,152)-(1206,634), the top diff
colours (97,56,36) x1316 (the wall-45 mark colour) and (174,121,60) x720 (the floor) —
confounded by the map re-centring (R0 widened the seen span, _automapTopLeftX/Y moved the
whole map). The atlas purple: 2176 px in both runs (the portal unchanged at the end).

**The static scenario (unchanged) and the gates.** The clean build (no hooks), the first
run's input: the panel map window purple 768 px (bbox (1394,268)-(1433,307)) + the legend
192 px — the first run's numbers reproduce. (The 192 in the dynamic dumps vs the 768 here
is the mapFit scale: the original seen span of lol.114 fits 9x9 → the map is scaled to
fill the plaque (the mark x2 → 4x the pixels); the R0 ring widened the span to 20x13 →
the window mode, 1:1 cells.) The frame sha256 f1175a32f7e47aeb51aace6dec7942e4fd4a6bef6d49ffe2e02a709f33efb6f7
equals the kit build-x4 frame (the same scenario) — the branch clean build == the kit
binary. The clean-build atlas page vs the first run's shot-diag: purple 2176 == 2176, the
left-half census identical, the sampled diff 44 px — one 19x19 region (445,448)-(463,466),
all (145,0,0) — the party cursor phase (the capture iteration differs). The atlas page
equals main. The gates of 3000 frames (the clean build): scale 1 md5
ffc1cfd8c20c5fec824c791052b10793 — equal; scale 4 md5 ca121fb679e3561ef9bf63b4d76b1b53 —
equal (the W42.86 re-based baseline). Neither gate moved.

**The first run's observation is resolved.** The first run reported «the overlay hash
changed on EVERY call while the party stood still» — its diagnostic printed unconditionally
before the early-return check (the cap of 60 lines), so 60 lines = 60 calls, not 60
rebuilds. Measured here: the hash is stable while the party stands still, the early return
fires, the overlay rebuilds ONLY on a real state change (4 rebuilds = the 4 hook events).
The overlay cache works; there is no per-iteration rebuild.

### The cause

The panel minimap draws only the 9x9 block window around the party (lol.cpp:5990..6022 —
startCol/startRow clamped to the seen span); the atlas page draws the whole seen map
(lol.cpp:5292..5339). A dynamic change (setWallType / updateBlockAnimations / setDoorState)
is ALWAYS seen by the panel hash (the flags and the walls of the 1024 blocks are hashed)
and the overlay rebuilds on the changed iteration — but when the changed block is outside
the 9x9 window the rebuilt picture is identical (the block is not drawn). The operator's
dynamic object outside the window: on the atlas (the whole seen map), NOT on the minimap
(the 9x9 window) — «миникарта не обновляется» from the operator's side. It is not a stale
cache, not the hash, not the legend, not the formulas: the block skip rules (flags & 7,
the 0xC0 walls), the wall indexing (b0/b1/b2/b3, w02/w13/w20/w31) and the mark formula
(11 + (l << 2) + direction) are the same in both loops (drawMapShape vs drawMapShapeP —
the same picture from _automapShapes vs the pack AUTOBUT.SHP).

### The fix — no change in lolcore; the options for the architect

The card: «if the viewport is the cause, report the options and do NOT redesign silently».
The viewport IS the cause (the numbers above), so no code change ships. The options:

1. Scale the whole seen map into the plaque window (the atlas behaviour). The plaque is
   71x62 cells; a seen span of 32x32 blocks is 224x192 cells at 7x6 per block → the scale
   ~0.3 — the 13x12 px marks become ~4x4 px, unreadable. The test's seen span was already
   20x13 (scale ~0.5). The mapFit path scales a <=9x9 span to fill; extending it beyond 9x9
   trades readability for scope.
2. Keep the 9x9 window and add an off-window indicator (a dot/arrow at the window edge for
   each dynamic mark outside it) — a new visual element, a design decision.
3. Keep the 9x9 window (the current behaviour) and document it: the minimap is the window
   around the party, the atlas is the whole seen map; the expectation «the minimap shows
   everything the atlas shows» conflicts with the panel design of W42.61.

The arbitration is the operator's/architect's (he is the one who reported it); the numbers
above define the trade-off. The secondary asymmetry (the panel default legend enabled[] is
built only from the walls inside the 9x9 window — includeLegend from drawMapShapeP — while
the atlas default legend comes from the walls of all seen blocks — mapIncludeLegendData
from drawMapPage) is tied to the same scope decision and is NOT fixed here.

### The files changed

- docs/port/board/reports/C018-REPORT.md (this file — the second run section).

No change in lolcore/: the cause is the viewport scope (a design decision); the card
forbids a silent redesign. The game data, docs/port/scripts/, port/data/, the kit tree
and build-x4 are untouched; the hooks and the diagnostic prints stay on the kit
(/tmp/pl/C018b/src-diag), not committed.

### The commit

The report commit on card/C018b (the hash in the git log); the branch is pushed to the
gitea. The GitHub push is refused in the sandbox (no credentials) — as in the first run.

### The verdict

The symptom of the operator's clarification REPRODUCES with numbers: a dynamic object
outside the 9x9 panel window is on the atlas page and NOT on the panel minimap, while the
overlay rebuilds on every change (the hash sees it, the early return does not fire). The
cause is the viewport scope (the panel 9x9 around the party vs the atlas the whole seen
map), not the cache, not the hash, not the legend, not the formulas. The static scenario
(768 + 192), the frame sha (equal to the kit binary), the atlas page (equal to main) and
both gates (ffc1cfd8 / ca121fb6) are unchanged. The fix is a design decision — the three
options above; the worker does not take it.

### The open questions

- The arbitration of the three viewport options (the operator/architect).
- The real button input of f260 was not wired (the scratch hook performs the same engine
  call); a reproduction through the real input would need the trigger place decoded from
  LEVEL15.WLL.
- The harness pitfalls found (for the future cards): the field update() runs every 3 host
  iterations (a hook at an iteration ≡ 1 mod 3 is missed — use a multiple of 3 or a
  one-shot range); the overlay canvas is composited centred in the frame (+68 px — the
  census regions of the frame differ from the canvas by that offset); the early return
  skips the post-rebuild code (a dump needs a forced rebuild).

---

## The first run (the card of 17.12, delivered 82f2a3c8)

## What was done

The card asked to reproduce the report of the operator (17.12): the dynamic portal is on the
atlas page and not on the minimap, to census the level 15 legend entries, the portal's l[5],
the AUTOBUT frame the overlay asks for, to fix lolcore/ and to verify the mark on the minimap.

The census and the reproduction were made on the kit (the save lol.114 copied to
/tmp/pl/C018/lol.000, the wide frame, the pack manifest_x4, the content scale 4). The code of
the card was read: drawMapPage (lol.cpp:5270..5396), updatePanelOverlay and its map builder
(lol.cpp:5839..6312), panelLegendData (lol.cpp:5809), _automapShapes (lol.cpp:5098),
W42.77 section 2, the recipe of 10-KIT-RECIPES.md.

## The numbers

| what | expected (the card) | measured |
|------|----------|----------|
| the level 15 legend entries (level15.xxx) | ? | 1 entry: mark block (15,12)=399, l[5]=8, string 16877, AUTOBUT frame 11+(8<<2)=43 |
| the portal's l[5] and the limit l[5] > 27 | maybe > 27 | l[5]=8, the limit is not the cause |
| the pack holds the AUTOBUT frame 43 | ? | yes: 13x12 cells (52x48 at x4), colour (145,145,170), 320 opaque px |
| the pack holds the AUTOBUT frames of the portal room | ? | yes: frames 79..82 (wall 44, automap 17: 11+(17<<2)+dir), colour (76,0,89), 192 opaque px each; the manifest holds frames 0..121 (244 lines = 122 frames x 2 layers) |
| the block of the level entry (399) in lol.114 | ? | flags=0 (not seen): both the atlas loop (lol.cpp:5360) and the panel loop (lol.cpp:6144) skip the entry — the checks are the same |
| the portal room block 52 in lol.114 | ? | flags=39 (seen), block 53 (the party) flags=7 |
| the default legend entry of the portal | ? | kLoLLegendData record 9: shapeIndex 17, stringId 16912; both paths enable it from the wall shapes (mapIncludeLegendData / includeLegend) |
| the mark on the minimap, the save loaded, the atlas NOT open | absent (the report) | PRESENT: 768 px of (76,0,89)+-40 in the panel map window (cells (348,67)-(358,76)), 192 px in the panel legend rows (cells (332,138)-(336,142)) — shot-noatlas.bmp, iteration 49000 |
| the mark on the minimap with the atlas open | absent (the report) | PRESENT, the same numbers (768/192); the atlas page holds 2176 px of the same colour — shot-diag.bmp, key 77 at 47000, shot at 51000 |

The runs: the kit tree /home/vaskes/loltest/LOL, the binary built from the card base main
(01874786) in /tmp/pl/C018/src (build-c18-before) and the diagnostic build in
/tmp/pl/C018/src-diag (build-c18-diag, the prints gated by LOL_C018_DIAG, outside the
repository); the flags `--path=. --lang=en --virtual-clock --content-scale=4 --saves=/tmp/pl/C018`;
the load recipe of 10-KIT-RECIPES.md with the raw frame coordinates (the script events carry
the raw coordinates: the origin of the frame is taken off only in the X11 window path,
lol_x11_linux.cpp:751); BLOCKCENSUS 5, PACKCENSUS 8505/8536, DIAG: level=15 block=53 atlas=1.

## The finding

On the card base the portal mark is drawn on the panel overlay from the same source as on the
atlas page: the wall shapes of the portal room (block 52, wall 44, automap 17, the AUTOBUT
frames 79..82 of the pack) and the default legend entry shapeIndex 17 (frame 79, the string
16912). The single level entry of level15.xxx (the block 399, the frame 43) is skipped by both
paths in lol.114 — the block is not seen (flags=0) — so it is not the source of the mark of
the operator either.

The symptom of the report does not reproduce in this scenario: the mark is on the minimap with
and without the open atlas. Two readings remain for the architect:

1. the report of the operator comes from an older build (the panel of the atlas is the waves
   W42.56..W42.61; before them the panel did not hold the map at all);
2. the operator stood farther from the portal: the panel shows the 9x9 blocks around the party
   (lol.cpp:5990..6022) and a legend/wall mark outside the viewport is clipped, while the atlas
   page shows the whole seen map — in the scenario of the card the portal block (20,1) is
   next to the party (21,1) and inside the viewport.

Nothing was changed in lolcore/: there is no code difference between the atlas path and the
panel path for this mark (the formulas 11 + (l << 2) and 11 + (l << 2) + direction are the
same in both), and the card asks to report a contradiction instead of fixing it silently.

One observation of the runs, not fixed (outside the card): the overlay hash of
updatePanelOverlay changed on every call while the party stood still (the diagnostic printed
the rebuild line 60 times with the same printed state: level, block, direction, atlas,
visible, backpack) — something in the hashed state (the inventory or the 1024 blocks) changes
every iteration; the overlay is rebuilt every iteration instead of once.

## The commands that reproduce

    # the kit: the save, the sources, the builds, the runs (all under /tmp/pl/C018)
    ssh llmhost1
    cp /home/vaskes/loltest/LOL/saves/lol.114 /tmp/pl/C018/lol.000
    # the census of level15.xxx: game/_iso/DATA/L15.PAK, the table of the members is the list
    # of (name, uint32 offset) after the uint32 count; the entry: 1 entry, (15,12), l5=8
    # the census of the pack: grep AUTOBUT game/graphics/png/manifest_x4.tsv (frames 0..121)
    # the colours: game/graphics/png_x4/SHP/AUTOBUT.SHP/frame_043.png (145,145,170),
    # frame_079.png..frame_082.png (76,0,89)
    cd /home/vaskes/loltest/LOL
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    # the run without the atlas (the mark is on the panel anyway):
    /tmp/pl/C018/src-diag/build-c18-diag/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --saves=/tmp/pl/C018 --input=/tmp/pl/C018/in-noatlas.txt \
      --quit-iterations=50000 --screenshot-iteration=49000 --screenshot=/tmp/pl/C018/shot-noatlas.bmp
    # the pixel census of the panel (the script of the census is in the session log):
    #   purple (76,0,89)+-40: map window 768 px, legend rows 192 px

## The files changed

- docs/port/board/reports/C018-REPORT.md (this file)

No change in lolcore/: the mark of the portal is on the minimap in the scenario of the card
(the numbers above); the cause of the report of the operator is not in the code of the card
base (the readings 1 and 2 above are for the architect).

## The verdict / the finding

The card's hypotheses are closed with numbers: the l[5] > 27 limit is not the cause (l[5]=8),
the pack holds the frames (43 and 79..82), the sources of the shapes of the atlas and of the
minimap are the same formula, and the portal mark is drawn on the panel overlay in the
scenario of lol.114 (768 px on the map of the panel, 192 px in its legend, with and without
the open atlas). The report of the operator does not reproduce on the card base.

## Open questions and next steps

- To ask the operator for the build and the place of the save (the distance from the party to
  the portal block) — the readings 1 and 2 above; or to make a card that scales the viewport
  of the panel to the seen map (the atlas shows the whole seen map, the panel 9x9 blocks).
- The rebuild of the overlay on every iteration (the observation above) — a card of its own.