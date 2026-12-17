# C006 — the report

Status: delivered
Branch: card/C006, commits 96ca529c (the rule in the driver) and 1e92e6f8 (the README); the report commit follows
Date: 2026-12-17

## What was done

The rule of the operator of the 17th of December 2026: the neural upscale spoils
the integrity of the UI, so the two pixel-art UI members — `AUTOBUT.SHP` (the
buttons of the interface, 122 frames in GENERAL.PAK and the same 122 in
ENG/GENERAL.PAK) and `GAMESHP.SHP` (the map marks, 89 frames in STARTUP.PAK) —
always take the factor 4 by the nearest neighbour, never by the model.

- `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`:
  * the single source of the rule `NEAREST_MEMBERS = frozenset({"AUTOBUT.SHP",
    "GAMESHP.SHP"})` with the comment of the reason;
  * `plan_kind`: a picture of a member of the set goes to the nearest list
    whatever it is (stale, missing, forced or tiny alike; the adoption of the
    old tree does not touch them); a state row of them is up to date only with
    the method `nearest`, so a seedvr2 row is stale and is remade;
  * `fill_nearest`: the reason of the row is the rule of the UI for the two
    members; the module docstring names the rule.
- `AssetsImprovementPipelines/SeedVR2/README.md`: one paragraph of the rule in
  the section of the rules of the blocks.
- The run on the kit: the changed driver was copied into
  `/home/vaskes/loltest/LOL/AssetsImprovementPipelines/SeedVR2/` (the backup of
  the old file and of the state in `/tmp/pl/C006/`); the pass was the nearest
  only — nothing was sent to ComfyUI, the model count is 0; the pack of the
  factor 1 (`game/graphics/png`) was not written (only `game/graphics/png_x4`
  and the rebuilt `game/graphics/png/manifest_x4.tsv`).

## The numbers

| what | expected | measured |
|------|----------|----------|
| dry-run before: SHP model | 0 | 0 |
| dry-run before: SHP nearest | 329 (240 AUTOBUT + 89 GAMESHP) | 329 (240 + 89, counted in the log) |
| dry-run before: counters | up to date 11439 | up to date 11439, adopted 0, stale 329, missing 0, tiny 0 |
| the run: SHP | model 0, nearest 329, failed 0 | model 0, nearest 329, failed 0, rc=0, the state saved |
| state after: rows | 18197 | 18197 |
| state after: AUTOBUT.SHP | 244 rows method nearest | 244 rows, all nearest |
| state after: GAMESHP.SHP | 89 rows method nearest | 89 rows, all nearest (333 of 333) |
| state after: by method | seedvr2 17672, nearest 525 | seedvr2 17672, nearest 525 |
| state diff vs the backup | only the rows of the two members | 329 rows of the two members changed, 0 outside |
| the exact nearest replication | 333 of 333 equal, 0 bad | 333 of 333 equal (RGBA arrays), 0 bad; the sizes of the factor 4: 12..540 x 16..204 |
| manifest_x4 | 23261 rows, 0 empty | 23261 rows, 0 without png_x4 |
| manifest_x4: the UI rows | 337 rows 4x of the factor 1 | 337 rows (AUTOBUT 244, GAMESHP 89, PARCH.CPS 2, PLAYFLD.CPS 2), 337 of 337 with width_x4/height_x4 = 4x |
| the second dry-run | up to date 11768, model 0, nearest 0 | up to date 11768, adopted 0, stale 0, missing 0, tiny 0; model 0, nearest 0 (idempotent) |
| the game run | exit 0, the screenshot on the kit | rc=0, the screenshot /tmp/pl/C006/shot.bmp on the kit (3 072 054 B, not in the repository) |

The census block tail of the game run (numbers only):

    PACKCENSUS: drawn out of the pack                          25596
    PACKCENSUS: the draw is not a plain one (the plot 3, the flags of the shape 0, the colour 0) 2
    PACKCENSUS: the size of the figure is not the size of the shape 2
    PACKGEOM: the figures drawn by the path of the geometry: 22024
    FONTCENSUS: the glyphs out of the atlas of the port: 3150, the glyphs out of the font of 1994: 0
    FDTCENSUS: the list of the files of the game out of the data of the port: 1, the list of the files of the game out of the file of 1994: 0
    TIMCENSUS: the cinematics out of the data of the port: 1, the cinematics out of the file of 1994: 0

## The commands that reproduce

    ssh llmhost1
    mkdir -p /tmp/pl/C006
    cd /home/vaskes/loltest/LOL
    cp AssetsImprovementPipelines/SeedVR2/x4_pipeline.py /tmp/pl/C006/x4_pipeline.py.bak
    cp game/graphics/png_x4/x4_state.tsv /tmp/pl/C006/x4_state.tsv.bak
    # scp the changed x4_pipeline.py from the sandbox into
    # /home/vaskes/loltest/LOL/AssetsImprovementPipelines/SeedVR2/x4_pipeline.py
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py --root /home/vaskes/loltest/LOL --kind SHP --dry-run
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py --root /home/vaskes/loltest/LOL --kind SHP
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py --root /home/vaskes/loltest/LOL --kind SHP --dry-run
    # the verification (the state, the exact nearest replication, the manifest):
    # python3 /tmp/pl/C006/verify.py  (the script of this card, numbers only)
    # the game check (the verified input of the portal run, lol.101 copied to
    # /tmp/pl/C006/lol.000):
    cd /home/vaskes/loltest/LOL
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    D=/tmp/pl/C006
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=$D --input=$D/in.txt \
      --quit-iterations=50000 --screenshot-iteration=48000 --screenshot=$D/shot.bmp \
      > $D/run.log 2>&1

## The files changed

- `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py` (the rule, the routing,
  the reason, the docstring)
- `AssetsImprovementPipelines/SeedVR2/README.md` (the paragraph of the rule)
- `docs/port/board/reports/C006-REPORT.md` (this report)

Nothing else: no CPS, no WSA, no other member of the SHP (the other 11435 of
the 11768 pictures were not touched — the diff of the state is 0 rows outside
the two members), no runtime, no `tools/make_x4_manifest.py`, no `BOARD.md`.

## The verdict / the finding

Delivered: the rule is in the driver with one source, the run on the kit
remade the 329 pictures of the two members by the nearest neighbour (the model
0, nothing sent to ComfyUI), every one of the 333 pictures of the factor 4 is
the exact nearest replication of the 1994 pixels (333 of 333), the state and
the manifest are consistent, the run is idempotent and the game runs with the
pack of the factor 4 (rc=0). No finding.

## The push

The GitHub push is refused in the sandbox (`could not read Username for
'https://github.com'`), so the branch `card/C006` is pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` (the card names this way out);
the architect can fetch it from the gitea or re-push it to the GitHub from
the stand.

## Open questions and next steps

- The review of the branch is the card R006 (the other Qwen worker).
- The dependent card C007 (the baked controls of PLAYFLD.CPS and PARCH.CPS
  with the nearest x4 sprites) can be built on this rule: the two members of
  this card are already the nearest x4 of the 1994 pixels.