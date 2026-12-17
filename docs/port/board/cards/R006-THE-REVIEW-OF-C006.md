# R006 — The review of C006

Lane: read (review only: no edits of the branch, no fixes)
Area: F acceptance
Status: backlog (dispatch after C006 is merged)
Card date: 2026-12-17

## Goal

Review the delivery of card C006 (branch card/C006) — the reviewer is the OTHER
Qwen worker (the other host than the author of C006: the author seat was Qwen4@workstation,
so the reviewer seat is Qwen4@llmhost1). Read the diff and the report, reproduce the
card's numbers on the kit yourself and write the verdict with evidence into
docs/port/board/reports/R006-REVIEW.md. Never fix the code; a finding becomes the
architect's decision (a fix in the same branch or a new card).

## Read first (only this)

- docs/port/board/README.md (the review policy)
- docs/port/board/cards/C006-*.md (the card)
- docs/port/board/reports/C006-REPORT.md
- docs/port/notes/W42.79-THE-NEURAL-BACKGROUND-AND-THE-NEAREST-CONTROLS.md
- docs/port/context/10-KIT-RECIPES.md, 20-PITFALLS.md

## What to check

- Fetch the branch from origin (GitHub; if blocked, the gitea
  http://192.168.10.6:3000/vaskes/LOL.git); diff against its base; read every changed
  line and reproduce the numbers on the kit.
- The NEAREST_MEMBERS rule of AssetsImprovementPipelines/SeedVR2/x4_pipeline.py: the two
  members AUTOBUT.SHP and GAMESHP.SHP are always nearest x4; the seedvr2 state rows of
  the two members are stale and are remade; the tiny rule and the missing rule are not
  broken; the dry-run writes nothing.
- The counts on the kit: 333 pictures nearest (244 AUTOBUT + 89 GAMESHP), 333 of 333
  exact nearest x4 of the factor 1, the state rows nearest, the manifest empty count 0.
- The README paragraph matches the code.
- The report numbers against your own run: exact counts, sha256, the dry-run, the
  manifest rows, the game check (if the card has one).
- Whether the change keeps the factor 1 tree untouched, touches no runtime source and
  nothing outside the card's scope; the idempotence and atomicity of the writes.

## Deliverable

- docs/port/board/reports/R006-REVIEW.md: the verdict (passed true/false), the
  findings with evidence (file:line, the numbers, the commands), what was checked by
  reading and what by running; no edits to the reviewed branch;
- the review is committed on its own branch card/R006 and pushed to origin (or the
  gitea, say so); BOARD.md is the architect's;
- final message: 10 lines pointing to the review.

