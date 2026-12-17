# R007 — the review of C007

Status: review done
Reviewer: the fresh Hermes session of the card R007 (the review seat of the
card: the author seat was QwenFlash@llmhost1)
Date: 2026-12-17 (the kit clock; the runs 15:42-15:50)
Verdict: **passed true** — every acceptance number of the card reproduced on
the kit; two minor findings (a stale docstring in the driver, 1 uncovered
glyph pixel of the right arrow), neither changes an acceptance number.

## What was reviewed

- The delivery branch `card/C007`: on the GitHub origin at **c724aa0a** (the
  report commit; the code commits 45e4311f the tool, be26029e the hook and the
  README), merged to main as **796f5c63** (`merge(card/C007)`).
- The correction commit **d806448e** on origin/main (the operator's correction
  of 17.12: the PARCH map-page buttons are the AUTOBUT.SHP frames 0/1 overlays,
  NOT the whole GAMESHP 74/75 tiles; the 10 PLAYFLD rects stay GAMESHP.SHP).
- The state of main at **9003a09f** (the review base; the worktree
  /workspace/wt-R007 of this card).
- The delivery diff (796f5c63 against its base f4388b01):
  `tools/graphics/edit_ui_cps.py` +171, `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`
  +39/−2, `AssetsImprovementPipelines/SeedVR2/README.md` +14/−2,
  `docs/port/board/reports/C007-REPORT.md` +186. The correction diff
  (d806448e): `tools/graphics/edit_ui_cps.py` +195 lines rewritten (the table
  split UI_RECTS/AUTOBUT_OVERLAYS), `README.md` +33/−14 (the rule paragraph
  rewritten), the C007 report +41 (the section "The correction of 17.12"), the
  note W42.79 +15. Nothing else in either diff: no runtime source, no
  `game/graphics/png` (the factor 1), no BOARD.md, no game data.
- The kit state: `tools/graphics/edit_ui_cps.py` on the kit
  (`/home/vaskes/loltest/LOL`) is byte-identical to origin/main
  (sha256 51db502f…f1f2179f both); `x4_pipeline.py` on the kit is
  byte-identical to origin/main (sha256 5b6e9542…d82252a2f both).

## The findings

**F1 (minor, docs).** The correction d806448e did not touch
`x4_pipeline.py`, so three places still describe the first delivery: the
module docstring (x4_pipeline.py:15-20: "the 12 rects of the controls are
redrawn by the nearest neighbour x4 of the factor 1 sprites of GAMESHP.SHP"),
the hook docstring (x4_pipeline.py:528-539: "the 2 arrow rects of PARCH.CPS,
the table UI_RECTS of the tool … of GAMESHP.SHP") and the call-site comment
(x4_pipeline.py:621-624). After the correction the PARCH buttons are the
AUTOBUT.SHP overlays of the table AUTOBUT_OVERLAYS, not GAMESHP rects, and
there are 10 rects + 2 overlays, not 12 rects. The code is correct (the hook
calls `edit_all`, which handles both tables); the SeedVR2 README paragraph
(README.md:388-410) WAS updated by the correction and matches the code. A doc
fix only; the architect decides (a fix in the same branch or a new card).

**F2 (minor, cosmetic).** The claim "the sprite mask covers the baked arrow
glyph exactly: 0 glyph pixels uncovered" (the C007 report, the correction of
17.12; the note W42.79) holds for the left arrow and inside the sprite boxes,
but plate-wide the right arrow has ONE uncovered pixel: the factor 1
PARCH.CPS pixel (261, 192) = (194, 170, 8), one row below the box of the
AUTOBUT frame 1 overlay (the sprite is 16 rows tall at (254, 176): it covers
y 176..191; the baked gold of the arrow reaches y 192). Measured: inside the
sprite box every pixel differing from the plate parchment by more than 60 is
covered (frame 0: 103/103, frame 1: 100/100, 0 uncovered); plate-wide over
the 20x20 plates: frame 0: 0 uncovered, frame 1: 1 uncovered ((261,192)).
The pixel stays the neural background in the delivered x4 picture (the 4x4
block at (1044..1047, 768..771) is bright gold there — the neural upscale of
the gold), so on the map page one blurred gold pixel sits under the sharp
right-arrow sprite. It changes no acceptance number (the composite check is
13120/13120 either way, since the composite is built from the same picture).

Observations (not findings, no action required):

1. The engine table index: the card's claim "idx = frame − 74" is the TALKIE
   branch of `gui_toggleButtonDisplayMode` (the `subst = 74` at
   gui_lol.cpp:710); the non-talkie branch uses `subst = 72` (gui_lol.cpp:709),
   where the same table maps shapes 72..82. `_gameShapes[i]` is the GAMESHP
   frame i (lol.cpp:1262). The played game (en) is the talkie one and the
   empirical fact the edit acts on — the factor 1 PLAYFLD.CPS holds the 10
   frames byte-identically (diff 0 px, measured) — is verified regardless.
2. The gitea main (c8fd8474) lags the GitHub main (9003a09f); the W42.79 note
   lists the gitea sync as a separate step. Not a C007 matter.

## The numbers (expected vs measured)

Expected = the launch prompt of R007 / the card C007 / the C007 report (the
correction of 17.12); measured = this review on the kit
(`/home/vaskes/loltest/LOL`, 2026-12-17, 15:42-15:50).

| what | expected | measured |
|------|----------|----------|
| sha256 PLAYFLD.CPS/frame_000.png (x4) | 1d70a9c44cb93f98… | `1d70a9c44cb93f98c0aebd597582c7b6faa43a362bb2badf42cc5f00b163c82c` |
| sha256 PARCH.CPS/frame_000.png (x4) | 454d5fd3a693a999… | `454d5fd3a693a999fcde30eef608c00f28f7330608297ea6cbe061f176dac426` |
| the kit tool vs origin/main | equal | sha256 51db502f54cfeb1b49f64639c6dd21838c057482e5d3a050fcb929a6f1f2179f both |
| the kit driver vs origin/main | equal | sha256 5b6e9542bb0bd10b5a4523c8f538f29cc7fa38920afa6c15977b5b4d82252a2f both |
| the 10 PLAYFLD rects of the x4 | 10 of 10 exact | 10 of 10 (RGBA `tobytes()` against the nearest x4 of GAMESHP, 0 bad) |
| the 2 PARCH overlays of the x4 | 2 of 2 exact | 2 of 2 (opaque px mismatches 0 and 0; the AUTOBUT factor 1 sizes 16x16 and 17x16 confirmed; the alpha is binary: 0 semi-transparent px, so the opaque-part idempotence test is sound) |
| the changed px vs the before pictures | inside 58164 / 5088, outside 0 | PLAYFLD: inside 58164, outside 0, bbox (48,528)-(1263,799); PARCH: inside 5088, outside 0, bbox (928,704)-(1079,771); the before pictures are the report's (sha 8cc9cfa3… / 379822ba…) |
| the overlays paste with transparency | the background stays neural | the 5088 px changed inside the boxes = the opaque px of the two sprites exactly (2 × 159 × 16 = 5088): no transparent pixel of a box changed, no opaque pixel missed |
| the second run of the tool | 0 px written, byte-identical | rc=0, 0 lines "px written", 12 lines "already", "10 of 10 rects and 2 of 2 overlays exact, 0 px of the factor 4 written", both sha256 unchanged |
| the dry-run `--kind CPS` | 136 up to date, model 0, nearest 0 | rc=0: up to date 136, adopted 0, stale 0, missing 0, tiny 0; to the model 0; "== CPS: the model 0 pictures, the nearest 0, failed 0"; both sha256 unchanged |
| manifest_x4.tsv | 23262 lines, 0 empty | 23262 lines (23261 rows + header), empty png_x4 0; the 4 rows of PLAYFLD/PARCH: `../png_x4/CPS/<member>/frame_000.png` 1280x800 |
| the factor 1 PLAYFLD.CPS holds the 10 frames | diff 0 px | 10 of 10 rects byte-identical to GAMESHP frames 74..77, 79..84 (diff 0 px) |
| the factor 1 PARCH arrows vs GAMESHP 74/75 | 312/400 and 302/400 differ | (231,176) 20x20 vs 74: 312/400; (252,176) 20x20 vs 75: 302/400 (the max-channel, euclidean and sum metrics all agree) — the whole GAMESHP tiles are NOT the map page buttons |
| the glyph coverage | 0 glyph px uncovered | frame 0 @(232,177): 0 uncovered plate-wide (gold 24/24, dark 74/74 under the mask); frame 1 @(254,176): 0 inside the box, 1 plate-wide — (261,192) (F2) |
| the game map page, the arrow region (924,704)-(1088,784) | 13120 of 13120 equal the neural PARCH x4 with the two AUTOBUT x4 overlays | 13120 of 13120 equal the current (edited) x4 picture; against the first-delivery picture 8032 of 13120 (the difference 5088 = the changed px inside the boxes) |
| the census of the map run | PACKGEOM 18707, out of the pack 22710, size mismatch 2 | PACKGEOM 18707; PACKCENSUS drawn out of the pack 22710, not plain 3, size mismatch 2 — identical to the correction of the report |
| the engine table | the 10 rects + frame 78 = the table buttonX/buttonY | the 11 entries decode to X {86,296,12,33,290,12,33,54,12,33,54}, Y {180,180,180,180,32,132,132,132,150,150,150} (gui_lol.cpp:702-703); idx = frame−74 (the talkie subst, :710) gives exactly the 10 baked rects and the entry (290,32) = frame 78, which is NOT baked (edit_ui_cps.py:59-70 holds no frame 78); frame 78 is drawn by the engine at (290,32) (gui_lol.cpp:80) |

## What was checked by reading

- `tools/graphics/edit_ui_cps.py` (origin/main): `UI_RECTS` (:59-70) — the 10
  rects of PLAYFLD.CPS, frames 74..77 (20x20) and 79..84 (20x17), the
  coordinates equal the card table and the engine table (above); no frame 78.
  `AUTOBUT_OVERLAYS` (:76-79) — frames 0 and 1 of PARCH.CPS at (232,177) and
  (254,176); `_AUTOBUT_SIZE` (:240) — 16x16 and 17x16. The source of the
  sprites is the factor 1 only (`nearest_patch` reads
  `game/graphics/png/SHP/<member>/frame_NNN.png`, :98-105); the target is the
  factor 4 tree only (`game/graphics/png_x4/CPS/<member>/frame_000.png`,
  :129-130; the size guard :137-140). The 10 rects overwrite the whole cell
  (`picture.paste(patch, box[:2])` of the full nearest patch, :149-150); the 2
  overlays paste with the sprite transparency (`paste(patch, box[:2], patch)`,
  :180) — the background of the box stays neural. The write is atomic (the
  temporary file in the folder of the target + `os.replace`, :193-196); the
  run is idempotent (a rect already equal to the nearest patch is not written,
  :149; an overlay already present is tested on its opaque part,
  `overlay_present` :108-118); the post-write verification returns 1 when a
  rect or an overlay is not exact (:197-229, :234-235).
- `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`: the hook
  `apply_ui_cps_edits` (:528-546) imports the tool from
  `<root>/tools/graphics/edit_ui_cps.py` (importlib) and calls `edit_all`;
  the call site (:625-628) is AFTER the `run_kind` loop (the CPS block), gated
  by `"CPS" in kinds and not args.dry_run`, and a bad rc fails the run
  (`return 1`, :627-628). The dry run writes nothing (the hook is skipped,
  `save_state` :630 and the manifest rebuild :633 are gated by the same flag).
  (F1: the docstrings of the hook and of the module still describe the first
  delivery.)
- `AssetsImprovementPipelines/SeedVR2/README.md` (:388-410, the rule paragraph
  updated by the correction): the two kinds of controls — the 10 GAMESHP rects
  of PLAYFLD (the frame 78 NOT baked) and the 2 AUTOBUT overlays of PARCH at
  (232,177)/(254,176) with their transparency, the GAMESHP 74/75 tiles NOT the
  map page buttons; the hook after the CPS block, never in the dry run,
  idempotent, atomic. The paragraph matches the code; the CPS row of the table
  (:356) names the post-edit.
- The engine side: `gui_lol.cpp:702-703` (buttonX/buttonY), :709-710 (the
  subst 72/74), :724-725 (the index), :57-121 (`gui_drawPlayField`: the
  talkie loop draws shapes 76..84 with mode 2, :113-119; the automap book from
  shape 78 at (290,32), :80); `lol.cpp:1247-1263` (`_gameShapes[i]` = the
  GAMESHP frame i). The story of the first delivery's on-screen diff (12778 px
  in the rects 74/75 only — the engine covers the other 8 positions with the
  pack art, gui_drawPlayField) is consistent with the tables.
- The documents: the card C007, the C007 report (the sections "The numbers"
  and "The correction of 17.12"), the note W42.79 (the correction section),
  the context packs 10-KIT-RECIPES and 20-PITFALLS. The report's numbers match
  the measurements of this review (the table above); the report's bbox
  (48,528,1264,800) is the same box as my (48,528,1263,799) in the exclusive
  notation.

## What was checked by running (the kit, /home/vaskes/loltest/LOL)

- The sha256 of the two x4 CPS pictures and of the kit tool/driver (above).
- The verify of the 12 edits (PIL: the 10 rects RGBA-equal to the nearest x4
  of GAMESHP; the 2 overlays — every opaque px of the AUTOBUT x4 equal in the
  picture; the AUTOBUT factor 1 sizes and the alpha histogram).
- The diff against `/tmp/pl/C007/PLAYFLD.before.png` / `PARCH.before.png`
  (ImageChops: the changed px inside the boxes, outside, the bbox).
- The factor 1 checks: the 10 PLAYFLD rects byte-identical to the GAMESHP
  frames; the PARCH plates vs GAMESHP 74/75 (312/302 of 400, three metrics);
  the glyph coverage (the set compare: the plate mode (153,93,56), the
  gold-family and dark-sprite-colour sets, plate-wide and box-wide; the pixel
  (261,192) = (194,170,8) and its neighbourhood, the sprite's bottom rows,
  the x4 block at (1044..1047, 768..771)).
- The second run of the tool (idempotence) and the dry-run `--kind CPS`, with
  the sha256 before and after both (unchanged).
- The manifest (lines, empty png_x4, the 4 CPS rows).
- My own game run of the map page: `saves/lol.101` copied to
  `/tmp/pl/R007/lol.000` (the verified prefix), the author's input
  `/tmp/pl/C007/in_map.txt` (the portal prefix, wait 28000, `key 77` the MAP
  action, wait 2000), `--content-scale=4 --no-wide --virtual-clock`,
  `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`,
  `--quit-iterations=50000 --screenshot-iteration=48000`,
  `--screenshot=/tmp/pl/R007/shot_map.bmp` (3072054 B, 1280x800); the pixel
  compare of the arrow region (924,704)-(1088,784) against the current x4
  picture and against the first-delivery picture; the census of the run.
- NOT re-run: the model path (the card does not need it; the dry-run counts 0
  to the model and nothing was sent to ComfyUI in this review); the playfield
  screen (the first delivery's game check, superseded by the correction for
  PARCH; the PLAYFLD part is measured at the PNG level above).

## The commands that reproduce

    # the review base
    cd /workspace/lol && git fetch origin
    git show --stat 796f5c63 d806448e            # the delivery and the correction
    git diff 796f5c63 d806448e -- tools/graphics/edit_ui_cps.py

    # the kit (ssh llmhost1); the measurements are the scripts of this review:
    cd /home/vaskes/loltest/LOL
    sha256sum game/graphics/png_x4/CPS/PLAYFLD.CPS/frame_000.png \
              game/graphics/png_x4/CPS/PARCH.CPS/frame_000.png \
              tools/graphics/edit_ui_cps.py \
              AssetsImprovementPipelines/SeedVR2/x4_pipeline.py
    python3 tools/graphics/edit_ui_cps.py --root /home/vaskes/loltest/LOL   # the 2nd run: 0 px
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py \
      --root /home/vaskes/loltest/LOL --kind CPS --dry-run                   # 136 up to date
    wc -l game/graphics/png/manifest_x4.tsv                                   # 23262
    # the game (the map page):
    mkdir -p /tmp/pl/R007 && cp saves/lol.101 /tmp/pl/R007/lol.000
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=/tmp/pl/R007 \
      --input=/tmp/pl/C007/in_map.txt --quit-iterations=50000 \
      --screenshot-iteration=48000 --screenshot=/tmp/pl/R007/shot_map.bmp \
      > /tmp/pl/R007/run_map.log 2>&1
    # the pixel compares (PIL, the scripts s1-s6 of this review in the sandbox
    # at /workspace/r007-tmp/, piped over ssh; the screenshots stay on the kit)

## The push

The push of `card/R007` is attempted to the GitHub origin first; if it is
refused in the sandbox (no GitHub credential, as the C006/C007 authors met),
the branch is pushed to the gitea `http://192.168.10.6:3000/vaskes/LOL.git`;
the outcome is written in the commit message and the architect can fetch it
from the gitea or re-push it to the GitHub from the stand.

## The verdict

**passed true.** The delivery of C007 as corrected by d806448e is sound: the
10 PLAYFLD rects of the x4 picture are the exact nearest x4 of the GAMESHP
frames (10 of 10, the factor 1 source verified byte-identical, diff 0 px);
the 2 PARCH map-page buttons are the AUTOBUT.SHP frames 0/1 overlays at
(232,177)/(254,176) pasted with transparency over the neural background (2 of
2 exact; 5088 px changed inside the boxes = the opaque px of the sprites, 0
outside; the GAMESHP 74/75 tiles are provably not the buttons: 312/302 of 400
px differ); the tool is atomic and idempotent (the second run: 0 px, the files
byte-identical); the hook runs after the CPS block, never in the dry run and
fails the run on a bad rc (the dry-run and the re-run leave both sha256
unchanged); the manifest is consistent (23262 lines, 0 empty, the 4 CPS rows
1280x800); the kit holds the origin/main tool and driver; and the game map
page equals the composite 13120 of 13120 px. Two minor findings above
(F1 the stale docstrings of the driver, F2 the 1 uncovered gold pixel at
(261,192) of the right arrow) — neither changes an acceptance number; the
architect decides whether they become a fix or a note.