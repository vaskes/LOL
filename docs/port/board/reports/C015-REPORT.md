# C015 — the report: HIST27.CPS, the sepia is broken again

Status: delivered
Branch: card/C015, commit 2a65db40 (the fix and the first version of the
report; the header line is completed by the docs commit after it)
Date: 2026-12-17
Push: the GitHub push was refused in the sandbox ("could not read Username
for 'https://github.com'"), the branch was pushed to gitea instead:
`git push http://192.168.10.6:3000/vaskes/LOL.git card/C015` —
`* [new branch] card/C015 -> card/C015`.

## What was done

The operator (17.12): "HIST27.CPS — the palette is broken again — your fix
was not saved". Measured on the kit (both packs and the table):

* the base pack `game/graphics/png/CPS/HIST27.CPS/frame_000.png` is the
  sepia of W42.66 (sha `c6c12220…`, 19139 B) and the table
  `port/data/pack-palettes.json` carries the new palette for both members of
  the page (`37ff1a60…`) — the rule of the wave was NOT lost on the base side;
* the x4 tree `game/graphics/png_x4` — the tree the game runs with
  (`LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`) — held the STALE
  picture: made 13.12 22:51 of the pre-fix (broken) base picture, sha
  `5d2287e3…`, 4440 cyan-ish pixels (r<90, g>150, b>130), 797 within
  tolerance 24 of `(0,222,190)` — the broken palette of the W42.66 analysis;
* the state row of that picture (`x4_state.tsv` row 64) claimed the NEW base
  sha `c6c12220…` with method seedvr2 and the time 2026-12-16 20:14:55 — a
  row that says "up to date" over a picture that was not made of the picture
  it names. 17544 of the 18198 rows carry that same time: the whole tree was
  adopted at 20:14:55, three hours AFTER the sepia re-bake of 19:39.

**The cause (named):** the adoption of `x4_pipeline.py`. The state file was
not there at the run of 16.12 20:14:55 (the x4 tree of 13.12 predates the
state file); the adoption takes every picture whose size is right as the
picture of the CURRENT base picture and stamps the current base sha over it
— judging only the size, blind to the fact that the x4 picture is older
than the base picture it was taken for. The stale tree of 13.12 (with the
broken HIST27 picture) was thus laundered into "up to date" and the old
colours stayed in the pack the game runs for ever. A dry run of the fixed
pipeline confirmed the laundered row still plans "up to date" (136/136 CPS):
a row laundered before the fix carries no provenance and needs the
documented `--force-members`.

The fix (idempotent documented bake, both packs + the table):

1. `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py` — the adoption
   refuses a picture of the factor 4 that is older than its picture of the
   factor 1 (`predates_source`, mtime comparison); such a picture counts as
   stale and is made again. The honest bootstrap (x4 tree newer than the
   pack) is adopted as before. Synthetic test on the kit
   (`/tmp/pl/C015/synth`, one CPS, no state file, x4 picture older than the
   base): OLD pipeline → adopted 1 (the hole); FIXED → adopted 0, stale 1,
   to the model 1; FIXED with the x4 picture newer → adopted 1 (the
   bootstrap keeps working).
2. `tools/graphics/build_pack_colours.py` — the bake is idempotent:
   `write_if_changed` — a picture (or the manifest, the table of the
   palettes, the summary) that is already on disk with the same bytes is not
   written again; the run prints "the pictures: N written, M already there
   with the same bytes". The old bake rewrote all the pictures on every run:
   a second bake was not a no-op and the order of the two trees (the proof
   the adoption gate now reads) was churned on every bake.

The kit re-bake (what was stale: the 1 x4 picture; the base picture and the
table were already new): the pipeline `--kind CPS --force-members
HIST27.CPS` (the fixed tool copied to `/tmp/pl/C015/`, the kit tree's
`lolcore/host/build-x4/port/src` untouched): the model remade the picture in
26 s, rc=0, 0 problems; the UI CPS hook idempotent (0 px written, the shas
of PLAYFLD/PARCH unchanged); the state row now truthful (sha `c6c12220…`,
time 2026-12-17 18:33:33). The old picture and the old state file are kept
in `/tmp/pl/C015/backup/`.

The history scene run (page 29 / HIST27) was NOT done — the budget of the
card went into the cause, the fix and the gates; the pixel evidence for the
scene is the census of the x4 picture below (the scene draws exactly that
picture through `manifest_x4`): the cyan of the broken palette is 0.

## The numbers

| what | expected | measured |
|------|----------|----------|
| base `CPS/HIST27.CPS/frame_000.png` (kit) | sha `c6c12220…`, 19139 B | `c6c12220a99527d02e4ca0ae101a305415709c8c240d97fb2115a74a3f2adfed`, 19139 B (was already new — not re-baked) |
| x4 picture, old (backed up) | the broken palette | `5d2287e3…`, 1280x512: exact (0,222,190) 0, near tol24 797, cyan-ish 4440, warm 642504/655360 |
| x4 picture, new (kit) | sepia, no cyan | `96eb0e28cae7c3804515b33a49808cdb93ed79cce060b1110dbcd8b16c0ab7cb`, 1280x512, 998333 B: exact 0, near tol24 0, cyan-ish 0, warm 613332/655360 |
| palette table, HIST27 (kit) | `37ff1a60…` | `37ff1a605b8b764d` for `HIST27.CPS` and `HIST27.CPS@ENG/HISTORY.PAK` (was already new) |
| `check_pack_manifest.py` | 0 changed | 18197 pictures: 0 missing, 0 extra, 0 changed, rc=0 |
| `check_pack_palettes.py` | 0 problems | 6343 pictures checked, 0 problems, rc=0 (with `--backgrounds`; without it the gate reports 2960 size artefacts — see below) |
| second pipeline run (CPS) | nothing to do | 136 up to date, 0 stale, 0 adopted, to the model 0 |
| adoption gate, synthetic | old adopts / fixed refuses | old: adopted 1; fixed: adopted 0, stale 1, model 1; fixed + honest tree: adopted 1 |
| documented bake, test dir (`/tmp/pl/C015/pack_test`) | sepia reproduced | 521 members, 18197 PNGs, 0 errors; HIST27 `c6c12220…` 19139 B; table `37ff1a60…`; the sha column of the manifest equals the kit pack: 18197 rows, 0 differ |
| second bake (idempotent) | writes nothing | bake2 (same `--out`): "the pictures: 0 written, 15318 already there with the same bytes", 521 members, 18197 PNGs, 0 errors; bake1 in the fresh dir wrote 15318 member pictures + 2879 composites = 18197, 0 identical |
| history scene run | screenshot + census | NOT DONE (budget); the x4 picture census above is the pixel evidence |

## The commands that reproduce

    # the kit, /tmp/pl/C015 (the fixed tools of the branch; the kit tree untouched)
    ssh llmhost1
    cd /home/vaskes/loltest/LOL

    # 1. the state before (read-only)
    sha256sum game/graphics/png/CPS/HIST27.CPS/frame_000.png \
              game/graphics/png_x4/CPS/HIST27.CPS/frame_000.png   # old: 5d2287e3…
    grep HIST27 game/graphics/png_x4/x4_state.tsv                 # the laundered row

    # 2. the synthetic adoption test (old vs fixed)
    bash /tmp/pl/C015/synth.sh          # on the kit; /tmp/pl/C015/synth root

    # 3. the repair of the kit (backup first, then the pipeline)
    cp game/graphics/png_x4/CPS/HIST27.CPS/frame_000.png /tmp/pl/C015/backup/HIST27_x4_OLD_frame_000.png
    cp game/graphics/png_x4/x4_state.tsv /tmp/pl/C015/backup/x4_state.tsv.bak
    python3 /tmp/pl/C015/x4_pipeline.py --root /home/vaskes/loltest/LOL \
        --kind CPS --force-members HIST27.CPS --no-manifest --log /tmp/pl/C015/x4run.log

    # 4. the gates (read-only on the kit)
    python3 /tmp/pl/C015/gates/check_pack_manifest.py \
        --manifest docs/port/acceptance/pack/manifest.tsv --pack game/graphics/png
    PYTHONPATH=/tmp/pl/C015/tools/graphics python3 /tmp/pl/C015/gates/check_pack_palettes.py \
        --pak-dir game/_iso/DATA --extra-pak-dir game/_iso/DATA/ENG --tim port/data/tim.json \
        --backgrounds docs/port/census/scenes/backgrounds.tsv \
        --pack game/graphics/png --palettes port/data/pack-palettes.json

    # 5. the idempotency of the documented bake (test dirs, the kit pack untouched)
    python3 /tmp/pl/C015/tools/graphics/build_pack_colours.py \
        --pak-dir game/_iso/DATA --extra-pak-dir game/_iso/DATA/ENG \
        --keys docs/port/census/scenes/palette-keys.tsv \
        --palette-dir docs/port/census/palettes --tim port/data/tim.json \
        --scenes docs/port/census/scenes/backgrounds.tsv \
        --out /tmp/pl/C015/pack_test --palettes-out /tmp/pl/C015/pack_test_palettes.json
    # twice: bake1 wrote 15318 member pictures + 2879 composites, 0 errors;
    # bake2 (same --out) must write 0 pictures ("the pictures: 0 written, …").

## The files changed

* `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py` — the adoption gate
  (`predates_source`) + the docstring of the state rule;
* `tools/graphics/build_pack_colours.py` — `write_if_changed` (pictures,
  manifest, table, summary), the written/identical counters, the run line;
* `docs/port/notes/W42.66-THE-SEPIA-OF-HIST27.md` — the section "The hole of
  the adoption (the card C015)";
* `docs/port/board/reports/C015-REPORT.md` — this report.

## The verdict / the finding

* The sepia rule of W42.66 was never lost: the base pack and the palette
  table on the kit are new (measured above); the table has a single writer
  (`build_pack_colours.py`; `build_port_assets.py` calls it) — no second
  bake path writes the table without `sepia_palette`.
* The fix was lost in the x4 tree through the adoption of `x4_pipeline.py`
  (no state file at the bootstrap run of 16.12 20:14:55 → the whole tree of
  13.12 stamped with the shas of the post-re-bake pack). Fixed: the adoption
  refuses an x4 picture older than its base picture; the bake is idempotent
  so the order of the two trees keeps its proof.
* The gates pass on the kit: `check_pack_manifest` 0/0/0, `check_pack_palettes`
  0 problems. Caveat of the gate invocation: `check_pack_palettes.py` WITHOUT
  `--backgrounds` reports 2960 "size of the picture is not the size of the
  frame" artefacts (the sizes of the pictures are computed without the table
  of the scenes) — the documented invocation (HANDOVER §11.2, with
  `--backgrounds`) is the one that measures the pack: 0 problems, rc=0.
* The kit tree's own `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py` (and
  `tools/`) are the pre-fix versions (kit tree at 64293b971): until the
  branch is merged and the kit tree updated, a pipeline run from the kit tree
  still carries the adoption hole — run the x4 pipeline from a fresh clone
  (the recipe §7) until then.
* The x4 state file was rewritten at 17.12 14:58 by a run I did not see (the
  mtime; the rows carry the times of 16.12 20:14:55 and of 16–17.12): the
  provenance of that run is unknown to me; the HIST27 row it left is the
  laundered one, now remade.

## Open questions and next steps

* The architect: merge `card/C015`, update the kit tree's tools (the
  pre-fix pipeline is on the kit tree), and re-run the x4 pipeline from a
  fresh clone after the merge.
* The history scene screenshot (page 29 / HIST27): not measured in this
  card (budget) — a follow-up card can run the menu item "Lore of the Lands"
  (`sequences_lol.cpp`, selection 2) with a virtual-clock run and the census
  of the screen; the pack-side evidence (the x4 picture census, 0 cyan) is
  in this report.
* The W42.66 note counted 18198 pictures / 23262 manifest rows; the kit pack
  now holds 18197 pictures / 23261 rows (measured by the gates and by the
  test bake): one picture of the W42.66 count is gone from the kit pack
  (the pack matches the reference of the repo byte for byte, so this is a
  count of the wave, not a loss of the pack) — the architect may want the
  note corrected when the branch is merged.
* The test bake's table (main 669e1bfe) counts 263 palettes / 978 members
  against the 258 / 979 of the W42.66 bake: the table of the kit was baked
  with the tools of 16.12 and the palette rules of the waves after it moved
  on main — the images are unchanged (the sha column of the manifest equals
  the kit pack, 0 differ), so a re-bake of the kit from main would update
  the table beyond the tool_commit column; the kit table passes the gates
  as it is and was left untouched by this card.