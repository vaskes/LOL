# C003 — DARK.WSA: the offscreen decode of the page member on the level 28 scene

Lane: work (verification; no engine edits without a new card)
Area: C true-colour renderer
Status: backlog (the architect refines the recipe before assignment)
Card date: 2026-12-17, base commit: e0392b3a (origin/main)

## Goal

W42.77 gave the page member `DARK.WSA` (player of `O28A.PAK`, the scene of the level
28) the flag 0x08 in `port/data/graphics-index.json` (`WSAMovie_v2::open` sets
`WF_OFFSCREEN_DECODE`). The change was not verified by a run: find or make a save
on the level 28, open the scene that draws `DARK.WSA`, and measure whether the frames
are drawn out of the pack correctly.

## What is already known

- `graphics-index.json`: `DARK.WSA` 8 frames, 320x128, flags 9 (was 1 before W42.77);
  the pack entry `DARK.WSA@O28A.PAK` 0 -> 8.
- The kit binary is built after W42.77.
- The architect has not checked which save of the kit is on the level 28 or which
  script/scene of LEVEL28 draws DARK.WSA — that is the first step of the card.

## Deliverable (draft)

- a save copy that reaches the scene; the run with `LOL_TRACE_DRAW=1` and the census;
- the report with the numbers (frames of the member drawn, refusals, census before
  and after the flag — a comparison run with the flag removed from a copy of
  graphics-index.json on the kit is welcome, in /tmp/pl/C003).
