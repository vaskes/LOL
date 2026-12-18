# REPORT-M002 — WSA → videos, the redo of the process (v2)

Worker M002, 2026-12-18. Root: /home/vaskes/loltest/LOL.new. Ground truth:
lolcore sources in the sandbox (/workspace/wt-ARCH/lolcore). Every sound
carries an evidence (file:line or TIM opcode); every silence carries a
negative evidence. Structural validation was not treated as acceptance.

## Summary

296/296 members: traced (T1), the 41 broken repaired (T2), audio baked by
start_ms (T3), rebuilt in the v2 catalogs (T4), content-audited (T5).
All gates passed. v1 read-only artifacts untouched (run/movies, run/export,
game/graphics/wsa/*.json, masters).

## T0 — the full TIM semantics (gate: PASS)

Done:
- read the runtime: script_tim.cpp (command table 1161-1201, timeline
  440-444, execCommand returns 416-438), script_lol.cpp (external opcode
  tables 3252-3325: intro 3254-3267, outro 3269-3294, ingame 3296-3324),
  animator_tim.cpp, sound.cpp (voicePlay/wavFileOf 220-276).
- histogram of ALL chains: 145 TIM, 149 chains, 8564 instructions.
  base: {1:149, 2:104, 3:91, 6:5883, 7:16, 8:53, 9:51, 10:142, 12:2,
  14:4, 20:179, 21:179, 23:204, 24:123, 25:1261, 26:5, 27:5, 29:113};
  ext ingame: {0:5,1:5,2:1,3:2,4:2,5:23,6:501,7:29,8:6,9:71,10:9,11:4,
  12:220,13:86,14:71,15:4}; outro {5:4,6:19,7:19,8:1,11:2,12:85,13:4,14:5};
  intro {0:10,2:4,3:5,4:27,5:37}.
- the v1 miss confirmed: BOAT.TIM = [24,2,23,25,6×65,3,1] — opcodes
  24/23/25/6 were not decoded at all by v1 (tim_voices.py went only by
  0x02/0x03/0x08/0x09/0x0A/0x15).
- BOAT walkthrough: instr3 = [25,0,1,14,47] → ext14 playSoundEffect(47)
  → kLoLIngameSfxIndex[47].soundIndex=65 → kLoLIngameSfxFiles[65]=OCEAN2
  → sfx/voc.pak/OCEAN2.wav (819964 bytes, exists); t = 3 ticks × 16 = 48 ms.
- dialogue (op29) does NOT stop a chain: the return -3 falls to the default
  (script_tim.cpp:427-430); op28 occurs 0 times in the chains.

Deliverable: run/T0-TIM-SEMANTICS.md (md5 f8fa0f2cc59ad90b949da6c646ae3569),
run/T0-opcode-histogram.json, run/t0_opcode_histogram.py.

## T1 — the re-trace of all 296 members (gate: PASS)

Done: tools/kyra/trace_audio_v2.py — a simulation of the TIM chains (timeline
in ms, slot lifecycle op2/op3, loops op20/21, attribution of the member by
the LIVE slot at the moment of the event) + the asm analysis (init sites,
playSoundEffect call sites by region main/trigger, parts by the animation
index, the scene_census ownership model).

Numbers (run/AUDIO-V2-TRACE.json):
- members 296; categories: tim=35, script-parts=9, E2-candidates=50,
  E1-silent=202.
- placed=156: 0 without wav, 0 without evidence, 0 negative start_ms.
- candidates=375: all with evidence (track unresolved / trigger / voice
  without a file / part-sfx-before-first-frame).
- unattributed TIM sound events: 45 (voice×24 — scene dialogues without a
  live WSA; CLEANGL1×7 + CLEANGL2×6 — TYRUS1.TIM, no live slot at the
  event; POLGULP1×3; text×2; SHIELD1×2; GOOEY2×1).
- events attributed outside the 296: 23 (CHAR1×7, CHAR2×5, CHAR3×5,
  CHAR4×5, VIRGIN×1 — intro members not in the 296).
- BOAT: OCEAN2 @ 48 ms, evidence
  TIM:BOAT.TIM:chain0:instr3:op25:ext14:sfx47->OCEAN2.
- BIGVIC: 16 candidates with asm file:line (DORSTNCL×5 @LEVEL23.INF.asm:
  2469/2501/2538/2583/2615, BEZEL×2 @2942/2992, 1BOLTC/2BOLTC/GOOD1
  @3628-3694) — the monster-trigger functions, no timing → candidates,
  not placements. The census "16 tracks" of BIGVIC are these triggers
  (scene_census.py:337 is region-blind).
- parts: 16/18 placed with asm evidence; the negative start_ms (DROEK1C
  SNORT -32 ms, sfxFrame < firstFrame, backwards part) demoted to a
  candidate.
- the English voices: index.tsv holds one name in eng/fre/ger; v2 prefers
  /eng/ (the port runs the English delivery; wavFileOf scores the
  language, sound.cpp:246). 10 text-voices placed (RICH1/RICH3 intro).
- ROWBOAT1 (track 139) belongs to the WATER2.WSA window (11 trigger call
  sites, LEVEL2.INF.asm:2731-2891), NOT to BOAT — the ticket hypothesis
  BOAT→ROWBOAT1 is refuted by the evidence.

Deliverable: run/AUDIO-V2-TRACE.tsv (296 rows), run/AUDIO-V2-TRACE.json,
run/AUDIO-V2-CANDIDATES.tsv, tools/kyra/trace_audio_v2.py.

## T2 — the repair of the 41 broken members (gate: PASS)

Measured set: exactly 41 (duration_ms==0 AND frame_delay_ticks==0) — the
ticket count confirmed.

Root cause (measured): the script data says delay=0 ticks for all 41
(initAnimStruct stackPos(4), script_lol.cpp:634); the census agrees (0).
A delay of zero ticks is NOT missing data: wsa_metadata.py:431-433 reads
it as "the frame of the moment is drawn again on the next turn of the loop
of the game: a tick" and clamps it to 1 tick at the SCENE level — but the
v1 top level is written from the RAW value read BEFORE the clamp
(wsa_metadata.py:405-409 vs 427-436), so the top level kept 0 and
duration_ms = frames×0 = 0.

Runtime semantics of 0 ticks (16 ms/frame): with frameDelay=0 the animator
advances one frame per engine iteration (animator_tim.cpp:149 start, 173
gate, 215 nextFrame += frameDelay×tickLength, 224 nextFrame += now) and
the engine loop runs update() then delay(_tickLength) of 16 ms per
iteration (lol.cpp:1648, 1666, 1902).

Repair: 41/41 RESTORED (frame_delay_ticks=1, duration=frames×16,
delay_source="the script"), 0 video-only, 0 silent fallbacks. 38/41 share
their animation index with other members of the script — the driver call
sites (startBackgroundAnimation / playAnimationPart / stopBackground-
Animation, with the measured per-call delays 5-10 ticks) are recorded per
member and marked shared-index (attribution ambiguous, documented, not
guessed). 6 members have no driver call found (DAWN, DEDROEK, DROEK1D,
FRANK, GERIM1, TAUNT — recorded "none-found").

Deliverable: run/METADATA-V2-REPAIR.json, run/METADATA-V2-REPAIR.tsv,
tools/kyra/metadata_v2_repair.py.

## T3 — the assembly v2 (gate: PASS)

tools/kyra/bake_movies_v2.py: placement by start_ms of the T1 trace (NO
sequential gluing); a missing wav = ERROR in the report (measured: 0
errors — every placed wav exists); stereo→mono = sum/2 (the rule is
implemented; all masters measured 44100 Hz mono s16le, no down-mix
fired); clip length = max(video, audio) with the supplement; identical
(start_ms, wav) placements deduplicated and counted.

The video length: frames × delay_ms of run/segments-T2.json (the delay
the v1 video really used); for the 41 repaired members segments-T2 holds
16 ms (the scene clamp = the repair) — the two sources agree.

Numbers: 296 wavs baked, 0 errors, 252 silent (flagged silent=1 — the
decision of the ticket T4: the silent track keeps one uniform pipeline),
sum clip = 907887 ms. BOAT clip = 9344 ms (OCEAN2 9.3 s over the 2720 ms
video); BIGVIC = 144 ms silent; CHIEF2 = 288 ms (3 sounds, 1 deduped).

Deliverable: run/audio-v2/<MEMBER>.wav (296) + MANIFEST.json + MANIFEST.tsv,
run/AUDIO-V2-BAKE.tsv.

## T4 — the rebuild of all 296 in the v2 catalogs (gate: PASS)

tools/kyra/build_movies_v2.py: H.264 CRF 16 preset slow, yuv420p, native
resolution padded to even (not stretched), AAC 192k 44.1 kHz mono; the
length = max(video, audio) with the clone supplement (-shortest not used);
the delay of the member is the real one (segments-T2).

- 296/296 built and validated (ffprobe: h264 + audio, size, duration);
  0 broken, 0 skipped.
- run/json-v2/<MEMBER>.json (296): the v1 base + the repaired top level
  (the 41: 1 tick, duration=frames×16) + sounds_v2 with start_ms and
  evidence + category/silent/audio pointers.
- export/neural-v2/<MEMBER>/ (296): clip.mp4, audio_16k.wav (16 kHz mono
  derivative; the master of run/audio-v2 stays 44.1 kHz), frames/.
- run/movies, run/export, the v1 jsons: NOT touched.

Duration gates (measured):
- video part (frames × delay): v1 = 873280 ms, v2 = 873280 ms → +0.00%.
- mp4 total: v1 = 964191 ms, v2 = 907887 ms → −5.8% (within ±10%).
  The −5.8% is the removal of the v1 glued audio: repaired41 65596→11306
  ms (−82.8%, the glue was the defect), normal 623715→621701 (−0.3%),
  fallback81 274880→274880 (0%).
- tpad quantization: PUMP4 640 ms vs expected 575 (+65 ms < one frame
  160 ms); the v1 assembler had the same behaviour (PUMP4 v1: 800 vs
  735). The validation tolerance: max(10%, one frame), documented.

Deliverable: run/movies-v2/*.mp4 (296), run/json-v2/*.json (296),
export/neural-v2/<MEMBER>/ (296), run/BUILD-V2.tsv.

## T5 — the content self-audit and the regression (gate: PASS)

tools/kyra/audit_v2.py — 60 audit rows, 0 fails:

- Regression BIGVIC: PASS. The v2 clip is silent (144 ms, 0 sounds — the
  6368 ms of v1 glue is gone); 1BOLTC RESOLVED: 3 candidate sites with
  asm evidence (LEVEL23.INF.asm:3628/3654/3681), wav exists on disk
  (sfx/voc.pak/1BOLTC.wav — the v1 export lost its path, file="").
- Regression BOAT: PASS. OCEAN2 @ 48 ms in the manifest and in the clip
  (fingerprint below); ROWBOAT1 in the named candidates: 11 sites,
  member WATER2.WSA (not BOAT).
- Fingerprint (17 clips ≥ 10 required; tim 8, script-parts 3, E2 3, E1 3):
  the clip audio (extracted from the mp4, AAC included) cross-correlated
  with every expected wav at its start_ms (lag scan ±40 ms) + control
  (+1000 ms):
  * single sounds: corr 0.926-1.000 at lag=0, control ≈ 0 — BOAT OCEAN2
    0.997/0.013, WESTWOOD LOGO2B 1.000/0.002, DEATH SCOMIX2 0.985/0.009,
    RETURN1 TROT1 0.996, RETURN2 TROT3 1.000, CHIEF2 FOUNDRY2
    0.993-1.000, DROEK1C SNORT 0.997, DRA_FACE OPENBOX2 1.000, PUMP4
    PUMPSM3 1.000;
  * overlapping voices diluted as expected, all at lag=0: SUNRISE LOGO2C
    0.153 (33 overlaps in its 3575 ms window), GALUPRD1/2 0.33-0.70
    (6-10 overlaps), TOADY INVISO 0.420 (the double firing 48+112 ms),
    PIGGY PICK1 0.675-0.926 (48 ms spacing);
  * silent members: rms = 0.000000 (BIGVIC, TAUNT, DAWN, FRANK, GERIM1).
- Listening list for the operator: run/AUDIT-V2-LISTEN.tsv — 15 members
  across the categories (paths of run/movies-v2/).

Deliverable: run/AUDIT-V2.tsv, run/AUDIT-V2-LISTEN.tsv, tools/kyra/audit_v2.py.

## Discrepancies and open items (reported, not fixed)

1. ROWBOAT1 → WATER2.WSA (11 trigger sites), not BOAT — the ticket
   hypothesis refuted by the evidence (T1).
2. 1BOLTC.wav exists on disk but is missing from game/audio/wav/index.tsv
   (the v1 export/index gap; the v1 data is read-only). v2 resolves it by
   the directory scan; the index gap remains.
3. window-mismatch: 13 members where the number of playSoundEffect call
   sites ≠ the number of census tracks (COUNC4 0/1, HEAL 4/3 ×3 scenes,
   KNOWLTK1 0/7, …) — the census tracks column is region-blind
   (scene_census.py:337).
4. 45 unattributed TIM events (see T1) — the events play in the game
   without a WSA slot (scene dialogues, TYRUS1 spell sounds); they are
   documented, not placed.
5. 23 events attributed outside the 296 (CHAR1-4, VIRGIN — intro members
   not in the 296 set).
6. 81 members keep the 160 ms fallback (the census does not cover them;
   unchanged from v1; NOT in the ticket repair set of the 41).
7. ext0 of the internal table (LOLINTRO [200], [180]): the hypothesis
   "delay in ms" is UNVERIFIED (the code of ext0 was not read).
8. SUNRISE attribution: the intro reuses slot1 — the voices are attributed
   to the member live in the slot at the moment of the event (the runtime
   semantics); the GALUPRD voices land on SUNRISE per this model.
9. LORE music is not mixed into the clips (the v1 behaviour, kept).
10. The playPart scene-window delays (5-10 ticks, measured per member in
    METADATA-V2-REPAIR.tsv drivers column) are scene-window playback
    facts; the standalone clip uses the member-intrinsic delay (the 41:
    1 tick = 16 ms/frame).

## Not done

Nothing within the T0-T5 scope. The independent content validation of the
acceptance is the architect's step (outside this report).

## Next

- the operator listens to the 15 clips of run/AUDIT-V2-LISTEN.tsv;
- the architect runs the independent validation (re-trace of a sample +
  fingerprint + v1/v2 comparison).