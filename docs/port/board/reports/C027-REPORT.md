# C027 — the report

Status: delivered (the worker session ran out of its 120 tool turns with the fix in the worktree; the architect committed the tree, reproduced the numbers and rolled the build)
Branch: card/C027, commit 0d94c50d
Date: 2026-12-18

## What was done

The wraiths of the White Tower level 3 (WRAITH.SHP) are drawn by the plots 52 and 21 of
1994 (drawShapePlotType52 — the projectiles, drawShapePlotType21 — the spirits of the
tower). The geometry path of the pack (Screen::drawPackFigureGeometry) knew only the
plots 0, 1, 4, 5, 16, 20, 33, 37, 48: the draw of a wraith fell into knownPlot == false
in Screen::drawShape and was refused.

The fix in lolcore/game/graphics/screen.cpp (commit 0d94c50d):
- drawShape: the plots 21 and 52 join knownPlot and ownColorPlot;
- drawPackFigureGeometry: the plots 21 and 52 join the transparency blend (the tables
  _dsTransparencyTable1/2, as for 16, 20, 48);
- drawPackFigureGeometry: the plot 21 takes the fade table and the skip of the index
  zero, as the plots 1/5/37 do.
The fix is general: any figure whose draw uses the plot 21 or the plot 52.

## The numbers

| what | expected | measured |
|------|----------|----------|
| the census of the plot 52 draws, the copy of lol.203, 300 iterations, scale 4, before | the draws refused | 2 lines: PACKCENSUS the draw is not a plain one (the plot 52, the flags of the shape 5, the colour 0) 20 and (the colour 1) 20 |
| the same after | 0 | 0 |
| the wraith pixels, scale 4, 300 iterations, before -> after | > 0 after | 59967 px changed, all inside (588,132)-(987,503) = the two wraith sprites of 50x93 cells at x4 (200x372 px each); 0 px outside |
| the same, scale 1 | > 0 after | 3743 px changed, inside (147,33)-(246,125) = the two sprites of 50x93 cells |
| the gate 3000 frames scale 1 (md5 of the BMP) | ffc1cfd8c20c5fec824c791052b10793 | ffc1cfd8c20c5fec824c791052b10793 |
| the gate 3000 frames scale 4 (md5 of the BMP) | ca121fb679e3561ef9bf63b4d76b1b53 | ca121fb679e3561ef9bf63b4d76b1b53 |
| the pack manifest and the data | unchanged | unchanged (no data touched) |
| the clean build of the branch (clean11, commit 0d94c50d, the kit) | builds | sha256 34953bb1a604fbf98c32c5e6d0da794310509d19f59829f67a36916a882bd119 |

The operator report (18.12 02:24, BLOCKER): the log lines DRAW: member WRAITH.SHP frame
128..159: the picture is out of the pack of the PNGs; the save saves/lol.203 (WTLVL3
MONSTER). The runs of the proof: the copy of the save as lol.000 in /tmp/pl/w94 and
/tmp/pl/w94x1 on the kit; the base clean build /tmp/pl/C027/lolcore_before (c1cc5578)
and the fix build /tmp/pl/C027/build/bin/lolcore (e2cb189a) of the same source (the
screen.cpp sha256 19407324719d121e30721c55789cdb0201fbd3a546665e2058170e9607762a95).

## The commands that reproduce

    cd /home/vaskes/loltest/LOL
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    D=/tmp/pl/w94; mkdir -p $D/sb $D/sa $D/cb/lolcore $D/ca/lolcore $D/out
    cp saves/lol.203 $D/sb/lol.000; cp saves/lol.203 $D/sa/lol.000
    for c in $D/cb/lolcore/lolcore.cfg $D/ca/lolcore/lolcore.cfg; do echo autosave=0 > $c; echo language=en >> $c; echo save_slot=0 >> $c; done
    XDG_CONFIG_HOME=$D/cb /tmp/pl/C027/lolcore_before --path=. --lang=en --virtual-clock --content-scale=4 --saves=$D/sb --quit-iterations=300 --screenshot=$D/out/b.bmp --screenshot-iteration=300
    XDG_CONFIG_HOME=$D/ca /tmp/pl/C027/build/bin/lolcore --path=. --lang=en --virtual-clock --content-scale=4 --saves=$D/sa --quit-iterations=300 --screenshot=$D/out/a.bmp --screenshot-iteration=300
    # compare a.bmp against b.bmp: 59967 px differ inside (588,132)-(987,503)

    /tmp/pl/clean11/build/bin/lolcore --path=. --lang=en --virtual-clock --quit-frames=3000 --screenshot=/tmp/pl/clean11/gate/x1.bmp
    /tmp/pl/clean11/build/bin/lolcore --path=. --lang=en --virtual-clock --content-scale=4 --quit-frames=3000 --screenshot=/tmp/pl/clean11/gate/x4.bmp
    md5sum /tmp/pl/clean11/gate/x1.bmp /tmp/pl/clean11/gate/x4.bmp

## The files changed

- lolcore/game/graphics/screen.cpp (+39/-20)
- docs/port/board/reports/C027-REPORT.md
- docs/port/notes/W42.94-THE-GHOSTS-OF-THE-WHITE-TOWER.md
- docs/port/board/BOARD.md (the rows C027 shipped, R027 backlog)
- docs/port/board/ARCHITECT.md (the line of the update in the queue)

## The verdict / the finding

Verified by the architect on the numbers above. The code change is the worker's
(session local-6e55…, provider Qwen4@workstation); it was committed by the architect
because the session ended at the 120-tool-turn limit with the fix in the worktree and
without the commit and the report. R027 — the review of the code card by the other
provider (QwenFlash@llmhost1) — is open (the read card in the board).

## Open questions and next steps

- R027: the review by the other provider (read card, the diff and the numbers of this
  report re-checked).
- the plot 21 draws were not met in the 300 iterations of lol.203 (0 lines of the plot
  21 in the log); the code path is the same as the plot 52 (the blend) and it is the
  plot of the spirits of the tower — a scene with the plot 21 draw is worth a glance
  by the operator in the White Tower.
