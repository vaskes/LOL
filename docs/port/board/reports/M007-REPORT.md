# M007-REPORT — THE X4-PACK VARIANT OF THE V6 CLIPS (alpha + yuv444 fixes)

Branch: `card/M007`, base `007e29d061d4fbfd0b0f089a0f104da1e4df5ac2` (main).
Tool: `tools/kyra/v6/v6_x4.py`. Kit: `llmhost1:/home/vaskes/loltest/LOL.new`
(data/output) and `/home/vaskes/loltest/LOL` (the *4 pack, read-only). Date
2026-12-20. Card: `docs/port/board/cards/M007-THE-X4-PACK-VARIANT-OF-THE-V6-CLIPS.md`.

## Step / Done / Gate / Not done / Next

| step | done | gate | not done | next |
|---|---|---|---|---|
| T1 x4 build | yes | 296/296 OK, 0 FAIL | — | architect review |
| T2 report/tools | yes | report + tool committed; push card/M007 | — | merge W42.97 |
| operator bug report #1 (red/green blocks) | alpha leak fixed (`d71395f25` premultiply) | hidden leak check | — | operator |
| operator bug report #2 (artifacts still there) | yuv420 chroma fixed (`06ae13e53` yuv444p CRF10 + rebuild) | diff vs source measured | — | — |
| operator listening | operator 20.12: **artifacts gone** | accepted | manual watch of all 296 still open | Minimax H3 generations + quality checks |
| ticket | **Not done** (operator 20.12) | ticket left open | **Minimax H3 generations and quality checks required** | Minimax H3 generations + quality checks |

## What was built

- All 296 WSA clips rebuilt from the **`*4` upscaled pack** frames
  `/home/vaskes/loltest/LOL/game/graphics/png_x4/WSA/<member>.WSA/frame_NNN.png`
  into `run/movies-v6-x4/<member>.mp4` (296 files), same engine pacing, same
  clip_ms and same v6 audio masters `run/audio-v6/<member>.wav` (read-only).
  The RGBA frames are **premultiplied over black** (`format=rgba,premultiply=
  inplace=1,...`) and encoded as **H.264 High 4:4:4 Predictive (`yuv444p`,
  CRF 10, preset slow, AAC 192k 44.1k mono)**. No v6 artifact, no v1..v5
  artifact, no pack file was modified: `run/MANIFEST-V6.tsv` sha256
  `18547990649d75f53820530389a344ad68c50a3e42ade1eba43d81308c7a1e12` equal
  before/after; `movies-v6` 296, `audio-v6` 296 untouched.
- New outputs on the kit: `run/MANIFEST-V6-X4.tsv` (296 rows + header),
  `run/M006-X4-SUMMARY.md`, `run/LISTEN-V6-X4.tsv` (30 rows + header, same
  listener members as LISTEN-V6, mp4 path `run/movies-v6-x4/<member>.mp4`,
  clip_ms filled, 0 «?»), `run/movies-v6-x4/` 296 mp4.
- Pack check (header-only): the x4 pack has 296 member dirs and **6255 member
  frames**, the same as the factor-1 pack; every verified x4 frame is **4× its
  factor-1 size** (6255/6255, 0 bad); `find *.png` also sees 6293 files because
  38 are nested duplicates under `WRITE3E.WSA/ENG_GENERAL.PAK/` and
  `WRITE4E.WSA/ENG_GENERAL.PAK/` (not member frames; v6 also used the 6255
  direct frames). Pack bad: 0 members.

## The red/green block bug (operator reports of 20.12) — two causes, both fixed

**Cause 1 — hidden RGB under the RGBA alpha (fixed by premultiply, `d71395f25`).**
The x4 PNGs are RGBA and carry non-black RGB under transparent pixels
(alpha<128). Sampled first/mid/last frames of all 296: **60/296 members** carry
hidden non-black RGB (1 504 098 pixels in the sample; 72 511 red-dominant,
14 120 green-dominant); the factor-1 pack sampled the same way has **0**. E.g.
BARRIER frame 18: 27 196 hidden non-black pixels (13.0% of transparent),
1 688 red-dominant; all 54 BARRIER frames 2 029 031 hidden (380 525 red);
FOG 67 889 hidden in the sample, 11 913 green-dominant; PGAS 1 182 green; HAND
863 green; LITNING4 163 585 hidden. `format=yuv420p` without premultiplying
drops alpha and exposes those squares. Fix: `premultiply=inplace=1` (transparent
pixels become black, visible content unchanged). Leak check after premultiply:
BARRIER frame 25 hidden pixels output mean max channel 2.44 (near black), p99 46
(H.264 ringing); FOG frame 18 hidden mean 3.61 — hidden RGB no longer shown.

**Cause 2 — yuv420p chroma subsampling (found after the operator still saw
artifacts; fixed by yuv444p, this commit).** Even with alpha fixed and CRF 0
(lossless), yuv420p averages chroma over 2×2 blocks and smears hard red/black
pixel-art edges into square chroma patches. Measured on BARRIER frame 25
(alpha-composited source reference, mean abs diff / pixels >40):

| encoding | mean abs diff (0–255) | px>40 | px>80 |
|---|---|---|---|
| direct RGB premultiply (PNG) | 0.097 | 0 | 0 |
| direct yuv420p premultiply (PNG) | 2.829 | 4 260 | 3 |
| direct yuv444p premultiply (PNG) | 0.221 | 0 | 0 |
| H.264 yuv420p CRF 0 | 2.829 | 4 260 | 3 |
| H.264 yuv420p CRF 16 (previous x4) | 3.399 | 5 222 | 25 |
| H.264 yuv444p CRF 16 | 2.191 | 54 | 0 |
| **H.264 yuv444p CRF 10 (final)** | **1.022** | **0** | **0** |
| H.264 yuv444p CRF 0 | 0.221 | 0 | 0 |

So the residual squares were **not** an alpha leak anymore and **not** x264
loss at CRF16 alone: they were the 4:2:0 chroma grid. Fix: `format=yuv444p`,
`-pix_fmt yuv444p -profile:v high444 -crf 10 -preset slow` in
`render_member_x4`; all 296 clips rebuilt. Leak/diff check on the final clips
(vs alpha-composited source): BARRIER frame 25 mean **1.022**, px>40 **0**,
px>20 26; FOG frame 18 mean **0.472**, px>40 0; UNBARIER 0.626 / 0; LITNING4
0.354 / 0; HAND 0.460 / 19; PGAS 1.306 / 2; MISTS3 0.245 / 0. The remaining
red aura of BARRIER is **visible content of the source RGBA** over black (the
alpha-composited source frame 18/25 shows the red barrier aura/frame/grid);
intended, not an artifact. The green vertical bars in the operator screenshot
are a **UI overlay** (20 bars at the bottom of the player screenshot), not in
the mp4.
- **No dropped frames**: BARRIER encodes constant **62.5 fps** (125/2),
  `nb_read_frames = 540` = 8640 ms / 16 ms; the 16 ms tick grid is kept and the
  encoder repeats the native-delay frames; no 24 fps rewrite.
- **Compatibility note**: H.264 High 4:4:4 Predictive (yuv444p) is decoded by
  ffmpeg/VLC/mpv; a player that only decodes yuv420p H.264 may refuse it — use
  VLC/ffplay for these clips (the 4:2:0 grid was the artifact source). CRF 10
  is near-lossless (no pixel >40 from source on the sampled frames); CRF 0
  (lossless yuv444p, mean 0.221) is available by a one-line change if wanted.

## The numbers (final, after the yuv444p fix)

| metric | v6 | v6-x4 (final) |
|---|---|---|
| members | 296 | **296** |
| OK / FAIL | 296 / 0 | **296 / 0** |
| Σ clip durations | 1 592 640 ms | **1 592 640 ms** (identical) |
| clip min / max | 64 / 45 552 ms | **64 / 45 552 ms** (identical) |
| probe duration == clip (all) | 296 | **296** (0 mismatch) |
| ffprobe h264+aac duration>0 | 296 | **296** (profile High 4:4:4 Predictive, pix_fmt yuv444p) |
| Σ output bytes | — | **918 069 794 B (918.1 MB)** (alpha-only yuv420 CRF16 was 446 062 437 B) |
| px_x4 == 4× px_x1 (all WSA) | — | **296/296** (0 bad) |
| probe px == padded px_x4 | — | **296/296** (0 mismatch) |
| pack members OK | — | **296/296** (6255 x1 = 6255 x4 frames, 4× dims) |
| audio v6 masters used | 296 | **296** (read-only; no audio re-encode) |

Examples (px_x1 → px_x4, clip, bytes, sha256 prefix; final yuv444p CRF10):

- ACCEPT: 176×120 → **704×480**, 2688 ms, 1 706 422 B, ad00d34b…
- BARRIER: 160×115 → **640×460**, 8640 ms, 2 781 634 B, 1ad1fe6c…
- FOG: 176×120 → **704×480**, 1904 ms, 2 591 982 B, 80880882…
- BIGVIC: 128×96 → **512×384**, 8608 ms, 1 229 579 B, 47e1ef5c…
- BRUCLIFF: 128×96 → **512×384**, 18 640 ms, 1 852 996 B, 32046878…
- BRIDGE1: 176×120 → **704×480**, 7936 ms (room animation, unchanged),
  1 636 655 B, 665f9262…
- TALAMSCA: 320×128 → **1280×512**, 45 552 ms, 35 248 011 B, 79620fbe…
- FIRE: 1280×512, 400 ms, 486 494 B; DRA_HAND: 1280×512, 2240 ms,
  498 440 B; HAG2: 704×480, 1440 ms, 1 077 812 B — the 3 flagged silent T1
  cases stay silent in x4 (0 events; T1 not edited).
- Per-type counts unchanged: scene-indoor 88, portrait-dialogue 44, engine-spell
  43, prologue-history 29, tim-op2-bound 26, intro-sequence 24, cinematic-tim
  20, ambient-silent 16, other-dead 4, sfx-scene 2 = 296.

## Determinism and audio

- ACCEPT rebuilt twice: sha256
  `ad00d34b2cd26be4868e51518c1ee5b5e1473403f202b01c4fbb09406e37d94d` both times
  (`cmp` rc 0). Other 295 members not individually rebuilt — same bitexact
  `render_member_x4` path — «not measured».
- Audio spot-check ACCEPT x4 decoded vs source `sfx/voc.pak/ACCEPT2.wav` at
  0 ms: correlation **0.99983** (same as v6). All 296 audio-v6 masters are
  44100 Hz mono s16le; 0 resampling exceptions (inherited from v6).

## Commands (reproduce)

    # tool in /tmp/pl/M007 on the kit:
    python3 v6_x4.py --kit /home/vaskes/loltest/LOL.new
    # -> built 296/296 OK; pack_bad 0; frames x1=6255 x4=6255; bytes=918069794;
    #    px_mismatch=0; duration_mismatch=0; missing_audio=0
    python3 v6_x4.py --kit /home/vaskes/loltest/LOL.new --only ACCEPT
    sha256sum run/movies-v6-x4/ACCEPT.mp4   # == ad00d34b…7d94d (twice)
    ffprobe -count_frames -select_streams v:0 -show_entries \
      stream=codec_name,profile,pix_fmt,r_frame_rate,nb_read_frames \
      run/movies-v6-x4/BARRIER.mp4
    # h264 High 4:4:4 Predictive yuv444p 125/2 540 frames (8640/16)

## What was not measured (not measured)

- The operator's manual watch of all 296 x4 clips — not measured; the 30
  LISTEN-V6-X4 rows are the starting list.
- Determinism of the other 295 members individually — «not measured» (ACCEPT twice,
  same code path).
- Frame-by-frame A/B of every frame x4 vs factor-1 — sampled hidden-heavy/red
  frames measured (above); the operator reviews.
- Per-frame TIM-chain display schedule vs the native WSA delay — inherited from
  v6/M006 F1 (pacing is the v6 pacing; x4 changes only the frame source), not
  re-opened here.
- **Minimax H3 generations and quality checks — required by the operator
  20.12; NOT done (ticket left open, status Not done).** The operator confirmed
  the red/green artifacts are gone after the yuv444p rebuild; the remaining
  work is the Minimax H3 generations and the quality checks.
- Playback of H.264 High 4:4:4 in arbitrary players — not tested; ffmpeg/VLC/
  mpv decode it; the 4:2:0 grid was the artifact source.

## Git

- `card/M007`: first commit `a36f0544c`; alpha fix `d71395f25`; this yuv444p
  fix commit (this report update + `v6_x4.py` yuv444p/CRF10) on the same
  branch; merged main; author/committer `hermes-bot <mavis-agent@llmhost2.local>`;
  English one-line, numbers, ending `(Hermes, 2026-12-20)`. Push card/M007;
  origin refused from the sandbox (no GitHub credentials) — stated; no history
  rewrite; no main push from the worker, no merge, BOARD.md untouched; guard
  before push (files ≤ 4000).
