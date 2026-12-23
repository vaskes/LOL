# REPORT-M003 — WSA→video v3: full semantics research + rebuild of all 296 members

Date: 2026-12-18 (session of lands-of-lore-port / Worker M003).
Scope: NOT the LoL port. Media project: video durations and audio timings from the
simulated chain clock (ground truth: lolcore sources + port/data/tim.json), not the
segments-T2 delays of v2. v1/v2 artifacts read-only; everything new in v3 catalogs.

Deliverables:
- run/SEMANTICS-V3.md (T0, 28097 B, md5 4fb26fb36d05b2584ef5f0384064e686)
- tools/kyra/v3/{tim_sim_v3.py, emit_v3_t1.py, census_v3.py, bake_v3.py, build_v3.py, audit_v3.py}
- run/TIM-SIM-V3-{WINDOWS,TRACE}.tsv + run/TIM-SIM-V3-SELFCHECK.txt (T1)
- run/CENSUS-V3.tsv + run/CENSUS-V3-PLAN.json + run/CENSUS-V3-DIFF.tsv (T2)
- run/audio-v3/ (296 wav + MANIFEST-V3.json/.tsv), run/movies-v3/ (296 mp4),
  run/json-v3/ (296 json), export/neural-v3/<M>/ (6848 files, 133.9 MB) (T3)
- run/AUDIT-V3.tsv (182 rows, 0 FAIL) (T4)
- run/REPORT-M003.md + run/LISTEN-V3.tsv (T5)

Git: zero commits by this work (last commit ce93906, Dec 15 — predates the session;
all v3 artifacts untracked; the single tracked modification tools/graphics/wsa_metadata.py
predates the oldest v3 write — not by this work).

---

## T0 — full semantics research (gate)

Step: read the engine sources everywhere (not diagonally): script_tim.cpp (1460 lines:
exec() 383-450, command table 1160-1204, all cmd_* implementations, advance 440-444),
script_lol.cpp (external opcode tables 3252-3325: intro/outro/ingame; tlol_processWsaFrame
2621, tlol_displayAnimFrame 2920, tlol_playSoundEffect 2801, olol_playSoundEffect 1404),
animator_tim.cpp (262), wsamovie.cpp (displayFrame bounds 154-157), sound.cpp /
sound_lol.cpp (voicePlay 297, wavFileOf 218, playSoundEffect 195-240: vocIndex=[track*2],
prIndex=[track*2+1], volTables), kyra_v1.cpp:67 (tick = 1000/60 = 16 ms),
sequences_lol.cpp:272/316 (LOLINTRO/LOLFINAL via the BASE interpreter), lol.cpp.

Done:
- run/SEMANTICS-V3.md: opcode→behaviour+time table with line references; the chain clock
  model (t(k) = 16 ms × Σ delay, the delay word of instruction k schedules instruction k+1
  after the ip advance — script_tim.cpp:441-443); the film window model (op2 init .. op3
  uninit, replacement by the next op2 on a busy slot, kCountFuncs); cinematic frame pace
  (op6 × chain delays, NOT the WSA own delay); window-relative event times; op20/21/22
  loops (random continueLoop factor modelled as 0 — deterministic lower bound, documented);
  op28/29 dialogue (no clock pause, return -3 → default, script_tim.cpp:427-430);
  ext-opcode media (intro ext4 processWsaFrame = video, outro ext12 displayAnimFrame =
  video, ingame ext14 playSoundEffect = sfx, volTable scaling); voc slot lifecycle
  (op8 load stringId=param[0]→strings, index=param[1]; op9 unload; op10 play: loaded →
  voicePlay at param[1]×255/100, empty slot 7 → music, otherwise → playSoundEffect(slot)
  fallback, script_tim.cpp:1045-1057); op24 = cmd_return(1) no-op (1181).
- tim.json layout verified against the generator: [op, delay, flag, params]
  (build_port_tim.py:87) and against the original file: LOLINTRO.TIM 0 divergences on
  1321 instructions; string table verified against the original (strings[16]=portcul.voc,
  strings[22]=MESNGR, strings[28]=frank6.voc …).
- BRIDGE reproduced from the defect numbers (engine truth, see Discrepancies D1-D3):
  window instr234..352, 119 instructions, Σdelay = 827 ticks = 13232 ms; 94 op6 displays;
  22 op10 events at window-relative 1088..11152 ms; wavs PORTCUL/GALUPRD1/GALUPRD2/
  GALUPWD1/GALUPWD2/BIGSLAM via the op8 loads of instr227-233.
- BOAT window built: BOAT.TIM chain0 instr1..69, 8320 ms, 65 displays on the 128 ms grid
  (8-tick op6 delays), OCEAN2 @0 ms window-relative (ext14 track 47 → vocIndex 65 →
  strings[65]=OCEAN2, sound_lol.cpp:207-230).

Gate: passed — BRIDGE reproduced from the data (engine numbers), BOAT window built,
opcode table complete with line references.
Not done: none (op24 closed later in T4 as cmd_return(1) no-op).

---

## T1 — chain simulator

Step: tools/kyra/v3/tim_sim_v3.py — scheduled simulation of exec(): functions with
nextTime, nextTime += delay(NEXT)×16 ms (script_tim.cpp:440-444), op6/ext4/ext12 displays,
op10/ext14 audio (window attribution by time containment — audio is global in the engine,
op10 slots are the VOC namespace _vocFiles[120], not the WSA slots), op2/op3 windows with
replacement, op20/21/22 loops, op23/26/27 function control, runaway guard 400000 instr.

Done:
- Artifacts: run/TIM-SIM-V3-WINDOWS.tsv (91 windows: 48 op3-closed, 2 replaced-by-next-op2,
  41 unclosed-truncated), run/TIM-SIM-V3-TRACE.tsv (219 window-attributed audio events),
  run/TIM-SIM-V3-SELFCHECK.txt (6/6 ALL OK).
- Self-checks (engine truth): BRIDGE 13232 ms/94/22 @1088..11152; BOAT 8320/65/1
  (OCEAN2@0); SUNRISE 27088/141/34; WESTWOOD 3168/18/1; DEATH 13072/55/1 (SCOMIX2@960);
  PIGGY 24640/242/20.
- Fixes during T1: (a) the first background emit died on close=None windows in
  TIM-SIM-V3-WINDOWS (TypeError, not OOM) — fixed; (b) memory: truncated sims hold up to
  400k loop iterations of frame events — open-window frame lists are now summarised at
  the guard (40.2M frame events no longer retained); (c) outro video: ext12
  tlol_displayAnimFrame (script_lol.cpp:2920-2934) was note-only — now attributed to
  windows (DAWNFIN/GERON/RICHARDF had 0 displays before, 11/18/54 after).
- Event accounting: 363792 global audio events, of which 219 fall inside a member window;
  the rest are TYRUS1-5 conversation loops (72k each, 0 windows — not member audio).

Gate: passed — 6/6 self-checks OK on the engine clock. The architect's literal one-tick
numbers (1888 ms, 64..1840 ms) do NOT reproduce from the file data — see Discrepancies
D1/D2; the simulation follows the engine (the task's declared ground truth).
Not done: none.

---

## T2 — re-census of all 296

Step: tools/kyra/v3/census_v3.py — every member of the v2 manifest joined with the
simulated windows.

Done: run/CENSUS-V3.tsv, run/CENSUS-V3-PLAN.json (the bake plan), run/CENSUS-V3-DIFF.tsv.
- 296 members = 42 cinematic (closed window: op3/replaced/open-at-tim-end) +
  25 ambient (window open in a truncated sim — v2 passthrough) + 229 none (no window —
  v2 passthrough).
- 14 multi-window cinematic members (primary = longest window, the others documented in
  the plan).
- grid-inexact displays: 0; missing wavs: 0; diffs vs v2: 62 members.
- Findings: 16 E1-silent members are cinematic (v2 never modelled their windows:
  CLOSEUP 3040→19904 ms, FIRE 400→4640, BLINK 1920→3680, TAPPING 960→4640, GIVE,
  SPARKLE, LAMP, SITEFLAG, SCOWL, RICH3 …); 5 tim→ambient (TOADY and friends); 4 tim→none
  (DRARCL_2, GERIM2, GERIM3, LORA_L — v2 sounds outside any window, passthrough);
  13 E2-candidates→ambient; RETURN1/RETURN2 recovered with 22/21 window events (v2: 1
  sound each). EYE: window dur 0 (replaced at the same ms) — EYE.WSA is not among the 296.

Gate: passed — all 296 classified, every cinematic display on the 16 ms grid, every event
wav resolved.
Not done: the true length of the 41 ambient (unclosed-truncated) windows is not
recoverable from the data (the random continueLoop factor is modelled as 0); they stay
v2 passthrough by the task rule "script-driven: v2 behavior, do not break".

---

## T3 — rebake + rebuild of all 296 in v3

Step: tools/kyra/v3/bake_v3.py (audio) + build_v3.py (video/assembly).

Done:
- run/audio-v3: 296/296 OK, 0 errors (246 silent; 42 cinematic rebuilt on the window
  clock with the volume parameter applied as a linear vol/255 scale, script_tim.cpp:1047;
  events with no wav documented as negative evidence, skipped_no_wav). Passthrough
  members: 254/254 byte-identical to run/audio-v2 (md5) — "do not break v2" proven.
- run/movies-v3: 296/296 built and validated (BUILD-V3.tsv, 0 failed): H.264 CRF16
  preset slow, yuv420p, native res padded to even, AAC 192k 44.1k mono, length =
  max(video, audio); sum of clips 982457 ms (~16.4 min). Video of cinematic members =
  the display sequence on the 16 ms grid (62.5 fps constant; delays are tick multiples,
  the grid is exact): op6 + intro ext4 + outro ext12 displays, the synthetic frame0 at
  window start when initAnimStruct draws it (script_tim.cpp:789/1258), the last display
  held until the window closes.
- Two build rules added from the engine ground truth:
  (a) black hold (16 members): the window opens before the first frame is drawn — the
      game shows the previous scene there, a standalone clip has none (BLINK, DRVICTOR,
      SPARKLE, CLOSEUP-48ms, …); the window length stays exact;
  (b) out-of-range frame fold (5 members): WSAMovie_v1::displayFrame skips
      frameNum >= _numFrames (wsamovie.cpp:154-157) — the previous frame stays; SUNRISE
      displays 137-139 folded into 136, LIZ_BIRD 21, SCROLLE/F/G 73.
- run/json-v3 (296), export/neural-v3/<M>/{clip.mp4, audio_16k.wav, frames/} (6848
  files, 133.9 MB). Sizes: audio-v3 86.8 MB, movies-v3 19.2 MB.

Gate: passed — 296/296, every cinematic video grid == its window (the FAIL_GRID_LEN
build gate: zero failures).
Not done: none.

---

## T4 — content acceptance

Step: tools/kyra/v3/audit_v3.py → run/AUDIT-V3.tsv: 182 rows, 0 FAIL (CHECK rows are
documented chain truths, listed below).

Done (numbers):
- BRIDGE: clip 13232 ms == window (ffprobe 827 frames @ 62.5 fps = 13.232 s); 22 events;
  first 1088 ms, last 11152 ms (+845 ms BIGSLAM = 11997 ms). Silence (|x|<100 ≈ -50 dBFS
  on the baked wav): head 1088 ms (chain truth — the first voice fires at 1088), INTERNAL
  max < 300 ms (criterion ≤500: PASS — the v2 defect pattern was a 9.4 s silence),
  tail 1235 ms (window hold after BIGSLAM). Fingerprint: 22/22 events corr lag=0,
  med 0.989 (min 0.223 = overlap dilution), control (+1000 ms) max 0.087.
  Sync control (the decisive v2-vs-v3 check): corr at the v2 absolute placements
  (3808..5584 ms): 1/22 > 0.5, median 0.011 — the single high match is the numeric
  coincidence 268×16 = 4288 ms = the v3 time of instr268; corr at the v3 window-relative
  placements: 21/22 > 0.5, median 0.989.
- BOAT: OCEAN2 across the whole clip — RMS per 1 s bin: -21 -13 -16 -13 -16 -13 -13 -30
  -22 dB (all > -45: PASS); corr 1.000, control 0.013. Window documented: 8320 ms,
  65 displays on the 128 ms grid, OCEAN2 @0 ms window-relative (v2: @48 ms absolute).
- The 80% rule (every clip with sound): 50 clips — 37 ≥ 80%, 13 with a documented
  reason (window tails: CONFRONT 0.18, SCOWL 0.11, LORA_L 0.14, NATHANL1 0.18,
  TALAMSCA 0.30, DEATH 0.59, DAWNFIN 0.47, COMPASSE/F/G 0.78, XEOBCLB1 0.75; v2
  passthrough video-driven clips: GERIM2 0.65, GERIM3 0.54), 0 unexplained.
- Internal silence > 500 ms (CHECK, documented chain truth — no sound event exists in
  the chain there, the game is silent too; NOT the v2 bunch pattern): 14 cinematic
  members: SUNRISE 8442 (scene pause between LOGO2C and the gallop), LAMP 5879, TENT2
  5879, TENT 3870, PIGGY 3759, SITEFLAG 3759, BARRIER 2531, ESCAPE 1038, MESNGR 1005,
  RICHARDF 936, HAG_S 711, DEATH 578, RETURN1 559, RETURN2 559.
- Cinematic video == window: 42/42 (build gate; probes: BRIDGE 827 frames = 13.232 s,
  SUNRISE 1693 frames = 27.088 s; BOAT container 9.296 s = clip (OCEAN2 audio tail,
  tpad-cloned), video grid 520×16 = 8320 = window).
- Fingerprint ≥8 clips: 16 members with sound fingerprinted (criterion ≥8): medians
  BRIDGE 0.989, BOAT 1.000, SUNRISE 1.000, PIGGY 1.000, DEATH 1.000, RETURN1 0.997,
  RETURN2 1.000, CHIEF2 0.998, DROEK1C 0.997, DRA_FACE 1.000, DAWNFIN 1.000,
  GERON 0.952, RICHARDF 1.000, SPARKLE 1.000, PUMP4 1.000; TOADY 0.420 (ambient
  passthrough — v2 audio byte-identical, 2 overlapping INVISO). Controls ≤ 0.139
  everywhere (≈0). Silent members by RMS: TAUNT, DAWN, BIGVIC.
- v1/v2 untouched: newest mtime under all v1/v2 artifact paths = Dec 18 14:03:50 MSK
  (run/AUDIT-V2.tsv — written before this session's first v3 write; this work never
  opened a v1/v2 path for writing — write-path audit of the six tools) < oldest v3
  write 14:39:10 MSK. PASS.
- git: zero commits by this work (ce93906 Dec 15 predates the session); tracked files
  modified: 1 — tools/graphics/wsa_metadata.py, pre-existing (mtime < oldest v3 write),
  not by this work; v3 artifacts untracked. PASS.

Architect's literal BRIDGE acceptance vs engine truth (reported, not silently adopted):
- "clip ≈1888 ms (±1 frame)": the chain window is 13232 ms (D1) — the clip equals the
  window (±0 ms); 1888 ms does not reproduce from the file data.
- "first ≤100 ms": the first event fires at 1088 ms (D2 — instr236 delay = 60 ticks).
- "last ≥ window−200 ms": last event end 11997 vs 13032 — the 1.2 s tail is the window
  hold after BIGSLAM (documented).
- "no silence gaps >500 ms inside the window": INTERNAL max < 300 ms — PASS (head/tail
  documented above).

Gate: passed — 0 FAIL of 182 rows; every CHECK row documented with its chain-truth reason.
Not done: the listening itself (the operator's part — run/LISTEN-V3.tsv).

---

## T5 — report + listening list

Done: this file + run/LISTEN-V3.tsv (15 members: the required BRIDGE, BOAT, SUNRISE,
PIGGY, DEATH, TOADY, CHIEF2, DROEK1C, DRA_FACE, PUMP4, TAUNT, DAWN + RETURN1, CLOSEUP,
SPARKLE — the three v3 discoveries: 22 recovered hoofbeats, the 19.9 s silent window
v2 had as 3 s, and an E1-silent member that is a real cinematic).

---

## Discrepancies (honest list — measured, with sources)

D1. Architect's BRIDGE window "118 instructions × 1 tick × 16 ms = 1888 ms" vs engine
    truth 13232 ms. The delay words of instr235..352 are {0:18, 3:37, 5:22, 6:2, 7:1,
    8:31, 9:1, 30:5, 60:1, 120:1}, Σ = 827 ticks (tim.json, verified against the
    original LOLINTRO.TIM). The engine schedules by those words: nextTime += ip[1] ×
    tickLength (script_tim.cpp:441-443); tim.json layout [op, delay, flag, params]
    (build_port_tim.py:87). The constant "1" across all 119 window instructions is the
    FLAG column (instr[2]), not the delay — the likely source of the one-tick reading.
    Corroboration: 22 voice events in 1.9 s is impossible; in 13.2 s it is a normal
    scene. The simulation follows the engine (the task's declared ground truth).
D2. Architect's event times "64..1840 ms ((instr−234)×16)" vs engine truth 1088..11152 ms
    (instr236 delay = 60 ticks = 960 ms before the first frame; then 8-tick pace).
D3. Architect's slot→string table "28=frank6.voc, 22=MESNGR, 23=RICH3, 29=pick1,
    27=frank8, 25=frank11, 26=frank3" vs engine truth: cmd_loadVocFile reads
    stringId=param[0], index=param[1] (script_tim.cpp:1003-1004), so the op8 loads of
    instr227-233 give slot22←galuprd1, slot23←galuprd2, slot25←galupwd1, slot26←
    galupwd2, slot27←bigslam, slot28←portcul, slot29←portcul. The architect mapped the
    op10 slot parameter through the string table (slot ≠ stringId); strings[22..29]
    (MESNGR/RICH3/frank11/frank3/frank8/frank6/pick1) are never loaded in chain0.
    Verified against the original file's string table (strings[16]=portcul.voc,
    strings[28]=frank6.voc).
D4. Architect's BOAT "OCEAN2@48 ms" (= instr3×16 absolute, the v2 model) vs engine
    truth @0 ms window-relative (delays of instr1..3 are 0). v2's audio was correct in
    content; only the reference frame differed (48 ms into a 9.3 s ocean sound —
    inaudible difference, corr 0.997 per the architect).
D5. Architect's "frames go at 16 ms" vs the data: op6 delays are 3..8 ticks → 48..128 ms
    per frame (+ a 60-tick initial pause, + a 1920 ms hold of the last frame). v2's 160 ms
    (WSA own delay) was wrong in the other direction.
D6. v2's BRIDGE wav RESOLUTION was correct (the same six wavs as v3) — the v2 bug was
    placement only (absolute instr×16 = 3808..5584 ms, bunched, 9.4 s silence tail).
D7. String count: the original parses to 49 strings, tim.json holds 50 (parser boundary
    in the quick re-parse); every index used by any op8 (0..5, 12..18) verified identical
    in both — no event affected.
D8. op24 (123 instructions) was initially "not modelled" — closed in T4: op24 =
    cmd_return(1), a no-op for timing and media (script_tim.cpp:1181); op26/27 =
    cmd_initFuncNow/cmd_stopFuncNow (0x1A/0x1B, 1182-1183) — the simulation's models
    match the table.

## Known limitations (documented, not defects)

- The 41 ambient (unclosed-truncated) windows: v2 passthrough by the task rule; the true
  scene length is not recoverable (the random continueLoop factor is modelled as 0).
- Volume applied as a linear vol/255 scale; the exact mixer curve of voicePlay was not
  measured (not measured).
- CPS composite frames are not composited over the scene background — the same WSA frame
  source as v1/v2 (a rendering concern of the engine, out of the clip scope).
- $-voice (text voice) not modelled: 0 $-voices found in the intro/outro DIP scan; the
  16 ingame op7 displayText instructions show text, no member audio.
- TOADY fingerprint corr 0.42: ambient passthrough, v2 audio byte-identical (2 overlapping
  INVISO events) — kept per "do not break v2".
