# M007 — THE X4-PACK VARIANT OF THE V6 CLIPS

Lane: work | Area: E
Status: delivered — Not done (operator 20.12: artifacts gone after the yuv444p fix; ticket left open — Minimax H3 generations and quality checks required)
Card date: 2026-12-20, base commit: e9e103b806d7f358e4fdf22849415738c818ce61 (main)
Worker: single Qwen4-35B-A3B worker of the architect (one card, one branch card/M007).
Wave: W42.97 (after M006/W42.96).

## Goal

The operator's ruling of 20.12: the frames baked into the v6 mp4 clips must come
from the *4 upscaled pack (`game/graphics/png_x4/WSA`), not from the factor-1
pack (`game/graphics/png`): the factor-1 pack has the visible quality the
operator can work with only after the upscale, and the pack itself needs manual
watching/bug catching. Build the x4 variant of all 296 v6 clips: same engine
pacing, same clip windows, same audio masters as v6, only the picture source is
the x4 pack (4× the native resolution). No v6 artifact is modified.

## Read first (only this)

- `docs/port/board/README.md`, `docs/port/board/TEMPLATE-REPORT.md`,
  `docs/port/context/10-KIT-RECIPES.md`
- `docs/port/board/cards/M006-THE-ENGINE-TRUTH-SOUND-REBUILD.md` (T2 pacing and
  the clip contract), `docs/port/board/reports/M006-REPORT.md` (the v6 numbers)
- `tools/kyra/v6/v6_build.py` (the v6 one-pass pipeline; reuse its functions:
  pacing, display_list, render function, ffprobe) — read only, do not edit v6.

## Facts (measured on the kit LOL.new, 2026-12-20)

- The *4 upscaled pack lives in the engine kit `LOL`, not in `LOL.new`:
  `/home/vaskes/loltest/LOL/game/graphics/png_x4/WSA/` has **296 member
  directories and 6255 member PNG frames**; the factor-1 pack
  `/home/vaskes/loltest/LOL/game/graphics/png/WSA/` has the same 296 / 6255.
  (A `find *.png` over WSA also sees 6293 files: 38 are nested duplicates under
  `WRITE3E.WSA/ENG_GENERAL.PAK/` and `WRITE4E.WSA/ENG_GENERAL.PAK/`, not member
  frames; the v6 build also used the 6255 direct member frames.) Example
  ACCEPT.WSA frame_000.png is 704×480 x4 vs 176×120 at factor 1 (4× each side).
  `game/graphics/png/manifest_x4.tsv` maps every member/frame to
  `../png_x4/WSA/<member>/frame_NNN.png` with width_x4 = 4×width, height_x4 =
  4×height. The pack is read-only; never edit it. `v6_x4.py` defaults
  `--x4-root /home/vaskes/loltest/LOL/game/graphics/png_x4/WSA` and
  `--x1-root /home/vaskes/loltest/LOL/game/graphics/png/WSA` (header-only dim
  check); output stays in `LOL.new/run/movies-v6-x4/`.
- v6 outputs on the kit: `run/movies-v6/` 296 mp4, `run/audio-v6/` 296 wav
  (44100 mono s16 masters), `run/MANIFEST-V6.tsv` 296 rows (clip_ms, video_ms,
  probe_dur_ms), `run/CLASS-V6.tsv`, `run/json-v6/`. Sum clip 1 592 640 ms; min
  64 ms, max 45 552 ms; BRIDGE1 7936 ms; 296/296 ffprobe h264+aac.
- The x4 variant must keep every v6 number: the same clip_ms per member (the
  MANIFEST-V6 values), the same audio (the audio-v6 master; no re-encode of the
  audio, no resampling — 0 rate exceptions in v6).
- **The alpha fact (operator bug report 20.12):** the x4 PNGs are RGBA and carry
  non-black RGB under transparent pixels (alpha<128). Sampled first/mid/last
  frames of all 296: **60/296 members** carry hidden non-black RGB (BARRIER
  frame 18: 27 196 hidden pixels, 1 688 red-dominant; FOG green-dominant
  sample; factor-1 pack sampled: 0). `format=yuv420p` without premultiplying
  drops alpha and exposes those squares (red/green blocks). The x4 render MUST
  premultiply over black (`format=rgba,premultiply=inplace=1,...,format=yuv420p`,
  `render_member_x4` in `v6_x4.py`); visible content is unchanged. **Even with
  alpha fixed, yuv420p smears hard red/black pixel-art edges into 2×2 chroma
  blocks** (BARRIER frame 25: yuv420p CRF0 mean abs diff 2.829, 4 260 px>40;
  yuv444p CRF10 1.022, 0 px>40): the final x4 render is H.264 High 4:4:4
  Predictive, `-pix_fmt yuv444p -profile:v high444 -crf 10 -preset slow`.
  Clips rebuilt; numbers in `M007-REPORT.md`.

## Tasks

T1 — the x4 variant build (all 296, one pass):
- Tool `tools/kyra/v6/v6_x4.py` (new; import the rendering/pacing helpers from
  `v6_build.py` or call them; do NOT modify `v6_build.py` and no v6 artifact).
  Inputs: the x4 pack frames `game/graphics/png_x4/WSA/<member>.WSA/frame_NNN.png`
  (read-only), the v6 audio masters `run/audio-v6/<member>.wav` (read-only), the
  v6 pacing (`run/json-v6/*.json` / MANIFEST-V6 clip_ms). Output:
  `run/movies-v6-x4/<member>.mp4` (296), `run/MANIFEST-V6-X4.tsv` (296 rows:
  member, status, clip_ms, video_ms, n_frames, px_x1, px_x4, probe_dur_ms,
  bytes, probe_px, sha256? optional), `run/M006-X4-SUMMARY.md`,
  `run/LISTEN-V6-X4.tsv` (the 30 LISTEN-V6 members, mp4 path pointed at the x4
  files; clip_ms filled).
- First verify the x4 pack completeness: 296 dirs; every member's x4 frame
  count equals its factor-1 frame count; every x4 frame's pixel size equals 4×
  its factor-1 size (sample all 6293 or the PNG headers; report any exception
  as a FAIL/defect, do not silently substitute factor-1 frames).
- Video: same encode contract as v6 (H.264 CRF 16 preset slow, yuv420p,
  bitexact flags, AAC 192k 44.1k mono, no -shortest); the input frames are the
  x4 PNGs (native 4× resolution), padding to even only if needed (x4 sizes are
  4× native; report). Clip duration MUST equal MANIFEST-V6 clip_ms (±1 frame
  tolerance for probe rounding); the frame display schedule and the loop/clone
  rule are the same as v6 (use the v6 display_list/pacing; no v4/v5 reuse).
- No audio regressions: the encoded audio must match the v6 audio track (same
  source wav, same t_ms, same volume; optionally verify AAC duration and one
  correlation spot-check).
- Gate T1: 296/296 mp4 built, 0 FAIL; ffprobe 296/296 h264+aac duration>0;
  `probe_dur_ms == clip_ms` of MANIFEST-V6 for all 296; Σ clip 1 592 640 ms
  unchanged; px_x4 = 4× px_x1 for all; the 6293 x4 frames verified; determinism:
  rebuild one sample (ACCEPT or BRIDGE1) twice and compare sha256; no v6 /
  v1..v5 / pack / audio-v6 files modified (compare a manifest of mtimes/sha or
  file counts before/after; state it). Report size totals (bytes) per type and
  the total.

T2 — report and commit:
- `docs/port/board/reports/M007-REPORT.md` (English, Step/Done/Gate/Not done/
  Next; numbers each line; the gate numbers, the 296/296 OK, sum, min/max,
  px_x1 vs px_x4, bytes total, determinism, the pack completeness, what was
  not measured). Commit the tool + report on `card/M007` (English one-line
  commit, numbers, ending `(Hermes, 2026-12-20)`; author/committer
  `hermes-bot <mavis-agent@llmhost2.local>`); push `git -C /workspace/wt-M007
  push gitea card/M007`; attempt origin (refused -> say it, no rewrite).
  Never push main, never merge, never edit BOARD.md. Final message 10 lines
  pointing to the report.

## Acceptance (numbers)

- x4 pack verified: 296 dirs, 6293 frames, all 4× dimensions (or exceptions
  listed).
- 296/296 movies-v6-x4 mp4, 0 FAIL, ffprobe h264+aac duration>0, Σ clip
  1 592 640 ms (equal to v6), probe_dur_ms == MANIFEST-V6 clip_ms for 296/296,
  px_x4 = 4× px_x1 for 296/296.
- determinism sample sha256 identical (1 sample rebuilt twice).
- audio-v6 masters unchanged; v1..v5/v6 untouched; pack read-only; no assets
  in the repo; guard OK (files ≤4000); hooks `.githooks`; guard before push.
- `run/MANIFEST-V6-X4.tsv` 296 rows, `run/LISTEN-V6-X4.tsv` 30 rows with
  clip_ms filled (no `?`), `run/M006-X4-SUMMARY.md`, repo `tools/kyra/v6/v6_x4.py`
  and `docs/port/board/reports/M007-REPORT.md`.

## Do not touch

- `run/movies-v6`, `run/audio-v6`, `run/json-v6`, `run/MANIFEST-V6.tsv`,
  `run/AUDIT-V6.tsv`, `run/LISTEN-V6.tsv`, `run/CLASS-V6.tsv`, `run/INVENTORY-V6.tsv`,
  `run/*V6*` files, `run/export/neural-v*`, v1..v5 — READ-ONLY. The v6 data stays
  as is; the x4 variant is a separate `run/*-v6-x4` set.
- `game/graphics/png_x4`, `game/graphics/png`, the pack, `game/audio/wav`, `port/data`,
  `game/graphics/wsa` — read-only; no game data/music in the repo; no
  screenshots/saves/images in the repo.
- kit `lolcore/`, `host/`, `port/src/`, `build-x4/`, `saves/` untouched; no saves.
- `docs/port/board/BOARD.md`, `ARCHITECT.md`, main; never push main, never merge,
  no force-push, no filter-branch, no add -f, no rm --cached, no LFS; guard
  before every push; `core.hooksPath .githooks`.
- basalt/llmhost1:8082, /opt services, cron roles, Hermes configs: not your zone.
- No `run/export`, no `movies-v7`, no per-member hand polishing; defects go on
  the list.

## Deliverable

- branch `card/M007` pushed to gitea (origin attempted; refusal stated): new
  `tools/kyra/v6/v6_x4.py` + `docs/port/board/reports/M007-REPORT.md`;
- kit `LOL.new/run/movies-v6-x4/` (296), `run/MANIFEST-V6-X4.tsv`,
  `run/LISTEN-V6-X4.tsv`, `run/M006-X4-SUMMARY.md`; no edits to v6/v1..v5.
