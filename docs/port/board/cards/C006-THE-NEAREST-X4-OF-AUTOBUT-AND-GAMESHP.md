# C006 — The UI integrity: the nearest x4 of AUTOBUT.SHP and GAMESHP.SHP

Lane: work (code: `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py` + the run on the kit)
Area: E data / pipelines; C the pack of the factor 4
Status: backlog
Card date: 2026-12-17, base commit: 3a2d2c8d86c23be2a7f890e3409fbf7dad2d3ba1 (the head of W42.78)

## Goal

The operator's ruling of the 17th of December 2026: the neural upscale spoils the
integrity of the UI — the buttons come out a little different each and look sloppy.
The two members that are the interface buttons and the map marks — `GAMESHP.SHP`
(89 frames, STARTUP.PAK) and `AUTOBUT.SHP` (122 frames in GENERAL.PAK and the same 122
in ENG/GENERAL.PAK) — must have the factor 4 made by the nearest neighbour, not by
the model. Teach the pipeline to always take the nearest for these two members and
re-make their pictures of the factor 4: the buttons of the pack become the hard 4x4
blocks of the 1994 pixels.

## Read first (only this)

- docs/port/board/README.md
- docs/port/context/10-KIT-RECIPES.md (the ssh to the kit, the layout)
- AssetsImprovementPipelines/SeedVR2/README.md (the driver `x4_pipeline.py`)
- docs/port/notes/W42.69-THE-PIPELINE-OF-THE-FACTOR-4.md (how the driver, the state and the nearest path work)

## Facts (measured on the kit, 2026-12-17)

- The state `game/graphics/png_x4/x4_state.tsv`: 18197 rows — CPS 136, WSA 6293,
  SHP 11768; by method: seedvr2 18001, nearest 196 (W42.69).
- `GAMESHP.SHP`: 89 rows, **all 89 method seedvr2** (sizes 8x8 .. 37x38; the buttons
  frames 74..84 are 20x20 for 74..77, 30x19 for 78, 20x17 for 79..84).
- `AUTOBUT.SHP`: 244 rows = 122 in `SHP/AUTOBUT.SHP/frame_*.png` (GENERAL.PAK) + 122 in
  `SHP/AUTOBUT.SHP/ENG_GENERAL.PAK/frame_*.png` (the same frames in ENG/GENERAL.PAK);
  **4 rows nearest** (the tiny marks, frames 7 and 9 in both containers) and **240
  seedvr2**; the sizes: 111x 13x12, 16x16, 17x16, 18x16, 32x26, 3x5, 7x4 per container.
- The rule in the driver now (`plan_kind`): a picture goes to the nearest only if it is
  tiny (`min(w, h) * 4 < 16`, the marks of the short side 1..3 px); a forced picture
  (`--force-members`) goes to the model; a state row is up to date when the sha256 of
  the factor 1 and the size match and the method is seedvr2 or nearest.
- The kit's copy of `x4_pipeline.py` is byte-identical to the repo (md5
  db62271641727f86ed088606a882b324); `tools/make_x4_manifest.py` likewise
  (b51989bff3f82656a1b46c0d393ce766); `tools/` and
  `AssetsImprovementPipelines/` of the kit are the working copies of the runs.
- The model (ComfyUI, the GPUs) is NOT needed for this card: the run is the nearest
  only.

## What to change (the repo branch `card/C006`)

- `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`:
  * the rule `NEAREST_MEMBERS = frozenset({"AUTOBUT.SHP", "GAMESHP.SHP"})` — the
    pixel-art UI: the factor 4 is ALWAYS the nearest replication (the operator's
    ruling of 17.12); the list has one source and a comment with the reason;
  * `plan_kind`: a picture whose member is in the set goes to the `nearest` list (never
    to the model) — stale, missing, forced or tiny alike; a state row of such a member
    is up to date only when its method is `nearest` (so a seedvr2 row is stale and is
    remade); the counters and the summary show it (the nearest count must be 329 on
    the first run: 240 AUTOBUT + 89 GAMESHP);
  * the README of SeedVR2: one short paragraph of the rule (the two members, the
    nearest, the reason).
- No change to the other blocks (CPS, WSA), to `tools/make_x4_manifest.py` or to the
  runtime.

## Recipe (checked by the architect for the numbers)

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

Only `--kind SHP` (never `--kind all`): the other blocks are up to date. The run writes
`game/graphics/png_x4` and rebuilds `game/graphics/png/manifest_x4.tsv`; the pack of
the factor 1 (`game/graphics/png`) is never written.

## Acceptance (numbers)

- dry-run before the run: SHP — the model **0**, the nearest **329** (240 AUTOBUT + 89
  GAMESHP), up to date 11439; the counters verbatim;
- the run: SHP — the model 0, the nearest 329, failed 0; the state saved;
- the state after the run: `AUTOBUT.SHP` 244 rows method `nearest` (both containers),
  `GAMESHP.SHP` 89 rows method `nearest` (333 rows of the 333); the state stays 18197
  rows; by method: seedvr2 17672, nearest 525 (say the exact numbers); the rows of
  CPS/WSA are not touched (the state backup diff: only the rows of the two members);
- every one of the 333 pictures of the factor 4 is the EXACT nearest replication of
  the picture of the factor 1 (`x1.resize(w*4, h*4, Image.NEAREST)`; compare the RGBA
  arrays: 333 of 333 equal, 0 bad); give the count and the size range;
- the manifest of the factor 4: 23261 rows, 0 without `png_x4`; the 337 rows of the
  four UI members (AUTOBUT 244, GAMESHP 89, PARCH 2, PLAYFLD 2) carry
  width_x4/height_x4 = 4x the factor 1;
- the second dry-run: SHP — 11768 up to date, the model 0, the nearest 0 (idempotent);
- one run of the game with the verified prefix of `lol.101`
  (`10-KIT-RECIPES` sections 3-4, `--quit-iterations=50000
  --screenshot-iteration=48000`): exit 0 and the screenshot on the kit; the census
  block tail of the run into the report (the numbers only, no image in the repo);
- the report: the diff of the pipeline (the rule), the commands, the numbers above.

## Do not touch

- `game/graphics/png` (the factor 1) — the pipeline never writes it; the 8-bit path
  and the runtime are not touched;
- any member other than AUTOBUT.SHP and GAMESHP.SHP (not a single picture of the other
  11435 of the 11768 SHP pictures); the CPS and WSA blocks; the servers (do not send
  anything to ComfyUI);
- `saves/lol.100..119` — read only, copies to `/tmp/pl/C006`;
- the board (`BOARD.md` is the architect's); no game images, saves or extracted files
  in the repository (numbers only);
- the branch is reviewed by the other Qwen worker in card R006 (the other host).

## Deliverable

- branch `card/C006` pushed to origin (if the GitHub push is blocked in the sandbox,
  push to the gitea `http://192.168.10.6:3000/vaskes/LOL.git` and say so in the
  report);
- `docs/port/board/reports/C006-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
