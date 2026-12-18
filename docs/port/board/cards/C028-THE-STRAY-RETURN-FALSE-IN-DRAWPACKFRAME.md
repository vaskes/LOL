# C028 — The stray `return false;` in drawPackFrame (screen.cpp:1323)

Lane: work
Area: C
Status: backlog (the priority is the operator's decision; not launched)
Card date: 2026-12-18, base commit: 78e21d191 (gitea/main)

## Goal

Establish with evidence what the stray `return false;` at screen.cpp:1323 does to the
callers of drawPackFrame — it sits right after the successful picture load, so the
function always fails after loading and the drawing code below it is dead — and then
either remove it with the behaviour proven unchanged (the gates equal + the census/draw
numbers equal to main), or document why it must stay (a caller depends on the false
return). One or the other, with numbers.

## Read first (only this)

- docs/port/board/README.md
- the finding section of docs/port/board/reports/C027-REPORT.md
- lolcore/game/graphics/screen.cpp — drawPackFrame and its callers only

## Facts (measured on gitea/main 78e21d191, 18.12)

- screen.cpp:1323: the `return false;` right after `const lol::PngImage &image =
  *picture;` (the picture loaded successfully) — drawPackFrame always returns false
  after a successful load; the true-colour drawing code below is dead.
- The C027 worker (the final message of 03:14:43 MSK): "the path never fires in any run
  (0 ERROR lines) — dormant, leftover of the W42.40 rewrite, architect's call".
- The live pack path is drawPackFigureGeometry (the census of the C027 run: the draws
  out of the pack 359→445); who calls drawPackFrame and what they do with its false is
  NOT established — that is the work of this card.

## Recipe (NOT checked by the architect — the worker verifies every step)

    grep -n "drawPackFrame" lolcore/game/graphics/*.cpp lolcore/game/gui/*.cpp
    # read every caller: does it branch on the false return (a fallback path) or ignore it?
    # if the removal is safe: build in /tmp/pl/C028/, the gates 3000 frames (md5 x1
    #   ffc1cfd8…, x4 ca121fb6…), the census and the draw numbers on the copy of lol.203
    #   equal to main;
    # if it stays: the file:line evidence of the dependency in the report.

## Acceptance (numbers)

- The callers of drawPackFrame: the list with file:line and the measured behaviour on false.
- Either the removal + the gates equal + the numbers equal, or the keep + the evidence.
- docs/port/board/reports/C028-REPORT.md with the verdict.

## Do not touch

- Any other behaviour; the pack and the game data; the saves (copies only); the kit
  build-x4.

## Deliverable

- Branch card/C028 pushed to gitea (+ the attempt of origin)
- docs/port/board/reports/C028-REPORT.md

Budget: 2700 s / 60 turns.
