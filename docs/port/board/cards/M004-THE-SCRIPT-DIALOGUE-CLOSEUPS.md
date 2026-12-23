# M004 — THE SCRIPT DIALOGUE CLOSE-UPS (v4)

- Executor: Worker M004 (QwenFlash@llmhost1, session local-5e49...74eed9), dispatched 2026-12-18 ~12:15 UTC, 21600 s/300 turns
- Tickets: M004-prompt.md (appendix): research of the script-driven dialogue close-up mechanism
  (LEVEL8/22/23 + scene TIMs), class inventory, script-scene simulator (one clock for video and
  audio), rebuild into v4, acceptance on the operator core-6, LISTEN-V4.
- Status: **IN PROGRESS** — T0 done (run/SEMANTICS-V4-SCRIPT-SCENES.md: clock model, blocking
  primitives with cpp:line evidence; self-check ACCEPT: window 2688 ms = 1344 + 4x336, five
  playAnimationPart passes at delay 7; voice ACCEPT2@t0 via playSoundEffect(118)) and T1 done
  (run/T1-V4-CLASS.tsv: 141 of 246 silent-in-v3 members have TIM/call-site ties; 33 tim+callsite,
  6 tim-only, 102 callsite-only). Architect validation of T0/T1: ACCEPTED (independent probes:
  no tim.json string table contains BIGVIC/BRUFRANK/COMNDR2/ACCEPT — the binding runs through the
  script initAnimStruct(stringIdx) -> M.strings; scene-TIM names are scene strings, e.g. DARKVIC.TIM
  animates BIGVIC.WSA). Gate PASS; GO sent 2026-12-18 ~13:05 UTC (admission 9979cce8, session msgs 220).
- Acceptance core-6: ACCEPT (audio ACCEPT2@~0 corr >=0.9 AND video 2688 ms +-1 frame), BIGVIC,
  BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM must SPEAK; distribution rule (last event + duration >= 80%
  of clip or documented reason); v1/v2/v3 untouched; zero commits by the worker.

---

## Appendix: original ticket (RU)

You are Worker M004 (media project WSA→video, version v4: SCRIPTED DIALOGUE
CLOSE-UPs — a class that v1/v2/v3 did not cover). This is NOT the LoL port.

Access: `ssh llmhost1` → ROOT=/home/vaskes/loltest/LOL.new; engine sources —
/workspace/wt-ARCH/lolcore in YOUR sandbox (script_tim.cpp, script_lol.cpp,
sound_lol.cpp, sound.cpp, lol.cpp, animator_tim.cpp, sequences_lol.cpp — ground truth).
v1/v2/v3 artifacts — READ-ONLY (run/movies*, run/audio*, run/export*, export/neural*,
run/json*, game/graphics/wsa/*.json, run/SEMANTICS-V3.md). Your own — in v4 directories
(run/movies-v4, run/audio-v4, run/json-v4, export/neural-v4, run/*-V4-*.tsv/md).

FIRST ACTION: `ssh llmhost1 'echo OK'` — no access: report and stop.
After each ticket — report to operator: Step / Done / Gate / Not done / Next, numbers.
Gate failed — stop and report. Didn't measure — say so. Engine truth > architect specs:
if my facts below conflict with the data — follow the data and record the
discrepancy in the report (precedent: M003 D1/D2 — architect misread tim.json layout).

== OPERATOR FEEDBACK ON v3 (2026-12-18, LISTEN-V3 listening) ==
- BOAT, BRIDGE v3 — GOOD (do NOT TOUCH the v3 kinematic model, passthrough).
- ACCEPT.WSA — REGRESSION: "in the first run (v1) it was correct" — v1 produced
  ACCEPT2.wav (1611 ms, track 118) in a 1920 ms clip; v3 made it silent (n=0).
- BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2 — "all without sound. these are close-portraits and they
  say something. yours are all empty". In the game they SPEAK. v1 for BRUCLIFF/BRUFRANK/
  COMNDR2/BRUSAM was also silent — no version covered the class.

== MY MEASURED STARTING POINTS (verify yourself, don't take on faith) ==
- v3 MANIFEST-V3: ACCEPT 1920ms silent n=0; BIGVIC 144ms silent; BRUCLIFF 144ms;
  BRUFRANK 128ms; COMNDR2 1152ms; BRUSAM 144ms — all n_sounds=0.
- v1 json (game/graphics/wsa/): ACCEPT sounds=[ACCEPT2 1611ms track118] delay_ticks=10
  frames=12; BIGVIC sounds=[DORSTNCL 808 track38, BEZEL 2889 track73, 1BOLTC file=""
  track88, 2BOLTC 1724 track87, GOOD1 947 track94] delay_ticks=0 frames=9;
  BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM sounds=[] (COMNDR2 delay_ticks=8 frames=9).
- Levels (member names in script lines, calls via string indices):
  ACCEPT@LEVEL8.INF; BIGVIC/COMNDR2/DARKVIC@LEVEL23.INF; BRUCLIFF/BRUFRANK/BRUSAM@LEVEL22.INF.
- tim.json: BRUCLIFF.TIM, BRUSAM.TIM, DARKVIC.TIM EXIST; ACCEPT/BIGVIC/BRUFRANK/
  COMNDR2 — DO NOT. v3-census: BRUCLIFF/BRUSAM = "no TIM window" (their TIM does not initialize
  its own WSA slot — find out what's in these TIMs: dialogue chains? background? op28/29?).
- v2 candidates BIGVIC (16 asm sites): LEVEL23.INF.asm:2469/2501/2538/2583/2615
  (DORSTNCL×5), 2942/2992 (BEZEL×2), 3628-3694 (1BOLTC/2BOLTC/GOOD1) — v2 classified
  as "monster-trigger tails, no timing". Operator says: BIGVIC SPEAKS → revisit
  the classification, don't take it on faith.
- 1BOLTC.wav is on disk (sfx/voc.pak/1BOLTC.wav), but ABSENT from index.tsv
  (v1 index hole) — look for it by directory traversal (v3 precedent).

== T0. MECHANISM RESEARCH (gate; full-size, like SEMANTICS-V3) ==
How the game assembles voice for scripted dialogue close-ups:
1. Script mechanism: string-index → calls (playAnimationPart/startBackgroundAnimation/
   stopBackgroundAnimation etc. — external opcode table script_lol.cpp 3252-3325 +
   tlol_* implementations); how a portrait member is played (window, frame rate, delays);
   sequencing of script functions (calls, wait/frame delays — script clock).
2. Role of scene TIMs: BRUCLIFF.TIM/BRUSAM.TIM/DARKVIC.TIM — what's inside (op28/29 dialogue,
   op10 voc, ext14 sfx?); how TIM dialogue relates to the script scene and portrait;
   TIMInterpreter dialogue path (script_tim.cpp: op28/29, checkSpeechProgress,
   speechEnabled ~1334, processDialogue).
3. Sound: sound_lol.cpp playSoundEffect/wavFileOf/voicePlay; sequence of voice
   lines in the scene (who starts them and at what ms).
Deliverable: run/SEMANTICS-V4-SCRIPT-SCENES.md (tables opcode/function→behavior+time
with line references; clock model of the script scene). SELF-CHECK: the mechanism MUST
explain (a) ACCEPT2@~0 in the pedestal scene LEVEL8 (v1 was right — operator confirmed),
(b) the voice sequence of BIGVIC (level LEVEL23, 16 asm sites).

== T1. CLASS INVENTORY ==
All 296 members that in v3 are silent/candidates-only AND have a script call-site or
same-name scene TIM → list + count (scope of work). Regression core: ACCEPT,
BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM (+DARKVIC, if included in 296).

== T2. SCRIPT SCENE SIMULATOR ==
Same clock discipline as TIM-sim v3: ONE clock for video and sound; window-relative
event times; every sound — evidence (asm file:line / TIM:chain:instr:op); every
silence — negative evidence; loops/repeats — full iteration.

== T3. REBUILD AFFECTED MEMBERS → v4 ==
run/audio-v4 + MANIFEST-V4, run/movies-v4, run/json-v4, export/neural-v4/<M>/{clip.mp4,
audio_16k.wav,frames/}. Cinematic members (v3-validated: BOAT, BRIDGE,
SUNRISE, PIGGY, DEATH, RETURN1, CLOSEUP, SPARKLE and the remaining 42) — PASSTHROUGH from v3 without
changes; script-parts passthrough v2 — keep. Rebuild only class T1.

== T4. ACCEPTANCE (content) ==
- Core of 6 (ACCEPT, BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM): voice EXISTS;
  fingerprint: ACCEPT→ACCEPT2 corr@start; BIGVIC→first voice of its sequence;
  BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM→first found voice;
- distribution rule: «seconds of sound → silence» = FAIL; last event + its
  duration ≥ 80% of clip length OR documented reason;
- video length == scene window; v1/v2/v3 untouched (md5 sample); git: zero commits.

== T5. REPORT + LISTENING LIST ==
run/REPORT-M004.md (Step/Done/Gate/Not done/Next, numbers, discrepancies honestly) +
run/LISTEN-V4.tsv: core-6 + members of class T1 (paths run/movies-v4/, listen_for).

== PROHIBITIONS ==
v1/v2/v3 read-only; extracted/, game/audio/wav — read-only. Basalt :8082 and /opt/* —
prod. No git commit/push. Gate failed — stop. Every sound — with proof;
every silence — with negative evidence; do not pass structure off as quality.
