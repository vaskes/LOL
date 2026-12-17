# C004 — The plot 3 draws in the census of the portal run

Lane: read (no repository changes except the report)
Area: C true-colour renderer
Status: backlog (the architect refines the recipe before assignment)
Card date: 2026-12-17, base commit: e0392b3a (origin/main)

## Goal

The run of `saves/lol.114` (level 15, block 53, the portal of block 52; the verified
recipe of W42.77 is in docs/port/notes/W42.77-...md and in 10-KIT-RECIPES.md) prints
at the exit the census with about 18 lines:
`PACKCENSUS: the draw is not a plain one (the plot 3 ...) <count>`.
Classify them: which members and frames, which call site, which plot the draw of
1994 uses there, and whether the path is the same as the plot 16/48 or another one.

## Acceptance

- the report: the census block of the run, the members and frames mapped to the call
  sites (`grep` + the code), a short proposal (a fix or nothing to do) with the
  file:line; no code changes.
