# M002 — THE PROCESS REDO (v2)

- Executor: Worker M002 (QwenFlash@llmhost1, session local-0436...04ba5), dispatched 2026-12-18 ~10:45 UTC
- Tickets: WSA-VIDEO-PIPELINE-V2.md (appendix): full TIM semantics from script_tim.cpp,
  evidence per sound (file:line / TIM opcode), negative evidence per silence, loop iteration,
  repair of the 41 broken members, rebuild into v2 catalogs, content acceptance.
- Status: **SUPERSEDED** — operator listening: BOAT reported silent (architect measured
  v2 BOAT audio present: OCEAN2@48ms corr 0.997 — operator had v1 file; episode recorded),
  BRIDGE audio/video out of sync (22 sounds bunched at 3.8-5.6 s of a 15.04 s clip + 9.5 s
  silence). Root cause: cinematic video built on the WSA own delay (160 ms/frame) instead of
  the chain pace (op6 x tick delays), and audio placed on the absolute chain clock instead of
  window-relative times.

---

## Appendix: original ticket (RU)

# TICKETS V2: WSA → videos — PROCESS REDO

**Executor**: Worker M002 (Hermes gateway session, dispatch_new.py on workstation),
provider QwenFlash@llmhost1. **Architect**: lands-of-lore-port. **Date**: 2026-12-18 ~11:00 UTC.
**Basis**: operator listened to v1 build — BIGVIC.WSA.mp4 "wrong audio
track", BOAT.WSA.mp4 "no audio track"; alphabetical sampling → "the whole build
is broken". Architect's diagnosis below — root causes of the process, not of two files.
**Rule v1→v2**: structure ≠ content. v2 acceptance — by semantics (correct
audio at correct time, with proof), not by "mp4 is valid".

## 0. Measured root causes (all numbers — my measurement 18.12, diag1-3)

1. **Incomplete coverage of TIM opcodes (main cause of "no sound")**: tim_voices.py
   v1 only walked opcode 0x02/0x03/0x08/0x09/0x0A/0x15. Real tim.json chains
   contain others too: BOAT.TIM (port/data/tim.json, offset ~6800) =
   `[24,0,1],[2,0,1,0,0,112,0,0,169],[23,0,1],[25,0,1,14,47],[6,8,1,0,0]…[6,8,1,0,9]`
   — opcodes 24/23/25/6 not decoded at all. Result: BOAT → category E "silence in
game data", although it sounds in the game (operator's ears) and the tree has a candidate
ROWBOAT1.wav (game/audio/wav/sfx/voc.pak/ROWBOAT1.wav). Radius: **69 cinematic
members, of which 56 in category E** — suspicion of mass false "silence".
2. **Concatenation instead of timing (cause of "wrong track")**: tools/kyra/bake_movies.py,
   build_audio (lines 47–94): sounds without at_frame are concatenated sequentially (seq_cursor).
   BIGVIC: 5 bindings (DORSTNCL 808ms, BEZEL 2889ms, 1BOLTC **file=""**, 2BOLTC 1724ms,
   GOOD1 947ms) → mp4 audio = exactly 6368ms = sum of the four = sequential concatenation.
   Meanwhile json has per-frame list tracks=[38,38,38,38,38,73,73,88,87,94,…] —
   the game's timing is in it, but the builder ignores it. Result: all sounds not in their
   places = "wrong track".
3. **Broken metadata without a gate**: **41/296** json with duration_ms=0 AND frame_delay_ticks=0
   (BIGVIC, BRUCLIFF, BRUFRANK, BRUSAM, BUCK1/3/4, COUNC1–4, DARK, …) → video timing
   was filled in by fallback; BIGVIC.mp4 = 9 frames over 6.368s (frames stretched).
4. **Empty bindings without a gate**: **6 members** with sounds file="" — BIGVIC:1BOLTC,
   GUARD, OPEN, PGAS, PUMP5, YID2OPN. Meanwhile 1BOLTC.wav EXISTS
   (sfx/voc.pak/1BOLTC.wav) — export lost the path (resolve bug), and the builder
   stayed silent (continue instead of error).
5. **Content validation was absent**: v1 acceptance = structure (ffprobe, file existence, −91dB for "quiet").
   Semantics (is the sound correct, at what ms) was not checked
   by anything. Structural validation PASSED on a semantically broken build.

## 1. V2 requirements (what to redo)

### T0. Full TIM semantics (gate)
- Read runtime `lolcore/game/script/script_tim.cpp` (TIMInterpreter::cmd_*) —
  full opcode → behavior table: which play VOC, which SFX tracks, which music,
  which frames/slots, what 6/23/24/25 are (opcodes from BOAT.TIM).
- Opcode histogram of ALL chains in port/data/tim.json → report "what v1 missed"
  (numbers: how many sound events decoded vs not).
- **Deliverable**: run/T0-TIM-SEMANTICS.md. **Acceptance**: written table
  opcode → behavior with references to script_tim.cpp lines.

### T1. Per-attribution of all 296 members with full semantics
- Cinematic (69): full traversal of tim.json chains, ALL sound events
  (any opcode from T0), timing of each event (chain delays → ms), attribution
  to the movie by slot lifecycle (0x02 init / 0x03 release),
  loops — correctly (not "one linear pass").
- Scripted: REAL call sites (string index → function-use, not the
  M.strings table!), sound events with frame timing (semantics of tracks[] — per-frame
  assignment; verify against wsa_metadata.py code), file:line proof.
- **Proof for each sound**: sounds[] entry = {name, wav, start_ms,
  evidence: "file:line" | "TIM:<chain>:<offset>:<opcode>"}. Silence = negative
  evidence (what exactly was checked and not found). Category E is split: E1 = "silence verified" / E2 = "candidates exist, unresolved".
- Named candidates (BOAT→ROWBOAT1 etc.) — in a separate list, DO NOT bind
  automatically without proof from the chain/script.
- **Deliverable**: run/AUDIO-V2-TRACE.tsv (296 rows: member, category, n_sounds,
  evidences, silent_reason/negative_evidence). **Acceptance**: BOAT and BIGVIC have
  a trace with opcode/file:line; 0 empty file; 0 bindings without evidence.

### T2. Metadata repair (41 members)
- For each of the 41 (duration_ms=0 AND delay_ticks=0): restore the delay from the script
  (delay_source "the script" → ticks from script data) or census; impossible →
  video-only flag (without padding!). Fallbacks — only explicit, all in the report.
- **Acceptance**: 41/41 documented (restored / video-only), 0 silent fallbacks.

### T3. v2 assembly
- Placement by start_ms from T1 (NO sequential concatenation); missing wav =
  ERROR in the report (not skip); stereo→mono = sum/2 (not decimation samples[::2]);
  clip length = max(video, audio) with padding.
- **Deliverable**: tools/kyra/bake_movies_v2.py + run/audio-v2/<MEMBER>.wav +
  manifest (member → [(start_ms, wav, evidence)]).

### T4. Rebuild all 296 into v2 directories
- run/movies-v2/*.mp4 + export/neural-v2/<MEMBER>/ (clip.mp4, audio_16k.wav, frames/).
- **run/movies, run/export, game/graphics/wsa/*.json v1 — DO NOT TOUCH** (comparison);
  own json — run/json-v2/. Video: real member delay; video-only members — without
  an audio track OR with a silent track + flag in tsv (document the decision).
- **Acceptance**: 296/296 built or documented as skipped; ffprobe run
  0 broken; sum duration ≈ v1 ±10% (video part).

### T5. Self-audit and regression (content!)
- Regression cases: **BIGVIC** (1BOLTC present, sounds at their start_ms, not concatenation)
  and **BOAT** (sound from the chain exists OR negative-evidence; ROWBOAT1 — in candidates).
- Fingerprint sample ≥10 clips (different categories A/B/E1/E2/cinematic): correlation
  of clip audio with the expected wav (script + numbers in the report).
- **List for operator listening**: 10–15 members by category (mp4 paths).
- **Acceptance**: regression cases passed or discrepancy documented;
  fingerprint table present; listening list issued.

## 2. Prohibitions (inherited from v1 + new)

- Basalt :8082 — prod, do not touch. /opt/* services, Mikrotik — do not touch.
- extracted/, game/audio/wav, game/graphics/png, run/movies, run/export, live json v1 —
  read-only. Own stuff — in run/*-v2/ and export/neural-v2/.
- No git commit/push.
- Gate failed — stop and report. Didn't measure — write it that way. Numbers — only measured.
- **New**: do not pass off structure as quality. Every sound — with proof;
  every silence — with negative evidence. Doubt — in the report, not in the clip.

## 3. Reporting

After each ticket — to the operator: Step / Done / Gate / Not done / Next, numbers.
Summary: run/REPORT-M002.md + tsv files. The architect will perform independent content
validation of acceptance (re-trace of a sample + fingerprint + v1/v2 comparison).
