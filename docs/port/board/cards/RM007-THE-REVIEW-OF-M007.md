# RM007 — The review of M007: the x4-pack variant of the v6 clips

Lane: read (review only: no edits of the branch, no fixes)
Area: F acceptance
Status: done — passed true (2026-12-20; findings F1..F4 in RM007-REVIEW.md)
Card date: 2026-12-20

## Goal

The architect's read-only review of the media card M007 (branch `card/M007`,
head `a36f0544c`, merged `03531f596`): the new `tools/kyra/v6/v6_x4.py`, the
pipe from the *4 pack (`LOL/game/graphics/png_x4/WSA`) and the kit artifacts
`run/movies-v6-x4` / `MANIFEST-V6-X4.tsv` / `LISTEN-V6-X4.tsv`. Deliverable:
`docs/port/board/reports/RM007-REVIEW.md`.

## Read first (only this)

- docs/port/board/cards/M007-THE-X4-PACK-VARIANT-OF-THE-V6-CLIPS.md
- docs/port/board/reports/M007-REPORT.md
- docs/port/board/reports/M006-REPORT.md (the v6 baseline)

## Deliverable

- `docs/port/board/reports/RM007-REVIEW.md`: verdict passed true; numbers
  reproduced; findings; row RM007 in BOARD is the architect's.
- x4 data stays on the kit `LOL.new/run/movies-v6-x4`; repo text/tools only,
  no assets, no saves; v6/v1..v5 untouched.
