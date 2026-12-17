# R005 — The review of C005: the flying Fireball (plot 20)

Lane: read (review only: no edits of the branch, no fixes)
Area: F acceptance
Status: backlog (dispatch after C005 is delivered)
Card date: 2026-12-17

## Goal

Review the delivery of card C005 (branch `card/C005`) — the reviewer is the OTHER
Qwen worker (the other host than the author of C005): read the diff and the report,
reproduce the card's numbers on the kit yourself and write the verdict with evidence
into `docs/port/board/reports/R005-REVIEW.md`. Never fix the code; a finding becomes
the architect's decision (a fix in the same branch or a new card).

## Read first (only this)

- docs/port/board/README.md (the review policy)
- docs/port/board/cards/C005-THE-FLYING-FIREBALL-PLOT-20.md
- docs/port/board/reports/C001-REPORT.md (the measurement behind the card)
- docs/port/context/10-KIT-RECIPES.md, 20-PITFALLS.md

## What to check

- Fetch `card/C005` from origin (GitHub; if blocked, the gitea
  `http://192.168.10.6:3000/vaskes/LOL.git`); diff against the base commit (the head
  of W42.78); read every changed line; build the kit (`make -f lolcore/Makefile
  BUILD=build-x4 -j16`) and rerun the cast of C005 (the recipe of the card).
- The evidence for the 1994 rule of the plot 20 (file:line): is it real? Does the
  change do what that rule says, or does it just accept the plot?
- `knownPlot`: plot 20 accepted; plots 16 and 48 still accepted; the shape flags 1
  and 3 of the fireball draws reach the geometry path as the 1994 draw uses them.
- The numbers: 0 lines `the draw is not a plain one (the plot 20`, `PACKGEOM` above
  30664, `drawn out of the pack` above 35560, the field diff of the flight frame > 0
  (the band, the bbox), the explosion frame; the portal run of `saves/lol.114`: the
  same `drawn out of the pack 9745` and the same PACKGEOM (no regression);
- if the branch touches data/scripts (it should not): the gates
  `check_script_lua.py` and `check_level_data.py` on a clean clone (the recipe of
  C002: `docs/port/acceptance/GATES-ON-THE-KIT.md`).

## Deliverable

- `docs/port/board/reports/R005-REVIEW.md`: the verdict (passed true/false), the
  findings with evidence (file:line, the numbers, the commands), what was checked by
  reading and what by running; no edits to the reviewed branch;
- the review is committed on its own branch `card/R005` and pushed to origin (or the
  gitea, say so); `BOARD.md` is the architect's;
- final message: 10 lines pointing to the review.
