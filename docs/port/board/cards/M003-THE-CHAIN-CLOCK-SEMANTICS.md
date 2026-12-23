# M003 — THE CHAIN-CLOCK SEMANTICS (v3)

- Executor: Worker M003 (QwenFlash@llmhost1, session local-d0cb...7818), dispatched 2026-12-18 ~10:45 UTC, 21600 s/300 turns
- Tickets: M003-prompt.md (appendix): full-scale research (script_tim.cpp exec semantics,
  external opcode tables, animator/sound), chain simulator with self-checks, re-trace of all
  296 (cinematic: one clock for video and audio; script-driven: own delay), rebuild into v3,
  content acceptance (BRIDGE distribution rules), LISTEN-V3.
- Status: **CINEMATIC CLASS VERIFIED; close-up class open** — operator listening: BOAT and
  BRIDGE GOOD (v3 accepted); ACCEPT regression (v1 had ACCEPT2@0, v3 silent); BIGVIC/
  BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM silent though they speak in-game (script-driven dialogue
  close-ups — class never covered by any version; BRUCLIFF/BRUFRANK/COMNDR2 were also silent
  in v1).
- Architect independent validation (2026-12-18): 296/296 movies-v3 probe-clean, total 908.1 s;
  own fingerprint 5/5 (BOAT 1.000, BRIDGE 0.984, SUNRISE 0.999, DEATH 1.000, PIGGY 1.000,
  all lag 0, controls ~0); BRIDGE clip 13.232 s = independent sum of delay words 827 ticks x 16 ms;
  22 events distributed 1088-11152 ms window-relative; v1/v2 untouched (ACCEPT json md5
  05347bd3..., movies-v2 296); zero git commits (HEAD ce93906 at the time).
- Corrections recorded: the architect's M003 defect numbers (1888 ms / 64-1840 ms) were WRONG
  (misread of the tim.json instruction layout [op, delay, flag, params]); the worker verified
  against the generator (build_port_tim.py:87) and the original file (1321 instructions,
  0 divergences), followed engine truth and documented the discrepancy (D1/D2). Engine truth
  beats the architect's spec.

---

## Appendix: original ticket (RU)

You are Worker M003 (media project WSA→video, version v3: full-scale study of
game sound semantics + rebuild). This is NOT the LoL port.

Access: `ssh llmhost1` → ROOT=/home/vaskes/loltest/LOL.new; engine sources —
/workspace/wt-ARCH/lolcore in YOUR sandbox (script_tim.cpp, script_lol.cpp,
animator_tim.cpp, sound.cpp, lol.cpp — ground truth). v1/v2 artifacts — read-only
(run/movies, run/movies-v2, export/*, run/audio-v2, run/json-v2). Own stuff — in v3 directories
(run/movies-v3, run/audio-v3, run/json-v3, export/neural-v3, run/*-V3-*.tsv/md).

FIRST ACTION: `ssh llmhost1 'echo OK'` — no access: report and stop.
After each ticket — report to the operator: Step / Done / Gate / Not done / Next, numbers.
Gate not failed — stop and report. Didn't measure — write it that way.

== DEFECTS CONFIRMED BY THE ARCHITECT (reproduce yourself, then fix) ==

1. BRIDGE.WSA (operator: "sounds for seconds, then silence, no synchronization"):
   Plays BRIDGE from LOLINTRO.TIM chain0 (tim.json → tim → LOLINTRO.TIM):
   - instr234: op2 INIT-WSA slot=1, strIdx=19 («BRIDGE»), instr352: op3 UNINIT;
   - window = 118 instructions × 1 tick × 16 ms = **1888 ms**; op6 DISPLAY-FRAME = **94
     pcs = exactly 1 per frame** (frames advance every 16 ms, NOT their own 160 ms!);
   - 22 op10 PLAY-VOC events at instr 238..349 → window-relative **64..1840 ms**
     (evenly across the whole window: 238,244,250,256,262,268,273,274,275,276,277,288,299,
     310,318,319,321,327,333,339,345,349);
   - slot→string: 28=frank6.voc, 22=MESNGR, 23=RICH3, 29=pick1, 27=frank8, 25=frank11,
     26=frank3 (strings[LOLINTRO.TIM]);
   - v2 built a 15.04 s clip (94×160 ms own delay — 10 times longer than the game
     window) and laid out audio by ABSOLUTE chain time (instr×16 = 3808..
     5584 ms, without subtracting the window start 234×16=3744 ms) → sound is packed into the first seconds
     of the clip, the 9.5 s tail is silence, no synchronization with the picture.
2. BOAT.WSA: the v2 file's audio is correct (OCEAN2@48 ms, architect correlation 0.997,
   sound across all 9.34 s: −14…−16 dB) — the operator probably listened to v1 (run/movies/,
   2.72 s, silence). Nevertheless, in v3 verify the semantics of the BOAT.TIM window itself (chain:
   [24],[2,slot,...,112,169],[23],[25,0,1,14,47],[6,8,1,0,N]… — count op6, find op3, build the window and a relative timeline).
3. MAIN PROCESS CONCLUSION: v2 modeled only event placement, but not the game's
   clock model. Video of cinematic members must follow the chain tempo
   (op6 × tick), audio — by the window-relative time of the same events. The same chain
   — one clock for video and sound.

== T0. FULL SEMANTICS INVESTIGATION (gate; "full-scale investigation") ==
Read EVERYWHERE (not diagonally): script_tim.cpp (1460 lines) in full — exec()
(383–447: real time `cur.nextTime <= getMillis()`, `nextTime += ip[1]*tickLength`,
return −1/−2/−3/22), command table (1161–1201), ALL cmd_* implementations (initWSA 886:
slot,x,y,offscreen,flags + text-offset of the name; uninitWSA; wsaDisplayFrame 990:
displayFrame(param[0],drawPage2,param[1]); loadVocFile; playVocFile 1045: volume=
param[1]*255/100; setLoopIp 1074 / continueLoop 1079 / resetLoopIp 1097; execOpcode
1110 → external tables; resetAllRuntimes 23; processDialogue 28 / dialogueBox 29;
stopAllFuncs 1), script_lol.cpp 3252–3325 (external opcode tables intro/outro/ingame;
ext14 playSoundEffect → kLoLIngameSfxIndex[i].soundIndex → kLoLIngameSfxFiles → wav),
animator_tim.cpp + lol.cpp (1648,1666,1902 — frame/tick step), sound.cpp (voicePlay/
wavFileOf 220–276 — language selection of wav).
Answer in writing (SEMANTICS-V3.md, run/): chain clock model (real time vs
instructions); movie window = op2..op3 (slots, multiple chains/func, kCountFuncs);
frame tempo in cinematics (op6×tick) vs WSA's own delay (script mode);
event time = window-relative; op20/21/22 loops (iterations by accumulated delay
until reset/uninit); dialogue op28/29 (pause? return −3 → default — what actually happens
with the chain clock); ext-opcodes (which play sound: ext14 and others); volume param;
lifecycle of voc slots (op8/op9/op10).
Acceptance: opcode→behavior+time table with line references; BRIDGE reproduced
with the numbers from defect #1; BOAT window built.

== T1. CHAIN SIMULATOR ==
A model reproducing exec(): instructions with delays in ticks (×16 ms), real
sequence, op6 frames, op10/ext14 events (absolute→window-relative), full-iteration loops, op2/op3 movie windows. Self-checks: BRIDGE (window 118 ticks/1888 ms,
94 frames, 22 events @64..1840 ms), BOAT, SUNRISE (34 sounds), WESTWOOD, DEATH, PIGGY.
Output per member: {window_start_ms, window_dur_ms, frames, frame_times[], events[(t_rel_ms,
slot, wav, volume, evidence)], video_pace_ms_per_frame}.

== T2. RE-RENDER ALL 296 ==
Cinematic: window+events+video by chain (video = frames × chain tempo);
script-driven: own delay (v2 behavior, do not break); loops — full iteration;
audio and video from one clock. For each sound — evidence (file:line/TIM:chain:instr:op);
for each silence — negative evidence.

== T3. RE-ENCODE/REBUILD ALL 296 IN v3 ==
run/audio-v3 + MANIFEST (start_ms window-relative + evidence), run/movies-v3 (H.264
CRF16 preset slow, yuv420p, native res pad-to-even, AAC 192k 44.1k mono, length =
max(video,audio)), run/json-v3, export/neural-v3/<M>/{clip.mp4,audio_16k.wav,frames/}.

== T4. ACCEPTANCE (content-based, not structural) ==
- BRIDGE.WSA: clip ≈1888 ms (±1 frame), 22 sounds, first ≤100 ms, last ≥
  (window−200 ms), NO silence gaps >500 ms inside the window;
- BOAT.WSA: sound present across the entire length (OCEAN2), window documented;
- EVERY clip with sound: last event + its duration ≥ 80% of clip length,
  OR a documented reason (splice/window); clustering "seconds of sound → silence"
  = ACCEPTANCE FAILURE;
- video length of cinematic members == chain window (±1 frame);
- fingerprint ≥8 clips (own correlation at expected start, control ≈0);
- v1/v2 untouched (md5 sample), git: zero commits.
Acceptance: all of the above in numbers; failures — list with reasons.

== T5. REPORT + LISTENING LIST ==
run/REPORT-M003.md (Step/Done/Gate/Not done/Next, numbers, discrepancies — honestly) +
run/LISTEN-V3.tsv: 15 members by category (MANDATORY BRIDGE, BOAT, SUNRISE, PIGGY,
DEATH, TOADY, CHIEF2, DROEK1C, DRA_FACE, PUMP4, TAUNT, DAWN +3 of choice) with paths
run/movies-v3/*.mp4.

== PROHIBITIONS ==
extracted/, game/audio/wav (masters), v1/v2 artifacts — read-only. Basalt :8082 and
/opt/*-services — prod. No git commit/push. Gate failed — stop. Do not pass off
structure as quality: every sound — with evidence, every clip — with distribution.
