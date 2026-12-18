# R027 — the review of C027: the ghosts of the White Tower level 3 (the fix 0d94c50d)

Verdict: passed=true
Reviewer: R027 session (read card), 2026-12-18. Base: gitea/main a3a7a543c; the fix
0d94c50d is an ancestor of main (git merge-base --is-ancestor: rc 0).
The reviewer edited only this file. No code, no BOARD.md, no assets; the kit tree and
build-x4 untouched; the saves copied, never written.

## The build of the review

The branch build: `git archive gitea/main -- lolcore host port tools docs lol-fs` to
/tmp/pl/R027/src on the kit, `make -f lolcore/Makefile BUILD=/tmp/pl/R027/build -j16`;
the screen.cpp of the tree sha256
`19407324719d121e30721c55789cdb0201fbd3a546665e2058170e9607762a95` — the same as the
blob of 0d94c50d (`git show 0d94c50d:lolcore/game/graphics/screen.cpp | sha256sum`:
the same) and of gitea/main. The before-binary: /tmp/pl/C027/lolcore_before
(sha256 `c1cc5578…`, the base build of the worker). The runs: the copy of lol.203 and
of lol.181 in /tmp/pl/R027, the cfg dirs of the report (autosave=0, language=en).

## The findings

### F1 — the diff is general, clean, and touches nothing else

`git show 0d94c50d --stat`: one file, lolcore/game/graphics/screen.cpp, +39/−20.
The added lines that are not comments (`git show 0d94c50d | grep '^+' | grep -vE '^\+\s*//'`):
exactly 5 — the fade-table condition, the index-0-skip condition and the transparency-blend
condition in drawPackFigureGeometry (the plots 21/52 join 1/5/37 and 16/20/48), and the
ownColorPlot/knownPlot lines in drawShape (the plots 21/52 join 5/37 and the list). All
five key on the plot type alone: no WRAITH.SHP name, no frame number, no member check —
any figure drawn with the plot 21 or 52 takes the path. No debug leftovers: no printf,
no trace, no commented-out code added; the rest of the +39 is comments.
The stray `return false;` at screen.cpp:1323 (drawPackFrame): the hunks of the diff are
at @@2355 and @@7134; `git show 0d94c50d^:…` and `git show 0d94c50d:…` carry the same
lines 1315–1330 byte-identical (the stray return present in both) — untouched, C028's.

### F2 — the census 40 → 0 reproduces (the architect's number)

The copy of lol.203, 300 iterations, scale 4, wide (the commands of the report):
before (`/tmp/pl/C027/lolcore_before`): `PACKCENSUS: the draw is not a plain one (the
plot 52, the flags of the shape 5, the colour 0) 20` and `(… colour 1) 20` = 40, drawn
out of the pack 208. After (the branch build of this review): 0 plot-52 lines. The full
PACKCENSUS block of the before run is identical to the architect's run
(`/tmp/pl/w94/out/b.log`): `diff <(grep PACKCENSUS mine) <(grep PACKCENSUS w94)` rc 0.

### F3 — the reconciliation of 40 vs 86: one census, cut at different points

The census counts the refused draws accumulated until the run stops; it grows with the
iteration count and saturates at the end of the scene. Measured on the before binary,
the copy of lol.203, scale 4, wide (the runs of /tmp/pl/R027/out/scan_*.log):

| quit-iterations | plot-52 refusals | drawn out of the pack |
|-----------------|------------------|-----------------------|
| 300             | 40 (20+20)       | 208                   |
| 500             | 56 (28+28)       | 275                   |
| 1000 / 1500 / 2000 | 86 (43+43)    | 359                   |
| 5000            | 86 (43+43)       | 359                   |

The architect's 40 is the scene cut at 300 iterations; the worker's 86 is the whole
scene — the scene ends before 1000 iterations, so every limit from 1000 up gives the
same 86/359 (the worker's before2500.log and before4000.log are byte-identical,
`diff -q` rc 0). My 5000-iteration run gives 86/359 and its PACKCENSUS block is
identical to the worker's before2500.log (`diff` rc 0). The worker's third number,
before300.log (56 = 28+28, drawn 275), matches my 500-iteration scan exactly (56, 275):
that log is a run cut at ≈500 iterations, not at 300 — the name of the file does not
match its length. After the fix: 0 refusals at every cut (300 and 5000, scale 1 and 4,
wide and no-wide: a_x4w300, a_x4w5000, a_x1w300, a_x1nw300 all 0 plot-52 lines).
So 40 vs 86 is not a contradiction: 300 iterations reach partway into the fight, the
whole fight holds 86 refusals (43 colour-0 + 43 colour-1).

### F4 — the scale-1 "all inside" vs "10 px outside the rects": the frame type and the rect

Both statements are true of their own frame, measured (`/tmp/pl/R027/out/`):

- the report's frame is the wide field (416x234, the w94x1 run): the diff before→after
  is 3743 px, the bbox exactly (147,33)-(246,125), 0 px outside that rect — reproduced
  with the branch build (b_x1w300 vs a_x1w300).
- the worker's runs are --no-wide (their before300x1.log carries the WIDE line): the
  field is 320x200, the two sprites sit 17 px higher — the diff is again 3743 px but
  the bbox is (147,16)-(246,108); against the report's wide rect 478 px lie outside
  (b_x1nw300 vs a_x1nw300). Against the two sprite-cell rects (145,12,195,105) and
  (207,16,257,109) of the worker's analyze2.py: 6 px outside at 300 iterations and
  6 px outside at 500 iterations (the fringe (166–168, 106–108), just below the bottom
  edge of the first sprite rect — the blend fringe of the sprite edge).

The "10 px outside" of the worker message does not reproduce exactly on any rect/frame
combination I could rebuild (measured: 6 outside the sprite rects no-wide x1, 211
outside them wide x1, 478 outside the wide bbox rect no-wide x1, 144/3712 outside the
worker's x4 rects no-wide/wide x4); the worker's exact rects are not in the repository
(the session died at the turn limit). What is measured: the changed pixels are the same
3743 (3755 at 500 iterations, a different animation phase) in every configuration and
stay in a tight bbox around the two wraith sprites — at most a few px beyond a cell
edge, nothing elsewhere in the frame. The disagreement is the frame/rect convention,
not the behaviour of the fix.

### F5 — the WTLVL2 regression (lol.181): byte-identical, as the report claims

The copy of lol.181, scale 4, no-wide, 2500 iterations, the same cfg for both binaries:
the screenshots are byte-identical (`md5sum`: both
`8fdfec06a1afb257a35c89611b1d9a67`), and the PACKCENSUS blocks are identical
(`diff` rc 0: drawn 505 both; plot 3 x2 and the size lines x2 in both; 0 plot-52
lines in both — the worker's wtl2_before/wtl2_after logs show the same 505). The fix
changes nothing on the save that holds no plot-52 draws.

### F6 — the gates on the branch build: equal, no shift

The branch build of this review, 3000 frames, headless, the commands of the report:
scale 1 md5 `ffc1cfd8c20c5fec824c791052b10793`, scale 4 md5
`ca121fb679e3561ef9bf63b4d76b1b53` — both exactly the expected values
(/tmp/pl/R027/gate/md5.txt). No shift to explain.

### F7 — the binary hash and the kit state

The binary of this review: sha256 `4408d035ac0d4eceb4b0395d8c7bce8869e625050ba87e3a2e357f6aa0531a39`
— it differs from clean11's `34953bb1…` because the build path is embedded in the
binary (`strings | grep -c /tmp/pl/R027` = 1 in mine, the same for /tmp/pl/clean11 in
theirs); the source identity is proven by the screen.cpp sha256 of F-the-build-section
and by the equal gate md5s of F6. The kit binary build-x4/bin/lolcore is still
`34953bb1a604fbf9…` (clean11, untouched by this review).

## The branch

The branch card/R027 (commit 43cb19f55 and this note) is pushed to gitea
(http://192.168.10.6:3000/vaskes/LOL.git, new branch card/R027). The push to origin
(GitHub) is refused from this sandbox — `git push origin card/R027`: `fatal: could not
read Username for 'https://github.com': No such device or address` (no credentials
here); per the card this is not an error; the branch is on gitea.

## The verdict

passed=true. The fix is general (plot-keyed, F1), the report's numbers reproduce
independently (F2, F4 wide, F5, F6), the 40-vs-86 and the inside-vs-outside questions
are reconciled with measurements (F3, F4), the stray return false at 1323 is untouched
(F1, C028's). One note, not a failure: the worker's "10 px outside the rects" does not
reproduce exactly (F4) — the closest measured configuration gives 6 px, a blend fringe
below the first sprite cell; the report's "all inside" stands for the wide-field frame.