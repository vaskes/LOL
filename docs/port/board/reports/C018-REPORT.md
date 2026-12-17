# C018 — the report

Status: delivered (the finding: the symptom does not reproduce on main in the scenario of the card)
Branch: card/C018, commit 82f2a3c8; the push to GitHub was refused in the sandbox (no
credentials), the branch is pushed to the gitea http://192.168.10.6:3000/vaskes/LOL.git
Date: 2026-12-17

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