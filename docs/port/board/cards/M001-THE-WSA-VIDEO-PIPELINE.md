# M001 — THE WSA VIDEO PIPELINE (v1)

- Executor: Worker M001 (Qwen4@workstation route via Hermes dispatch, later QwenFlash@llmhost1 pattern)
- Dispatched: 2026-12-18 ~03:30 UTC; tickets: docs/media/board/cards/ (this file, appendix)
- Status: **SUPERSEDED** — operator rejected the batch after listening (BIGVIC.WSA.mp4
  wrong audio track; BOAT.WSA.mp4 no audio). Root causes (measured): incomplete TIM
  opcode coverage (v1 tim_voices.py walked only 0x02/0x03/0x08/0x09/0x0A/0x15; BOAT.TIM
  uses 24/23/25/6 — undecoded), sequential gluing instead of frame timing (build_audio
  seq_cursor), 41/296 json with duration_ms=0 ungated, 6 empty-file bindings, and
  structural-only acceptance.
- Architect validation at the time: structural PASSED (296/296 probe-clean) — missed the
  semantics; lesson recorded in skills (structure is not acceptance).

---

## Appendix: original ticket (RU)

# TICKETS: WSA → videos for neural processing

**Executor**: Worker M001 (Hermes gateway session, dispatch_new.py on workstation),
provider QwenFlash@llmhost1, budget 14400 s / 250 turns. **Architect**:
lands-of-lore-port (Hermes). **Date**: 2026-12-18 ~03:30 UTC. **Deadline**: by morning;
report to the operator after each ticket (progress is visible in the UI of the Hermes session M001).

## 0. Goal

From the game's raw data — verified video clips (mp4) and clean audio for each of the
296 WSA movies, packaged for neural processing. Currently: JSON metadata is collected,
but video is not assembled and sound does not play.

## 1. Verified context (facts, measured 2026-12-18; discrepancies — write to the report, do not silently fix)

Tree: `ROOT = /home/vaskes/loltest/LOL.new`.

- **Raw WSA**: 2251 files in `ROOT/extracted/data/*.pak` (raw, offset table at the
  beginning; DO NOT change). Engine video decoder — `lolcore/game/graphics/wsamovie.cpp`
  (790 lines, WSAMovie_v1/v2, decodeFrame4/decodeFrameDelta, WF_XOR) — frames only.
  Whether WSA has an audio track — NOT checked (decided by T0).
- **Metadata**: `ROOT/game/graphics/wsa/<MEMBER>.json` — 296 files. Schema
  (measured on ACCEPT.WSA.json): top level `{delay_source, duration_ms, folder,
  frame_delay_ticks: 10, frames: 12, height, member, scenes[], sounds[], tick_ms: 16,
  width}`; `scenes[]` = `{background (CPS), palette, script, x, y, duration_ms,
  frame_delay_ms, tracks[]}`; `sounds[]` = `{file ("sfx/voc.pak/ACCEPT2.wav" —
  path relative to game/audio/wav), name, duration_ms, track}`.
- **Frames**: `ROOT/game/graphics/png/WSA/<MEMBER>/frame_NNN.png` — 296 directories.
  Composites `<MEMBER>@<BACKGROUND>@<x>x<y>` — **0 (zero)**; they are required by
  bake_animation.sh ("make the pack with: bash tools/kyra/run_port.sh pack").
- **Audio**: `ROOT/game/audio/wav/{voice,sfx,music}` — 5763 wav (pcm_s16le, 44100 Hz,
  mono), `index.tsv` — 5476 lines. Audio assets are in place; ACCEPT2.wav exists.
- **Builder**: `ROOT/tools/kyra/bake_animation.sh <MEMBER> [out]` — bugs found by
  reading the code on 18.12:
  1. reads `frame_delay_ms` from the top level of JSON — it is NOT there (it is in `scenes[]`)
     → always fallback 160 ms;
  2. `scale=640:400` fixed — distorts proportions (frames, e.g., 176×120);
  3. one member per call, no batch;
  4. `ROOT/run/` — 0 mp4;
  5. `-shortest` cuts audio or video.
- **Operator decision (2026-12-18)**: (1) JSON export code (wsa_metadata.py)
  "does it sloppily: sound is missing in many places, although it exists in the game" → T3
  includes an audio coverage audit and export fix; (2) keep asset quality at the maximum
  possible level → native resolutions, masters without resampling,
  maximum encoding quality.
- `ROOT/bin` is empty; `run_port.sh pack` may require a built bin/lolcore
  (`tools/build.sh`). T1 fallback — composites in pure Python (recipe in T1).
- Tools: ffmpeg/ffprobe 8.0.1 ✓, python3 ✓.
- Provenance of the png tree: `ROOT/game/graphics/png/manifest.tsv` (tool
  `build_pack_colours.py`, commit 17da676b...). Scene/movie logic: functions
  `movies_of_pack`, `scenes_of_census`, `cinematic_members` in
  `ROOT/tools/graphics/wsa_metadata.py` (482 lines).
- Mirror of tools — gitea repository `vaskes/LOL` (tools/graphics/wsa_metadata.py is there
  present). Integration of results into the repo — later, by a separate operator command.

## 2. Prohibitions

- Basalt (`:8082`) — prod: do not restart, do not load. Do not touch `/opt/*` services and
  Mikrotik.
- `extracted/` (raw) and `game/audio/wav` (finished audio) — read-only. Put your results
  in `run/` and `export/`.
- No git commit/push to gitea.
- Gate failed — stop at the ticket and report; do not bypass.
- Did not measure — write that in the report; do not invent numbers.
- Do not degrade source assets (extracted/, game/audio/wav, frames): masters
 remain unchanged, derivatives — at maximum quality.

## T0. Audit and repro (gate for T1–T5)

1. Inventory: 2251 WSA by pack; of these 296 have json. Group the rest by
   names/sizes (hypothesis: audio-WSA, not movies) — numbers only.
2. WSA format: hexdump of 5 files of different types (ACCEPT.WSA and SNOW.WSA from pak,
   RICHARD3.WSA, GASEXP2.WSA, THRNDOOR.WSA): offset table, block sizes;
   compare with parsing in wsamovie.cpp. **Answer: does WSA have an audio track or
   is it video-only** (whether to fix sound decoding or only mux depends on this).
3. Repro of the current failure: `bash tools/kyra/bake_animation.sh ACCEPT.WSA` → exact
   error; `bash tools/kyra/run_port.sh pack` → what it requires (bin?).
4. spot-check json quality (10 files): frames vs scenes/parts, sounds[].duration_ms
   vs duration_ms, tracks — record discrepancies.

**Deliverable**: `ROOT/run/AUDIT-T0.md` (numbers, answers, repro logs).
**Acceptance**: written answer "WSA with audio / video-only" + "where exactly the
build breaks" with references to files/lines.

## T1. Composites (296)

Recipe (verify against `wsa_metadata.py` and `build_pack_colours.py`): for each
`scenes[]`: background `png/CPS/<background>/...` + overlay frames
`png/WSA/<MEMBER>/frame_NNN.png` at (x, y) → directory
`png/WSA/<MEMBER>@<BG>@<x>x<y>/frame_NNN.png`.
- If `run_port.sh pack` builds this itself (after building bin if needed) —
  use it; otherwise — `tools/graphics/build_composites.py` (new, pure python).
- Coverage check: each of the 296 has ≥1 composite; frame count == frames from json;
  gaps — in tsv.
- Spot-check 3 composites: dimensions == background, frame in place (pixel-diff or vision).

- Composite in **native resolution** (background size), no scaling; raw
  frames unchanged.

**Deliverable**: composites + `ROOT/run/COMPOSITES-T1.tsv`.
**Acceptance**: ≥290/296 or a documented list of gaps with reasons.

## T2. Delays and metadata

- Fix delay reading: `frame_delay_ms` from `scenes[]` (or
  `frame_delay_ticks × tick_ms`); multi-scene WSA → segments
  `[{start_ms, dur_ms, fps}, ...]`.
- Rebuild json (patch wsa_metadata.py or a separate script); report
  how many of the 296 have a delay different from the fallback 160 ms.

**Acceptance**: the builder gets real fps per scene; numbers in the report.

## T3. Audio: coverage, sync, quality (operator requirement: «sound is missing in many places, although it exists in the game»)

0. **Coverage audit**: for each of the 296 json — compare `sounds[]` with
   (a) `game/audio/wav/index.tsv` (5476 lines) and the wav tree (5763 files),
   (b) sound references in scene scripts: loadSoundFile/playSound in the corresponding
   LEVEL*.INF.asm (field scenes[].script) tied to member,
   (c) names from the same pack (ACCEPT2/ACCEPT3... etc.). Count: how many
   json have sounds[] empty or incomplete; how many game sounds did NOT make it into json.
1. **Export fix**: patch `wsa_metadata.py` — all scene sounds present
   in the game must make it into json; regenerate json; report counts
   before/after (how many added, which files remained silent and why).
2. For each `sounds[]`: wav exists + ffprobe (codec/rate/channels/duration);
   check 44100 mono s16le; for the clip track: one sound → as is; multiple/tracks
   → concatenate by json timings (document the rules in the report).
3. Sync: wav duration_ms vs json duration_ms vs frames×delay — discrepancies >10%
   in tsv.
4. If T0 found audio inside WSA — decode it (method from T0) and compare with wav.

**Deliverable**: `ROOT/run/AUDIO-T3.tsv` (including coverage: empty → added) +
 export patch.
**Acceptance**: coverage audit documented with numbers; 296/296 clips have
an audio track OR a documented reason for silence; wav masters were not resampled.

## T4. Assembler v2 + batch

- New `tools/kyra/bake_movies.py` (batch): json → segments (T2) + composite frames
  (T1) + audio (T3) → `run/movies/<MEMBER>.mp4`:
  H.264, yuv420p, **even dimensions, undistorted proportions** (width/height from json;
  if odd — pad, not stretch), **native frame resolution** (downscale
  only if explicitly required by the target neural model), video at maximum quality
  (CRF ≤ 16, preset slow or equivalent), audio AAC 44.1k ≥ 192k + original wav
  as sidecar master; length = max(video, audio) with padding (not `-shortest`);
  fps per segment.
- Run all 296; validate each result with ffprobe: streams (h264+aac),
  duration ±10% of expected, dimensions. Failure logs — with reasons.

**Deliverable**: `run/movies/*.mp4` + `ROOT/run/BUILD-T4.tsv` (member, mp4, duration,
size, status).
**Acceptance**: ≥95% of the 296 built and validated; the rest — documented.

## T5. Export for neural processing (stretch — if time remains)

- `export/neural/<MEMBER>/`: `clip.mp4` (copy from T4), `audio_16k.wav` (16000 Hz mono
  s16le — for speech models; **derived**, master stays 44.1k), `frames/`
  (composite frames).
- **Open question to operator**: which neural model/target? Until answered — produce all three
  formats (Basalt :8082 accepts video/image/text — mp4 fits; 16k mono — for STT).

**Deliverable**: export script + 3 verified sample clips (ffprobe).

## T6. Final report

`ROOT/run/REPORT-T6.md`: counters (composites ?/296, assembled ?/296, exported ?,
failures), links to all tsv, Not done list, what wasn't measured.
Format per tickets: **Step / Done / Gate / Not done / Next** — numbers and facts only.

## 3. Launching the executor

Worker M001 receives a self-contained prompt (`/opt/hermes/data/tasks/M001-prompt.md`
on workstation, dispatch via dispatch_new.py, session visible in Hermes UI).
Original tickets: `ROOT/docs/tickets/WSA-VIDEO-PIPELINE.md` on llmhost1 (md5
verified on delivery). Worker's first action — check `ssh llmhost1 'echo OK'`;
no access — report and stop, do not work around.
