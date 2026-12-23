# C027 — The ghosts of the White Tower level 3 are invisible (BLOCKER)

Lane: work (worktree /workspace/wt-C027)
Area: C (true-colour pack draw) / A
Status: in_progress — launched 18.12.2026 02:56 MSK (session local-6e5575f1…33b193, provider Qwen4@workstation, budget 5400 s / 120 turns); the worker edits lolcore/game/graphics/screen.cpp
Card date: 2026-12-18, base commit: ecc0dbea (gitea main = the sync of W42.93; code = W42.92)

## Goal

The wraiths (WRAITH.SHP) of the White Tower level 3 are drawn in the true-colour pack
path at the content scale of 4; the sprite pixels of a wraith are > 0 and the figure
is visible as in the 1994 path (--no-pack). One goal.

## Report of the operator (18.12.2026, 02:24, BLOCKER)

"ghost monsters on the level wite tower level 3 are not displayed on the screen at all.
empty screen. damage to them works, they are there and deal damage too but they are not visible.
screenshot log attached - blocker. save wtlvl3 monster."

## Facts (measured on 765f5d4 / ecc0dbea, 18.12)

- save: kit `saves/lol.203` (description `WTLVL3 MONSTER`, saved 2026-12-18 02:31:48);
  copy it to /tmp/pl/C027/saves/ — never write into saves/.
- log of the operator's run (scale 4, pack on): 29 lines
  `DRAW: member WRAITH.SHP frame 128..159: the picture is out of the pack of the PNGs`;
  the TOWER1 / TOW1DOOR / GAMESHP lines of the same log are normal figures.
- WRAITH.SHP: 256 frames, 8558 px of the slot 20 patch (the note W42.68).
- the screenshot: the white-tower corridor with the red message can't go that way; no
  wraith sprite at all; the wall and the door are drawn.
- the pack manifest of the kit: game/graphics/png/manifest.tsv and manifest_x4.tsv —
  the frames held for WRAITH.SHP are the first thing to count.

## Recipe (architect, 18.12)

- headless on the kit with the pack: LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv,
  --saves=DIR (the copy of lol.203 as lol.000), --input=FILE, --screenshot, --screenshot-iteration;
  the reference run is the same scene with --no-pack (the 1994 draw) — the wraith visible there;
- build the branch sources in /tmp/pl/C027/ with its own BUILD dir; never build-x4.

## Acceptance (numbers)

- wraith pixels in the scene at scale 4 before/after (0 -> > 0), the frame sha256;
- scale 1 too; the damage still comes to the party (the wraith attacks, the hero hp drops);
- the other monsters of the pack still draw; the gates 3000 frames headless:
  scale 1 md5 ffc1cfd8c20c5fec824c791052b10793, scale 4 md5 ca121fb679e3561ef9bf63b4d76b1b53;
- the pack manifest unchanged (no data touched); the fix is general (any figure whose pack
  frame lookup fails), not a special case of WRAITH.

## Do not touch

- docs/port/board/BOARD.md; game data, the pack, port/data/; the kit tree and build-x4/;
  saves (read-only, copy); no images/saves in the repository.

## Deliverable

- branch `card/C027` pushed to gitea;
- `docs/port/board/reports/C027-REPORT.md` from TEMPLATE-REPORT.md.
