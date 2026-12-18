# R027 — The review of C027: the ghosts of the White Tower level 3 (the fix 0d94c50d)

Lane: read (review)
Area: F
Status: assigned
Card date: 2026-12-18, base commit: 78e21d191 (gitea/main)

## Goal

An independent verdict on the C027 fix (0d94c50d, lolcore/game/graphics/screen.cpp +39/−20):
the fix is general (not a special case of WRAITH.SHP or of one frame), the numbers of the
report reproduce, the neighbouring scenes are intact. The verdict and the findings with
evidence go to docs/port/board/reports/R027-REVIEW.md. The reviewer never fixes code and
never edits BOARD.md.

## Read first (only this)

- docs/port/board/README.md (the review policy)
- docs/port/board/cards/C027-THE-GHOSTS-OF-WHITE-TOWER-3.md
- docs/port/board/reports/C027-REPORT.md
- docs/port/notes/W42.94-THE-GHOSTS-OF-THE-WHITE-TOWER.md
- docs/port/context/10-KIT-RECIPES.md
- the diff: `git show 0d94c50d`

## Facts (measured on gitea/main 78e21d191, 18.12)

- The fix 0d94c50d: the plots 21 and 52 join knownPlot and ownColorPlot (drawShape) and
  the transparency blend of drawPackFigureGeometry; the plot 21 takes the fade table and
  the index-0 skip as the plots 1/5/37.
- screen.cpp of main is byte-identical to the dead worker's edit (sha256 19407324… of
  both); the worker session local-6e5575f1… hit the 120-turn limit at 03:14:43 MSK before
  the commit; the commit, the reproduction and the rollout are the architect (Mavis).
- The report numbers (the architect run, the copy of lol.203, 300 iterations): the census
  of the plot 52 before 2 lines x 20 = 40 refusals, after 0; scale 4: 59967 px changed,
  all inside (588,132)-(987,503), 0 outside; scale 1: 3743 px inside (147,33)-(246,125);
  the gates on clean11 md5 x1 ffc1cfd8c20c5fec824c791052b10793, x4
  ca121fb679e3561ef9bf63b4d76b1b53 equal; WTLVL2 lol.181 byte-identical before/after.
- The dead worker's numbers (the other run, quit 5000): the census 86 → 0 (43 colour-0 +
  43 colour-1); scale 1 3743 px with "10 px outside the rects". The review reconciles the
  two runs (40 vs 86; all inside vs 10 px outside) — with a measurement, not a guess.
- The kit binary: build-x4/bin/lolcore = 34953bb1a604fbf9… (clean11 from main with the
  fix, rolled 03:21 MSK by the architect); the backup .before-w4294 = b4c4281e… (clean9).
- The finding of the worker, NOT part of this review: the stray `return false;` at
  screen.cpp:1323 in drawPackFrame (after the successful picture load; dormant, 0 ERROR
  lines) — the card C028 owns it; confirm the diff does not touch it.

## Recipe (the kit commands of ARCHITECT.md §4/§5; the scene commands are NOT checked by the architect — the reviewer verifies)

    cd /home/vaskes/loltest/LOL
    mkdir -p /tmp/pl/R027/src /tmp/pl/R027/build /tmp/pl/R027/gate
    cp saves/lol.203 /tmp/pl/R027/lol.203.copy   # the wraith scene; saves read-only, copy
    cp saves/lol.181 /tmp/pl/R027/lol.181.copy   # the WTLVL2 regression
    # the branch build (== gitea/main, carries the fix), NOT build-x4:
    git -C /tmp/pl/gg25.git fetch -q origin '+refs/heads/main:refs/heads/main'
    git -C /tmp/pl/gg25.git archive refs/heads/main | tar x -C /tmp/pl/R027/src
    nohup bash -c 'cd /tmp/pl/R027/src && make -f lolcore/Makefile BUILD=/tmp/pl/R027/build -j12' > /tmp/pl/R027/build.log 2>&1 &
    # wait ~50 s; the before-binary for the comparison: /tmp/pl/C027/lolcore_before (the worker's)
    # or a build of 0d94c50d^; the census, the gates, the frame diff and the lol.181 regression
    # — the commands of 10-KIT-RECIPES.md and of the report C027-REPORT.md; every long run nohup + poll

## Acceptance (numbers)

- R027-REVIEW.md: verdict passed=true|false; the findings F1..Fn, each with the command
  and the numbers that prove it.
- At least one key number reproduced independently: the census 40→0 on the copy of
  lol.203 at 300 iterations, or the scale-4 diff 59967 px inside (588,132)-(987,503)
  with 0 outside.
- The reconciliation of the census 40 vs 86 and of the scale-1 "all inside" vs "10 px
  outside the rects" — with a measurement.
- The gates on the branch build: md5 x1 ffc1cfd8…, x4 ca121fb6… (a shift only with an
  explained reason).
- The WTLVL2 lol.181 regression: identical before/after (the report claims byte-identical).
- The diff does not touch screen.cpp:1323; no assets/saves/screenshots in the branch;
  BOARD.md untouched by the branch.

## Do not touch

- The code (lolcore/, host/, tools/, port/); BOARD.md; the kit build-x4 and the kit tree;
  the saves (copies only); the pack and the game data.

## Deliverable

- Branch card/R027 pushed to gitea (+ the attempt of origin, a refusal is not an error)
- docs/port/board/reports/R027-REVIEW.md

Budget: 2700 s / 60 turns. The reviewer provider: QwenFlash@llmhost1 (the executor was
Qwen4@workstation — the other host reviews).
