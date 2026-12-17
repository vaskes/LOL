# R007 — The review of C007

Lane: read (review only: no edits of the branch, no fixes)
Area: F acceptance
Status: backlog (dispatch after C007 is merged)
Card date: 2026-12-17

## Goal

Review the delivery of card C007 (branch card/C007) — the reviewer is the OTHER
Qwen worker (the other host than the author of C007: the author seat was QwenFlash@llmhost1,
so the reviewer seat is Qwen4@workstation). Read the diff and the report, reproduce the
card's numbers on the kit yourself and write the verdict with evidence into
docs/port/board/reports/R007-REVIEW.md. Never fix the code; a finding becomes the
architect's decision (a fix in the same branch or a new card).

## Read first (only this)

- docs/port/board/README.md (the review policy)
- docs/port/board/cards/C007-*.md (the card)
- docs/port/board/reports/C007-REPORT.md
- docs/port/notes/W42.79-THE-NEURAL-BACKGROUND-AND-THE-NEAREST-CONTROLS.md
- docs/port/context/10-KIT-RECIPES.md, 20-PITFALLS.md

## What to check

- Fetch the branch from origin (GitHub; if blocked, the gitea
  http://192.168.10.6:3000/vaskes/LOL.git); diff against its base; read every changed
  line and reproduce the numbers on the kit.
- The table UI_RECTS of tools/graphics/edit_ui_cps.py against the card C007 and against
  the engine table buttonX/buttonY (lolcore/game/gui/gui_lol.cpp:702-703) and the measured
  CPS artwork: 10 rects of PLAYFLD (74..77, 79..84), 2 arrow rects of PARCH (74, 75);
  frame 78 is NOT baked; no AUTOBUT frame is baked.
- The tool logic: source is the factor 1 tree only, the target the x4 tree only; atomic
  write; idempotent second run; the 12 rects hold the exact nearest x4 of GAMESHP; the
  background outside the 12 rects is untouched (0 changed px outside).
- The hook apply_ui_cps_edits of x4_pipeline.py: runs after the CPS block, never in the
  dry run, fails the run on a bad rc; the CPS block is unchanged otherwise.
- The numbers on the kit: the sha256 of the two CPS, the verify 12 of 12 (71040 px),
  the dry-run 136 up to date, the manifest 23262 lines 0 empty, the game screenshots
  (12778 px changed inside the rects only; the map arrows 6400/6400 px each).
- The report numbers against your own run: exact counts, sha256, the dry-run, the
  manifest rows, the game check (if the card has one).
- Whether the change keeps the factor 1 tree untouched, touches no runtime source and
  nothing outside the card's scope; the idempotence and atomicity of the writes.

## Deliverable

- docs/port/board/reports/R007-REVIEW.md: the verdict (passed true/false), the
  findings with evidence (file:line, the numbers, the commands), what was checked by
  reading and what by running; no edits to the reviewed branch;
- the review is committed on its own branch card/R007 and pushed to origin (or the
  gitea, say so); BOARD.md is the architect's;
- final message: 10 lines pointing to the review.

