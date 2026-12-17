# R006 — the review of C006

Status: review done
Reviewer: Qwen4@llmhost1 (the review seat of the card: the author seat was Qwen4@workstation)
Date: 2026-12-17 (the kit clock; the runs 15:09-15:11)
Verdict: **passed true**

## What was reviewed

- The branch `card/C006`: NOT on the GitHub origin (`git ls-remote origin` shows
  only `main` 9f007e43); it is on the gitea
  `http://192.168.10.6:3000/vaskes/LOL.git` at **f43842f4** (the card's launch
  text says "origin/card/C006; the gitea has it too" — in fact only the gitea
  has it).
- The merge-base of card/C006 with origin/main is **f43842f4 itself**: the
  branch is already an ancestor of main (merged by **d7b46c71**
  `merge(card/C006)`, the note W42.79; the R006 card says "dispatch after C006
  is merged"), so the diff of the branch tip against main is empty. The review
  diff is therefore the three delivery commits against their base:
  96ca529c (the rule), 1e92e6f8 (the README), f43842f4 (the report), on top of
  2400a001 (the architect's board commit). The card names the base
  3a2d2c8d (the head of W42.78); 2400a001 sits between the two and adds only
  the cards C006/C007 and 2 lines of BOARD.md (the architect's, not the
  delivery's).
- The delivery diff (`git diff --numstat 2400a001..f43842f4`):
  `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py` +35/−5,
  `AssetsImprovementPipelines/SeedVR2/README.md` +8/−0,
  `docs/port/board/reports/C006-REPORT.md` +119/−0. Nothing else: no runtime,
  no `tools/make_x4_manifest.py`, no other member, no BOARD.md.
- The kit state: the driver on the kit
  (`/home/vaskes/loltest/LOL/AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`)
  is byte-identical to the repo at origin/main (sha256 5b6e9542…2a2f both);
  the author's backup of the old driver (`/tmp/pl/C006/x4_pipeline.py.bak`) is
  byte-identical to the repo pre-C006 version at 2400a001 (sha256 414bdc75…9dc9
  both) — the backup is real.

## The findings

**No finding.** The delivery matches the card and the report; every number of
the report reproduced. Observations (not findings, no action required):

1. The kit README is not synced: the kit
   `AssetsImprovementPipelines/SeedVR2/README.md` is the pre-C006 blob (sha256
   cfe693eb… = the repo at 2400a001; `grep -c NEAREST_MEMBERS` = 0). The repo
   has the paragraph (origin/main README.md:380-387). Per 20-PITFALLS the kit
   tree is the running state and the README is documentation; the run does not
   read it. The author copied the driver, not the README.
2. Atomicity: `save_state` is atomic (temp file + `os.replace`,
   x4_pipeline.py:183-197). `nearest_x4` (x4_pipeline.py:211-221) saves
   straight to the target — pre-existing code, NOT changed by this card. The
   order is crash-safe: `fill_nearest` writes the picture then the state row
   (331-345), `save_state` runs after (421); a crash between picture and state
   self-heals on the next run, because a NEAREST member with no state row is
   never adopted (line 297 `not always_nearest`) and goes to the nearest list
   again (319-322).
3. Counter semantics: a NEAREST member branches to the nearest list BEFORE the
   tiny check (319-325), so the `tiny` counter no longer counts them (they are
   counted in the nearest list). Cosmetic; the report's numbers are consistent
   with it (tiny 0 in both dry-runs).
4. The screenshot md5 differs from the author's (5b9de976… vs 9a2b6dd5…, both
   3072054 B): my game run (15:11) is AFTER the C007 CPS edit landed on the
   kit (the two CPS frame_000.png have mtime 14:58 and sha256 1d70a9c4… /
   719445e3… = the W42.79 note's values), the author's shot (14:20) BEFORE.
   The pixel diff of the two shots is confined to bbox (344,720)-(1264,800) —
   the bottom control row where C007 baked the buttons — 12694 px (the W42.79
   note measures 12778 px in the 10 button rects). rc=0 and the census are
   identical; the save slots are byte-identical (md5 3ffb104d… for lol.101 and
   both lol.000 copies). Not a C006 matter.

## The numbers (expected vs measured)

Expected = the C006 card acceptance / the C006 report; measured = this review
on the kit (2026-12-17, `/home/vaskes/loltest/LOL`).

| what | expected | measured |
|------|----------|----------|
| state rows total | 18197 | 18197 |
| AUTOBUT.SHP rows | 244, all nearest | 244, nearest 244 |
| GAMESHP.SHP rows | 89, all nearest | 89, nearest 89 (333 of 333) |
| state by method | seedvr2 17672, nearest 525 | seedvr2 17672, nearest 525 |
| pre-run backup (reproduces the first dry-run) | AUTOBUT 240 seedvr2 + 4 nearest, GAMESHP 89 seedvr2 → 329 stale | 240 + 4, 89; seedvr2 18001, nearest 196 |
| state diff vs the backup | 329 rows of the two members, 0 outside | 658 diff lines = 329 rows × (−/+), 658 of them of the two members, 0 outside |
| exact nearest x4 | 333 of 333 equal, 0 bad | 333 of 333 equal (RGBA `tobytes()`), 0 bad; sha256_x1 333 of 333; x4 size = 4x and = the state row 333 of 333; x1 3..135 x 4..51, x4 12..540 x 16..204 |
| manifest_x4 | 23261 rows, 0 empty | 23261 rows, empty png_x4 0 |
| manifest UI rows | 337 (AUTOBUT 244, GAMESHP 89, PARCH.CPS 2, PLAYFLD.CPS 2), all 4x | 337 (244/89/2/2), not-4x 0 |
| dry-run --kind SHP | 0 to do | up to date 11768, adopted 0, stale 0, missing 0, tiny 0; model 0, nearest 0; rc=0 |
| dry-run writes nothing | — | sha256 of x4_state.tsv and manifest_x4.tsv before = after; png_x4 *.png count 36259 → 36259; no .tmp files (and by reading: run_kind returns at 400-406 before any write; main skips the CPS hook 625, save_state 630, the manifest 633) |
| forced dry-run (this review's addition) | — | `--force-members AUTOBUT.SHP GAMESHP.SHP --dry-run`: up to date 11435, nearest 333, model 0 — a forced member of the set goes to the nearest, never to the model; nothing written |
| factor 1 tree untouched | never written | 0 `*.png` newer than the pre-run state backup; the only newer file in `game/graphics/png/` is manifest_x4.tsv (14:58, the expected rebuild); 18197 png total = "the pictures of the pack: 18197" |
| game run | rc=0, the screenshot on the kit | rc=0; /tmp/pl/R006/shot.bmp 3072054 B; census PACKCENSUS 25596 / 2 / 2, PACKGEOM 22024, FONTCENSUS 3150 / 0 — identical to the report |
| the author's first dry-run log | nearest 329, up to date 11439 | /tmp/pl/C006/dry1.log: up to date 11439, stale 329, model 0, nearest 329 |
| the author's second dry-run log | 11768 up to date, 0/0 | /tmp/pl/C006/dry2.log: up to date 11768, model 0, nearest 0 |
| the author's game run | rc=0 | /tmp/pl/C006/run.rc = 0; shot.bmp 3072054 B |

## What was checked by reading

- `NEAREST_MEMBERS = frozenset({"AUTOBUT.SHP", "GAMESHP.SHP"})` — single
  source with the comment of the reason (x4_pipeline.py:98-107); the module
  docstring names the rule (37-43).
- `plan_kind`: `always_nearest = member in NEAREST_MEMBERS` (287);
  `up_methods = ("nearest",)` for the members (288) and the up-to-date test
  (293-296) — a `seedvr2` row of the two members is NOT up to date, is stale
  and is remade (the state rule).
- The missing rule: adoption excludes the members (297 `not always_nearest`) —
  a missing picture of a member is never adopted as seedvr2, it goes to the
  nearest list; for the other members the adoption is unchanged.
- The stale/missing counters and the `tiny` rule for the other members are
  unchanged (305-313, 317-318: `min(w, h) * 4 < 16 or min(w, h) < 1`).
- The routing: `always_nearest` before `tiny` (319-322) — stale, missing,
  forced or tiny alike go to the nearest; the model list never receives a
  member of the set.
- `fill_nearest`: the state row is `nearest` (337) and the reason is overridden
  for the two members (340-343).
- The dry-run path writes nothing (400-406; main 625, 630, 633) — confirmed by
  running (the hashes above).
- The README paragraph (README.md:380-387) matches the code: the single source
  `NEAREST_MEMBERS`, the state row up to date only with `nearest`, a `seedvr2`
  row stale and remade, the reason (the operator's ruling of 17.12).
- The scope: the delivery diff touches only the two SeedVR2 files and the
  report (the numstat above).

## What was checked by running (the kit, /home/vaskes/loltest/LOL)

- The state rows (awk over x4_state.tsv, current and the pre-run backup), the
  state diff (diff of the backup vs the current), the exact replication
  (PIL: 333 × `x1.resize(w*4, h*4, Image.NEAREST)` RGBA compare + sha256 of
  the factor 1 vs the state row), the manifest (python csv: rows, empty
  png_x4, the 337 UI rows 4x).
- My own dry-runs (plain and forced-members) with the before/after hashes.
- The factor 1 tree (find -newer against the pre-run backup).
- My own game run (lol.101 copied to /tmp/pl/R006/lol.000, the author's
  in.txt, `--quit-iterations=50000 --screenshot-iteration=48000`,
  LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv): rc=0, the census, the
  screenshot; the pixel diff against the author's shot.
- NOT re-run: the model path (the card does not need it; the model count is 0
  and nothing was sent to ComfyUI in any run of this review).

## The commands that reproduce

    # the branch (the gitea; the GitHub origin has no card/C006)
    cd /workspace/lol && git fetch gitea card/C006
    git diff --numstat 2400a001..FETCH_HEAD            # the delivery diff
    git diff 2400a001..FETCH_HEAD -- AssetsImprovementPipelines/SeedVR2/

    # the kit (ssh llmhost1)
    cd /home/vaskes/loltest/LOL
    # 1. the state rows (current and pre-run backup):
    awk -F'\t' 'NR>1{n++; m[$3]++;
      if(index($1,"SHP/AUTOBUT.SHP/")==1){a++; am[$3]++}
      if(index($1,"SHP/GAMESHP.SHP/")==1){g++; gm[$3]++}}
      END{printf "rows=%d\n",n; for(k in m)printf "method %s=%d\n",k,m[k];
      printf "AUTOBUT=%d",a; for(k in am)printf " %s=%d",k,am[k]; printf "\n";
      printf "GAMESHP=%d",g; for(k in gm)printf " %s=%d",k,gm[k]; printf "\n"}' \
      game/graphics/png_x4/x4_state.tsv
    # 2. the state diff vs the backup:
    diff /tmp/pl/C006/x4_state.tsv.bak game/graphics/png_x4/x4_state.tsv | grep -c '^[<>]'
    # 3. the exact replication: python3 /tmp/pl/R006/verify.py  (333/333, 0 bad)
    # 4. the dry-runs:
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py \
      --root /home/vaskes/loltest/LOL --kind SHP --dry-run
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py \
      --root /home/vaskes/loltest/LOL --kind SHP \
      --force-members AUTOBUT.SHP GAMESHP.SHP --dry-run
    # 5. the factor 1 tree:
    find game/graphics/png -name '*.png' -newer /tmp/pl/C006/x4_state.tsv.bak | wc -l
    # 6. the game run (the author's input, lol.101 -> /tmp/pl/R006/lol.000):
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=/tmp/pl/R006 --input=/tmp/pl/R006/in.txt \
      --quit-iterations=50000 --screenshot-iteration=48000 \
      --screenshot=/tmp/pl/R006/shot.bmp > /tmp/pl/R006/run.log 2>&1

## The push

The GitHub push of `card/R006` is refused in the sandbox (no GitHub credential:
/root/.git-credentials has no github entry; the C006 author met the same), so
the branch is pushed to the gitea `http://192.168.10.6:3000/vaskes/LOL.git`;
the architect can fetch it from the gitea or re-push it to the GitHub from the
stand.

## The verdict

**passed true.** The rule NEAREST_MEMBERS is in the driver with one source,
the routing and the state rule are exactly as the card asks (the two members
always nearest, a seedvr2 row stale and remade, the tiny and the missing rules
intact, the dry-run writes nothing), the README paragraph matches the code,
and every number of the report reproduced on the kit: 244 + 89 = 333 nearest
rows, 333 of 333 exact nearest x4, the manifest 23261 rows 0 empty, the
dry-run 0 to do (and 333 nearest under --force-members, model 0), the factor 1
tree untouched, the game run rc=0. No finding; four observations above, none
needs an action on this branch.