# RM007 — the review of M007: the x4-pack variant of the v6 clips

Status: review done (with the two operator bug-fix addenda of 20.12)
Reviewer: the architect (read-only pass over the branch and the kit artifacts;
the build itself was made by the architect directly at the operator's ruling)
Date: 2026-12-20
Verdict: **passed true** (final fix `06ae13e53`, merged `1f9c7d21f`) — the T1
numbers reproduce after both fixes (alpha premultiply + yuv444p); the operator
bug reports (red/green blocks, then artifacts still there) are root-caused in
the x4 RGBA alpha and in yuv420p chroma subsampling and both fixed (F5).

## What was reviewed

- Branch `card/M007`: commits `a36f0544c` (first x4 build), `d71395f25` (alpha
  premultiply fix), `06ae13e53` (yuv444p/CRF10 fix); merges `03531f596`,
  `2960e8897`, `1f9c7d21f`. Diff of the final fix: `tools/kyra/v6/v6_x4.py`
  (`render_member_x4`: premultiply over black + H.264 High 4:4:4 Predictive
  yuv444p CRF10), the card alpha/yuv444 fact, `M007-REPORT.md`. No lolcore/
  host/port/src, no BOARD.md diff, no game data/pack/saves/images, no v6/v1..v5
  edits; guard OK (≤ 4000 files); author/committer `hermes-bot
  <mavis-agent@llmhost2.local>`; gitea branch push OK; origin refused (no
  GitHub credentials), stated, no history rewrite.
- The *4 pack source: `/home/vaskes/loltest/LOL/game/graphics/png_x4/WSA/`,
  296 members / 6255 direct member frames (same as factor-1); 38 more pngs in
  `find` are nested duplicates `WRITE3E.WSA/ENG_GENERAL.PAK/frame_*.png` and
  `WRITE4E.WSA/ENG_GENERAL.PAK/frame_*.png` (not member frames; v6 also used
  6255). All 6255 member frames header-checked: 4× x1 sizes, 0 bad; ACCEPT
  176×120 → 704×480. Factor-1 not substituted; pack read-only.

## The numbers reproduced independently (final, yuv444p CRF10)

- `run/MANIFEST-V6-X4.tsv` 296 rows: status OK 296 / FAIL 0; pack OK 296/296;
  Σ clip **1 592 640 ms** identical to `MANIFEST-V6.tsv`; min 64 / max 45 552;
  `probe_dur_ms == clip_ms` 296/296; `px_x4 == 4× px_x1` 296/296;
  `probe_px == padded px_x4` 296/296; Σ bytes **918 069 794** (918.1 MB; alpha-
  only yuv420 was 446 062 437; original no-alpha 448 244 914). Examples:
  ACCEPT 704×480 2688 ms 1 706 422 B; BARRIER 640×460 8640 ms 2 781 634 B;
  FOG 704×480 1904 ms 2 591 982 B; BIGVIC 512×384 8608 ms 1 229 579 B;
  BRUCLIFF 512×384 18 640 ms 1 852 996 B; BRIDGE1 704×480 7936 ms 1 636 655 B;
  TALAMSCA 1280×512 45 552 ms 35 248 011 B; FIRE 1280×512 400 ms 486 494 B;
  DRA_HAND 2240 ms 498 440 B; HAG2 1440 ms 1 077 812 B.
- `run/movies-v6-x4/` 296 mp4; ffprobe 296/296 h264+aac duration>0; profile
  High 4:4:4 Predictive, pix_fmt yuv444p. Determinism ACCEPT rebuilt twice:
  sha256 `ad00d34b2cd26be4868e51518c1ee5b5e1473403f202b01c4fbb09406e37d94d`
  both times (`cmp` rc 0). Audio spot-check ACCEPT x4 vs source `ACCEPT2.wav`
  at 0 ms: correlation 0.99983 (same as v6). BARRIER r_frame_rate 125/2 = 62.5
  fps, `nb_read_frames = 540` = 8640 ms / 16 ms — no dropped frames.
- `run/LISTEN-V6-X4.tsv` 30 rows, clip_ms filled from this manifest, 0 «?»,
  mp4 paths `run/movies-v6-x4/…`. `run/M006-X4-SUMMARY.md` totals match.
- v6 untouched: `run/MANIFEST-V6.tsv` sha256
  `18547990649d75f53820530389a344ad68c50a3e42ade1eba43d81308c7a1e12` equal on
  the kit before/after; movies-v6 296, audio-v6 296.
- Moved M006 numbers (unchanged, context): 230 audible + 62 live silent + 4
  dead; 3 flagged T1 residuals FIRE/DRA_HAND/HAG2 = 1.0%, now also silent in
  the x4 variant; no T1 edit.

## Findings

**F1 (minor, docs/card fact — corrected in `a36f0544c`).** The card's first
facts said `game/graphics/png_x4/WSA` on LOL.new / 6293 frames; the x4 pack is
in the engine kit LOL (`/home/vaskes/loltest/LOL`), and the member-frame count
is 6255 (6293 includes 38 nested `ENG_GENERAL.PAK` duplicates). Card text
corrected; build used the right roots; no number changes.

**F2 (open, inherited scope — F1 of RM006).** Pacing is the v6 pacing (native
WSA delay / window); the per-frame TIM-chain display schedule is not
re-simulated. M007 changes only the frame source, so this finding stays for
the operator from RM006; it is not a regression of M007.

**F3 (open, inherited).** The 3 flagged T1 silent room members (FIRE,
DRA_HAND, HAG2, 1.0%) and HIST18B-E pre-roll clamp (F5 of RM006) are unchanged;
operator decision.

**F4 (scope of evidence).** Determinism measured for ACCEPT only (1 sample
rebuilt twice); the other 295 not individually rebuilt — «not measured»; same
bitexact path. Visual A/B (x4 vs factor-1) not measured by the tool; the
operator's manual watch is the arbiter; no per-member hand polishing.

**F5 (operator bug reports 20.12 — two causes, both fixed, closed).** Red/green
block squares; after the first fix the operator reported artifacts still there.

- **Cause 1 — hidden RGB under RGBA alpha (fixed `d71395f25`).** The x4 PNGs
  are RGBA and 60/296 sampled members carry non-black RGB under transparent
  pixels (alpha<128): 1 504 098 hidden pixels in the sample, 72 511 red, 14 120
  green; factor-1 sampled 0. BARRIER frame 18: 27 196 hidden (13.0% of
  transparent; 1 688 red); all 54 BARRIER frames 2 029 031 hidden (380 525
  red); FOG 67 889 hidden in sample, 11 913 green; PGAS 1 182 green; HAND 863;
  LITNING4 163 585. `format=yuv420p` without premultiply drops alpha and
  exposes them. Fix: `premultiply=inplace=1`; leak check after: BARRIER frame
  25 hidden pixels mean max channel 2.44 (near black), p99 46; FOG 3.61.
- **Cause 2 — yuv420p chroma grid (fixed `06ae13e53`).** With alpha fixed and
  CRF 0 lossless, yuv420p averages chroma over 2×2 blocks and smears hard
  red/black edges. BARRIER frame 25 vs alpha-composited source: direct RGB
  premultiply 0.097/0 px>40; direct yuv420p 2.829/4 260; direct yuv444p
  0.221/0; H.264 yuv420p CRF16 3.399/5 222; H.264 yuv444p CRF16 2.191/54;
  **yuv444p CRF10 1.022/0**; yuv444p CRF0 0.221/0. Fix: `format=yuv444p`,
  `-pix_fmt yuv444p -profile:v high444 -crf 10 -preset slow`; all 296 rebuilt.
  Final diff check: BARRIER f25 1.022/0 px>40 (px>20 26); FOG f18 0.472/0;
  UNBARIER 0.626/0; LITNING4 0.354/0; HAND 0.460/19; PGAS 1.306/2; MISTS3
  0.245/0.
- The remaining red aura of BARRIER is **visible content of the source RGBA**
  over black (alpha-composited frame 18/25 shows the red barrier aura/frame/
  grid), intended. The green vertical bars in the operator screenshot are a
  **UI overlay** (20 bars at the bottom of the player screenshot), not in the
  mp4. No dropped frames (BARRIER 62.5 fps, 540 frames = 8640 ms); compression
  alone was not the cause.
- Compatibility: H.264 High 4:4:4 Predictive is decoded by ffmpeg/VLC/mpv; a
  yuv420-only player may refuse → use VLC/ffplay; CRF 0 lossless is a one-line
  change if wanted.

## Verdict

**passed true** (after both fixes). x4 pack verified (296 dirs, 6255 frames, 4×
dims, alpha fact measured); 296/296 x4 mp4 OK, 0 FAIL, Σ 1 592 640 ms,
probe==clip 296/296, px_x4 4× 296/296, bytes 918 069 794; ACCEPT determinism
ad00d34b twice; audio corr 0.99983; alpha leak premultiplied; yuv420 chroma
grid replaced by yuv444p CRF10 (BARRIER f25 1.022/0 vs 2.829/4260); BARRIER
62.5 fps 540 frames; v6 untouched; guard OK; data stay on the kit
`LOL.new/run/movies-v6-x4` only.

Ticket status (operator 20.12): **delivered — Not done** (artifacts gone after
the yuv444p fix; ticket left open — **Minimax H3 generations and quality checks
required**). The technical review verdict above is unaffected.

## Sync status

gitea main `2edb4518f` (yuv444 fix merge `1f9c7d21f`, docs `2edb4518f`,
CHANGELOG 557 commits); origin push refused from the sandbox → `gh-sync-pending
2edb4518f`, origin main `2214b198a`; no history rewrite, no force push.
