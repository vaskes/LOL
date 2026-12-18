# SEMANTICS-V3 — full survey of the TIM chain clock, windows, events (M003 / T0)

Ground truth: lolcore sources in the worker sandbox (/workspace/wt-ARCH/lolcore):
game/script/script_tim.cpp (1460 lines, read in full), game/script/script_lol.cpp
(external opcode tables 3252–3325, tlol_* implementations), game/graphics/animator_tim.cpp
(262 lines, read in full), game/sound/sound.cpp + game/sound/sound_lol.cpp (sfx chain),
game/engine/lol.cpp + game/engine/kyra_v1.cpp (tick), game/sequence/sequences_lol.cpp
(intro/outro launch). Data: port/data/tim.json (145 TIMs), cross-checked byte-for-byte
against extracted/data/eng/startup.pak/LOLINTRO.TIM (AVTL, little-endian,
script_tim.cpp:173–174 READ_LE_UINT16).

This document answers T0. Section 12 reproduces BRIDGE with numbers; section 13 builds
the BOAT window. Section 14 lists every discrepancy between the architect's defect
numbers and the engine/data truth — reported, not silently fixed.

## 1. The chain clock model: real time, not instruction counts

TIMInterpreter::exec() — script_tim.cpp:383–450:

- On first entry, func[0].ip = avtl, func[0].nextTime = func[0].lastTime = getMillis()
  (script_tim.cpp:388–391). The clock is the host real-time clock (milliseconds).
- The execution gate (script_tim.cpp:407):
  `while (cur.ip && cur.nextTime <= _host->getMillis() && running)` — an instruction
  runs only when its scheduled time has arrived in REAL time.
- After each instruction (script_tim.cpp:440–444):
  `cur.ip += cur.ip[0]; cur.lastTime = cur.nextTime; cur.nextTime += cur.ip[1] * _vm->tickLength();`
  — ip advances first, so the delay word added is the delay of the NEXT instruction.
- Instruction record layout (built byte-identical to the 1994 file, script_tim.cpp:204–208):
  word0 = length in words, word1 = delay, word2 = opcode | flags<<8, word3.. = params.
  exec reads opcode from word2 (script_tim.cpp:414) and params from word3 (416).
- tickLength: kyra_v1.cpp:64–67 — gameSpeed = 60 (PC; 50 on Amiga),
  `_tickLength = (uint8)(1000.0 / _gameSpeed)` = **16 ms**. Accessor kyra_v1.h:185.
  Used at script_tim.cpp:443, 1091, 1408.

Consequence — the scheduled time of instruction k of a chain (k ≥ 1):

    t(k) = T0 + 16 ms × Σ(i=1..k) delay(i)

where delay(i) is the delay word of instruction i itself, and T0 is the time
instruction 0 executes. Instruction 0's own delay word is never consumed (it would
only matter if some instruction jumped back to it). Each instruction's delay field
is the gap BETWEEN the previous instruction and this one. The chain is NOT
one-instruction-per-tick: delays of 60, 8, 5, 120 ticks etc. are real data, verified
byte-identical between tim.json and the original 1994 AVTL (section 14.1).

Launch paths:
- Intro: showIntro() — sequences_lol.cpp:258–320; loads LOLINTRO.TIM with the INTRO
  opcode table (sequences_lol.cpp:272); loop calls `_tim->exec(intro, false)`
  repeatedly (sequences_lol.cpp:296) with `_host->delayMillis(10)` (313). exec() is
  re-entered every ~10 ms; each call resumes every function from its cur.ip.
- Outro: LOLFINAL.TIM with the OUTRO table (sequences_lol.cpp:1151).
- In-game cinematic TIMs: script_lol.cpp:1350
  `_activeTim[stackPos(0)] = _tim->load(file.c_str(), &_timIngameOpcodes);` — the
  INGAME opcode table; interpreter TIMInterpreter_LoL (lol.cpp:1154).
- TIM data path: script_tim.cpp:285–297 — the port reads port/data/tim.json
  (buildTimFromData, 184–275); the 1994 file is only the --no-pack oracle (299–340).

## 2. The movie window = op2 .. op3, slots, functions

- op2 (0x02) cmd_initWSA — script_tim.cpp:886–951. Params:
  param[0] = slot (0..kWSASlots-1), param[1] = string index into tim->text (the WSA
  name, read at 895), param[2] = x, param[3] = y (int16; -1 → 0 for non-demo, 750–753),
  param[4] = offscreen, param[5] = wsaFlags. The LoL override initAnimStruct
  (1217–1274) is called with frameDelay = 10 ticks (930) — that frameDelay only feeds
  the animator's script-driven part path (section 4), not op6.
  Special cases: LAMP skipped in TENT/TENT2 scenes (902–915); SITEFLAG animation
  always left out (922–928, operator ruling 17.12).
  wsaFlags bits (base initAnimStruct 693–828): 0x02 fade/clear, 0x04 load <NAME>.CPS
  background and draw frame 0 over it (764–790, displayFrame(0,...) at 789),
  0x10 open-flag bit. LoL version draws frame 0 at 1258 when wsaFlags & 7.
- op3 (0x03) cmd_uninitWSA — 953–971: param[0] = slot; animator reset; if the slot
  was offscreen the WSASlot struct survives (anim = 0), otherwise the whole slot is
  zeroed (967). The window for that slot's WSA closes here.
- Slots: TIM::kWSASlots = 6 (script_tim.h:158). Functions: TIM::kCountFuncs = 10
  (script_tim.h:143). A TIM may hold several chains (tim.json "chains"; head = entry
  points, script_tim.cpp:196–210, checked 216–222). Only func[0] starts by itself
  (388–391); other chains start via op4 cmd_initFunc (973–981) or op26
  cmd_initFuncNow (1135–1141). exec() round-robins func[0..9], each with its own
  ip/nextTime, all gated by the same real-time clock (396–446).
- Window definition used by v3: for member M referenced by op2 in chain F, the window
  is [t(op2 executing), t(op3 for the same slot executing)] on F's scheduled clock,
  window-relative. Multiple op2/op3 pairs for one slot in one chain → one window per
  pair; windows across chains run concurrently.

## 3. Event time = window-relative, one clock for video and audio

Every op6 / op10 / ext-sound event executes on the same scheduled clock as the frames
(section 1). The time of an event is its instruction's t(k); the window-relative time
is t(k) − t(op2). There is no separate "sound clock": cmd_playVocFile
(script_tim.cpp:1045–1057) plays at the moment the instruction executes, and
voicePlay (sound.cpp:297–307) starts the wav immediately and RETURNS its length in ms
(304–306) — the engine does not wait for it; the next instruction is already scheduled.
Video and audio of one chain must therefore be laid out on ONE timeline:
t_event(window) for audio, t_frame(window) for video. This is the process-level fix
the architect demands (defect #3); v2 violated it by placing audio at absolute
chain-instruction time (instr×16) inside a clip paced by the WSA's own frame delay.

## 4. Frame pace in cinematics: op6 × chain delay, NOT the WSA's own delay

- op6 (0x06) cmd_wsaDisplayFrame — 990–993:
  `_animator->displayFrame(param[0], _drawPage2, param[1])` → TimAnimator::displayFrame
  (animator_tim.cpp:117–126) → `anim->wsa->displayFrame(frame, page, x, y, ...)` (123).
  param[0] = slot, param[1] = explicit 0-based frame number (playPart calls
  displayFrame(i-1,...) for 1-based i, animator_tim.cpp:237–245, confirming 0-based).
  The chain names every frame; the WSA's own per-frame delay is NOT consulted on this
  path. The pace of frame k+1 is delay(k+1) of the op6 instruction — in ticks × 16 ms.
- The animator's own frameDelay path (animator_tim.cpp:149 start, 200 partDelay,
  215 nextFrame += frameDelay×tick, 224; playPart 227–252 delays per frame at 238–250)
  is the SCRIPT-driven animation path (in-game parts, olol_* animations), where
  frameDelay comes from the script (LoL initAnimStruct passes 10 ticks = 160 ms,
  script_tim.cpp:930 → 1217/1256/1271). It does not pace op6 chains.
- v1/v2 video timing (run/segments-T2.json delay_ms — 160 ms for BRIDGE.WSA and
  BOAT.WSA) is the WSA-header frame delay: a tooling quantity, not the engine's op6
  pace. The engine's op6 pace for BRIDGE is 128 ms/frame (8-tick delays), for BOAT
  also 128 ms/frame (section 13).

## 5. Loops: op20 / op21 / op22

- op20 (0x14) cmd_setLoopIp — 1074–1077: loopIp = cur.ip (the setLoopIp instruction
  itself). LoL override 1376–1393: when speech is enabled and a line is playing
  (snd_updateCharacterSpeech()==2) the same; otherwise it skips ahead to op21
  (advanceToOpcode(21), 1281–1317).
- op21 (0x15) cmd_continueLoop — 1079–1095: if no loopIp → return −2 (function stops
  its inner loop). Otherwise func.ip = func.loopIp; optional random wait:
  `nextTime += (rand(0,0x8000) × factor / 0x8000) × tickLength` (1087–1092); return −2.
  −2 stops the inner while (423–425) but ip now points into the loop, so the NEXT
  exec() call resumes there. Loop body = the instructions after setLoopIp through
  continueLoop (the `if (cur.ip)` block at 440–444 advances past the loop head after
  the jump). Iteration pace = Σ delays of the body (+ optional random factor);
  a FULL iteration is every pass through the body until something clears loopIp or
  the window closes. LoL override 1395–1413 adds the speech gate.
- op22 (0x16) cmd_resetLoopIp — 1097–1100: loopIp = nullptr (next continueLoop
  returns −2 and the loop ends). Also exec's switch case 22 (432–434) clears loopIp
  when an external opcode returns 22.
- op23 (0x17) cmd_resetAllRuntimes — 1102–1108: for every function with ip,
  nextTime = getMillis(). In a scheduled simulation this is a no-op when the chain
  is on schedule (it re-bases the clock to "now"); in the real game it can only DROP
  backlog (never lengthen a delay). In BRIDGE/BOAT it sits immediately after op2 with
  delay 0 — no effect on the scheduled timeline.

## 6. Dialogue: op28 / op29 do not pause the scheduled clock

- op29 (0x1D) cmd_dialogueBox (LoL only, 1435–1457): sets up dialogue buttons,
  procParam = func, clickedButton = 0, returns **−3**.
- exec's −3 case (427–430): `procFunc = _currentFunc; dlgFunc = -1;` — running is NOT
  cleared: the chain CONTINUES executing its instructions; the dialogue box stays open.
  Between instructions (cnt>0) the loop calls op28 (399–400, 409–410).
- op28 (0x1C) cmd_processDialogue (LoL, 1415–1433): polls the GUI; when a button is
  clicked (res ≠ 0 and procParam): snd_stopSpeech, loopIp = 0, dlgFunc = procFunc,
  procFunc = −1, clickedButton = res, advanceToOpcode(21). Base-table op28/op29 are
  cmd_return(1)/cmd_return(n1) (113–115) — no-ops outside LoL.
- Net effect on the chain clock: NONE in the scheduled model — delays keep accumulating;
  the dialogue only injects button state and (via advanceToOpcode) can move ip.
  Neither the BRIDGE nor the BOAT window contains op28/op29 (verified on the chains).

## 7. External opcodes (op25 / 0x19) — which ones play sound

cmd_execOpcode — script_tim.cpp:1110–1133: opcode = *param++, dispatched through the
TIM's opcode table (bounds-checked 1122). Tables (script_lol.cpp:3252–3325):

- INTRO (8 entries, 3254–3267): 0x00 tlol_setupPaletteFade (2598), 0x02 tlol_loadPalette
  (2605), 0x03 tlol_setupPaletteFadeEx (2612), 0x04 tlol_processWsaFrame (2621–2647,
  VIDEO: displays a WSA frame scaled into a region), 0x05 tlol_displayText (2649).
  No sound opcode in the intro table.
- OUTRO (16, 3269–3294): 0x00/0x02/0x03 as intro; 0x05 tlol_fadeInScene, 0x06/0x07
  tlol_unusedResourceFunc, 0x08 tlol_fadeInPalette, 0x0B tlol_fadeOutSound,
  0x0C tlol_displayAnimFrame (VIDEO), 0x0D tlol_delayForChat, 0x0E tlol_displayText
  (voice possible via $-text, section 8).
- INGAME (17, 3296–3324): 0x00 tlol_initSceneWindowDialogue, 0x01 restore,
  0x03 tlol_giveItem, 0x04 tlol_setPartyPosition, 0x05 tlol_fadeClearWindow,
  0x06 tlol_copyRegion, 0x07 tlol_characterChat, 0x08 tlol_drawScene, 0x09 tlol_update,
  0x0A tlol_clearTextField, 0x0B tlol_loadSoundFile (preload), 0x0C tlol_playMusicTrack,
  0x0D tlol_playDialogueTalkText, **0x0E tlol_playSoundEffect (2801–2804)**,
  0x0F tlol_startBackgroundAnimation, 0x10 tlol_stopBackgroundAnimation.

Sound chain for ingame 0x0E (the BOAT case):
tlol_playSoundEffect (script_lol.cpp:2801–2804) → snd_playSoundEffect(param[0], −1)
(sound.cpp:521–523) → KyraEngine sound_lol.cpp:195–245:
- vocIndex = _ingameSoundIndex[track×2], prIndex = _ingameSoundIndex[track×2+1]
  (sound_lol.cpp:207, 220) — the sfx index table is PAIRS (loadRawDataBe16,
  staticres_lol.cpp:401; strings from kLoLIngameSfxFiles, 466–473).
- priority from prIndex (208); volume quantized through volTable1/volTable2 (210–218);
  volume −1 → 255.
- if _ingameSoundList[vocIndex] ≠ "EMPTY": _sound->voicePlay(name, 0, volume, priority,
  isSfx=true) (229–230) → wavFileOf (sound.cpp:218–277): index candidates → prefix
  "sfx/" (240) → language dir (211–216, eng/fre/ger) → score language +2, container +1
  (248–269) → game/audio/wav/<best>.wav.
- no voc → DOS-only MIDI/MT32/PC-speaker track remap (231–240); the port's wav pack
  carries the voc names, so this branch is not taken for the port.
- kClosedWayTrack 19 → kWallHitTrack 135 remap (sound_lol.cpp:196–199).

BOAT check: ext opcode 14, param 47 → vocIndex = kLoLIngameSfxIndex.records[94] = 65 →
kLoLIngameSfxFiles.strings[65] = "OCEAN2" → game/audio/wav/sfx/voc.pak/OCEAN2.wav
(9.296 s, measured). Matches the architect's "track 47 → vocIndex 65".

## 8. Volume parameter

- op10 param[1] = volume percent → `volume = (param[1] * 255) / 100` integer
  (script_tim.cpp:1047), passed to voicePlay (1050). Examples (BRIDGE window):
  60→153, 40→102, 65→165, 85→216, 90→229, 95→242, 100→255, 80→204, 75→191,
  70→178, 50→127.
- op7 cmd_displayText (995–1001) → displayText (464–580): a text starting with
  `$file$` plays voicePlay(filename, nullptr, 255, 255, !talkie) (499–500) — full
  volume. Not present in the BRIDGE/BOAT windows.
- ext 0x0E: volume −1 → 255 (section 7).

## 9. Voc slot lifecycle: op8 / op9 / op10

- _vocFiles is `lol::String _vocFiles[120]` (script_tim.h:248) — slots 0..119, so
  op10 indices 22..29 in the BRIDGE window are valid voc slots.
- op8 (0x08) cmd_loadVocFile — 1003–1037: param[0] = string index, param[1] = voc
  slot; _vocFiles[slot] = tim->text string with the LAST 4 CHARS STRIPPED
  (1034–1035 — unconditional; an extension-less name like "MESNGR" would be over-
  stripped to "ME", but no extension-less name is op8-loaded in LOLINTRO chain0).
  LoL-outro special case: slot 2 → CONGRATA?.VOC by character (1009–1032).
- op9 (0x09) cmd_unloadVocFile — 1039–1043: clears the slot.
- op10 (0x0A) cmd_playVocFile — 1045–1057:
  - slot < 120 and non-empty → voicePlay(name, nullptr, volume, 255, isSfx=true) (1050);
  - else slot == 7 and not talkie → playTrack(7) (1051–1052);
  - else → playSoundEffect(slot) (1053–1054) — the index is re-interpreted as an
    INGAME SFX TRACK (section 7). A slot never loaded (or unloaded by op9) therefore
    plays an sfx, not silence — v3 must resolve the slot state at the event instruction.
- BRIDGE window lifecycle (chain0): op8 at instr 1–6 (slots 43,22,23,24,56,57 ←
  strings 0–5); op9 at 222–225 (slots 43,22,23,24); op8 at 227–233:
  slot25←strings[12] galupwd1.voc, slot26←strings[13] galupwd2.voc,
  slot22←strings[14] galuprd1.voc, slot23←strings[15] galuprd2.voc,
  slot28←strings[16] portcul.voc, slot29←strings[17] portcul.voc,
  slot27←strings[18] bigslam.voc; op9 at 353–359 (after the window).
  ⇒ the 22 op10 events resolve to: 22=galuprd1, 23=galuprd2, 25=galupwd1,
  26=galupwd2, 27=bigslam, 28=portcul, 29=portcul.
  The architect's defect-#1 mapping "28=frank6.voc, 22=MESNGR, 23=RICH3, 29=pick1,
  27=frank8, 25=frank11, 26=frank3" is strings[slot] read directly — WRONG (those
  strings are loaded into OTHER slots later in the chain, instr 595–603). v2's trace
  resolved the names correctly through the op8 table (PORTCUL/GALUPRD/GALUPWD/BIGSLAM).

## 10. Opcode → behavior + time table (line references)

| op | name | behavior (script_tim.cpp unless noted) | time semantics |
|----|------|----------------------------------------|----------------|
| 0x00 | initFunc0 | clear wsa slots, func[0].ip=avtl, lastTime=now (864–871) | immediate |
| 0x01 | stopCurFunc (base 873–879, −2) / stopAllFuncs (LoL 1364–1374, waits dialogue, ip=0 all, −1) | stops function(s) | immediate |
| 0x02 | initWSA (886–951) | open WSA in slot, params section 2; WINDOW OPENS | executes at t(k) |
| 0x03 | uninitWSA (953–971) | close slot; WINDOW CLOSES | executes at t(k) |
| 0x04 | initFunc (973–981) | start chain f | immediate |
| 0x05 | stopFunc (983–988) | stop chain f | immediate |
| 0x06 | wsaDisplayFrame (990–993) | display frame param[1] of slot param[0] (animator_tim.cpp:117–126) | VIDEO event at t(k) |
| 0x07 | displayText (995–1001 → 464–580) | draw text; $file$ → voicePlay 255 (499–500) | AUDIO event at t(k) |
| 0x08 | loadVocFile (1003–1037) | _vocFiles[p1] = text[p0] − 4 chars | state, no time |
| 0x09 | unloadVocFile (1039–1043) | clear slot | state |
| 0x0A | playVocFile (1045–1057) | voicePlay vol=p1×255/100 (1047–1050) / track7 / playSoundEffect(p0) | AUDIO event at t(k) |
| 0x0C | loadSoundFile (1059–1067) | preload sound+sfx file | state |
| 0x0D | playMusicTrack (1069–1072) | playTrack(p0) | music, not member audio |
| 0x14 | setLoopIp (1074–1077; LoL 1376–1393) | loopIp = ip | state |
| 0x15 | continueLoop (1079–1095; LoL 1395–1413) | ip=loopIp, optional rand×factor wait (1087–1092), −2 | loop pace = Σ body delays |
| 0x16 | resetLoopIp (1097–1100) | loopIp=null | state |
| 0x17 | resetAllRuntimes (1102–1108) | nextTime=now all funcs | re-base clock |
| 0x19 | execOpcode (1110–1133) | external table[p0], params p1.. | per table |
| 0x1A | initFuncNow (1135–1141) | ip=avtl, times=now | immediate |
| 0x1B | stopFuncNow (1143–1149) | ip=null, times=now | immediate |
| 0x1C | processDialogue (LoL 1415–1433; base return(1)) | dialogue poll; click → loopIp=0, advance to op21 | no clock pause |
| 0x1D | dialogueBox (LoL 1435–1457, −3; base return(n1)) | open dialogue; chain continues (427–430) | no clock pause |

exec() return handling: −1 → loop=false, running=false, _currentFunc=11 (417–421);
−2 → running=false (423–425); −3 → procFunc=cur, dlgFunc=−1, chain continues (427–430);
22 → loopIp=null (432–434); default → continue (436–437).

External opcode tables: script_lol.cpp:3252–3325 (intro 3254–3267, outro 3269–3294,
ingame 3296–3324). Sound-playing ext opcodes: ingame 0x0E playSoundEffect (section 7);
outro 0x0E displayText (voice via $-text); intro 0x04 / outro 0x0C are video.

## 11. wav resolution and language

sound.cpp:218–277 wavFileOf: name → index candidates (wavCandidatesOf, ~150–209;
container path "ENG/INTROVOC.PAK/NAME" selects the container, 224–232, 256–263);
prefix "sfx/" for isSfx=true, "voice/" otherwise (240); language dir eng/fre/ger
(211–216) scores +2 (253–254); fallback to the first candidate (271–273).
voicePlay (297–307) returns the played length in ms. v3 bakes from the engine-selected
path (eng): the BRIDGE-window sounds live at
game/audio/wav/voice/eng/introvoc.pak/{GALUPRD1,GALUPRD2,GALUPWD1,GALUPWD2,BIGSLAM}.wav
and game/audio/wav/sfx/eng/introvoc.pak/PORTCUL.wav; OCEAN2 at
game/audio/wav/sfx/voc.pak/OCEAN2.wav (no language variant).
Measured durations (eng paths): GALUPRD1 0.345 s, GALUPRD2 0.314 s, GALUPWD1 0.357 s,
GALUPWD2 0.336 s, PORTCUL 0.511 s, BIGSLAM 0.845 s, OCEAN2 9.296 s.

## 12. BRIDGE reproduced with numbers (defect #1)

Data path verified: port/data/tim.json LOLINTRO.TIM chain0 ≡ extracted eng startup.pak
LOLINTRO.TIM AVTL — walked both, 1321/1321 instructions identical (delay, op, flags,
params), 0 mismatches. (tim.json stops 22 instructions early: the original tail
1321–1342 is dead code — two SITEFLAG/LAMP slot-2 windows after the final op1
stopCurFunc at instr1320, unreachable because op1 nulls ip, 873–879. Harmless.)

Architect's defect-#1 model (as stated): window = 118 instructions × 1 tick × 16 ms =
1888 ms; 94 op6 = 1 per frame at 16 ms; 22 op10 events at (instr−234)×16 = 64..1840 ms;
slot→strings[slot] names. v2 behavior reproduced from artifacts: clip 15.040 s
(= 94 × 160 ms, segments-T2.json BRIDGE.WSA delay_ms=160; ffprobe run/movies-v2/
BRIDGE.WSA.mp4 = 15.040 s); audio placed at instr×16 absolute ms — first PORTCUL
238×16 = 3808 ms, last BIGSLAM 349×16 = 5584 ms (run/AUDIO-V2-TRACE.tsv BRIDGE row);
audio-v2/BRIDGE.WSA.wav = 15.04 s; silence from 5584+845 = 6429 ms to the end =
8.61 s (9.46 s measured from the last event START — the architect's "9.5 s").

TRUE engine model (section 1 + byte-verified delays; window = instr234 op2 .. instr352 op3):

- Window: 0 .. 13232 ms (Σ delays 235..352 = 827 ticks × 16 ms). NOT 1888 ms.
- instr234 op2: slot1, name strings[19]="BRIDGE", x=−1, y=−1, offscreen=0, flags=22
  (0x16: fade bit + CPS-background bit; base initAnimStruct draws frame 0 over
  BRIDGE.CPS at t=0, script_tim.cpp:789).
- instr235 op23 resetAllRuntimes (no-op on schedule).
- 94 op6 frames: frame0 re-displayed at t=960 ms (instr236 delay=60 ticks);
  frames 1..88 at 128 ms steps (delay=8); frames 89..93 at 80 ms steps (delay=5,
  instr 346–348, 350–351); frame93 from t=11312 ms held 1920 ms until UNINIT
  (instr352 delay=120 ticks). NOT 16 ms/frame, NOT 160 ms/frame.
- 22 op10 events, window-relative ms (t = 16×Σ delays from instr235):
  1088(s28 PORTCUL v60), 1728(s28 v60), 2368(s28 v60), 3008(s28 v60), 3648(s28 v60),
  4288(s22 GALUPRD1 v40), 4800(s23 GALUPRD2 v65), 5280(s22 v85), 5760(s23 v90),
  6240(s23 v95), 6720(s22 v100), 7200(s25 GALUPWD1 v80), 7680(s26 GALUPWD2 v75),
  8160(s22 v70), 8640(s23 v60), 9120(s22 v50), 9248(s29 PORTCUL v60), 9712(s29 v60),
  10112(s29 v60), 10512(s29 v60), 10912(s29 v60), 11152(s27 BIGSLAM v80).
  Instruction indices exactly as the architect listed: 238,244,250,256,262,268,273,
  274,275,276,277,288,299,310,318,319,321,327,333,339,345,349.
- Sound coverage (engine-selected wavs, durations section 11): first sound ends
  1088+511=1599 ms; every gap between consecutive sound END and next START ≤ 167 ms
  (max: 166–167 ms in the 4800..9120 block); two overlaps (9120/9248, 9248/9712,
  9712/10112, 10112/10512, 10512/10912, 10912/11152 — starts inside the previous
  sound's body). Last sound BIGSLAM ends 11152+845 = 11997 ms = 90.7 % of the window.
  ⇒ NO silence gap > 500 ms inside the window under the true model.
- v2's defect confirmed in substance: absolute-time placement (3808..5584 ms) inside a
  15.04 s WSA-delay-paced clip → sound clustered at 3.8..6.4 s, 8.6 s silent tail, no
  sync with the picture.

Discrepancies vs the architect's numbers (reported, see 14): window 13232 vs 1888 ms;
events 1088..11152 vs 64..1840 ms; frame pace 128/80 ms vs 16 ms; names via op8 table
vs strings[slot].

## 13. BOAT window built (defect #2)

BOAT.TIM: 1 chain, 71 instructions (tim.json; strings = ["BOAT"]).

- instr0 op24 (0x18 cmd_return(1) — no-op), instr1 op2: slot0, strings[0]="BOAT",
  x=112, y=0, offscreen=0, flags=169 (0xA9), instr2 op23 resetAllRuntimes,
  instr3 op25 execOpcode(0x0E playSoundEffect, 47) → OCEAN2 (section 7).
- instr4..68: 65 × op6 slot0, frames ping-pong 0..16, 15..0, 1..16, 15..0
  (17 unique frames), every delay = 8 ticks = 128 ms.
- instr69 op3 UNINIT slot0 (delay 0), instr70 op1 stopCurFunc.
- Window (true model): t(INIT) = 0; t(op6 #k) = 128×(k+1) ms; UNINIT at
  16×(65×8) = **8320 ms**. Window = 8320 ms. 65 displayed frames over 17 images.
- OCEAN2 executes at t = 0 ms (delays 1..3 all 0). v2 placed it at 48 ms
  (= instr3×16, absolute-instruction model) — a 48 ms offset; the architect's
  corr 0.997 on the v2 file is consistent with that.
- OCEAN2 duration 9.296 s > window 8.320 s → audio tail 0.976 s past UNINIT.
  v3 clip length = max(video 8.320, audio 9.296) = 9.296 s (T3 rule), last frame
  held over the tail.
- v1 artifact: run/movies/BOAT.WSA.mp4 = 2.720 s (= 17 frames × 160 ms, silent —
  the operator's "v1 silence"). v2 artifact: run/movies-v2/BOAT.WSA.mp4 = 9.344 s,
  run/audio-v2/BOAT.WSA.wav = 9.344 s (OCEAN2@48 ms + 0.048 s pad) — audio-correct
  per the architect (corr 0.997), confirmed present here.

## 14. Discrepancies: architect's defect numbers vs engine/data truth

Reported per the contract-vs-code rule; v3 is built on the ENGINE truth (the task
names the lolcore sources ground truth), the architect's numbers are reproduced as
their model wherever quoted.

1. **Timing model.** Defect #1 states "window = 118 instructions × 1 tick × 16 ms =
   1888 ms" and events at (instr−234)×16 = 64..1840 ms. The engine adds each
   instruction's OWN delay word × 16 ms to nextTime (script_tim.cpp:443), and the
   delay words are real data: 60, 8, 5, 120 ticks inside the BRIDGE window.
   tim.json is byte-identical to the original 1994 AVTL (0/1321 mismatches), so the
   delays are not an extraction artifact. True numbers: window 13232 ms, events
   1088..11152 ms, frame pace 128 ms (80 ms for the last 5 frames). The
   one-instruction-one-tick model holds only if every delay word is 1 — false here.
2. **Slot→string mapping.** Defect #1 maps op10 slots through strings[slot]
   (28=frank6.voc, 22=MESNGR, ...). The engine resolves a slot through the op8
   load table (script_tim.cpp:1003–1007); in the BRIDGE window that yields
   portcul/galuprd1/galuprd2/galupwd1/galupwd2/bigslam (section 9). v2's trace had
   the correct names; the architect's mapping does not match the chain data.
3. **"Frames at 16 ms".** op6 frames are paced by the chain delays (8 ticks = 128 ms
   for BRIDGE/BOAT), not 16 ms and not the WSA's own 160 ms. The architect's core
   point stands — v1/v2 used the WSA's own 160 ms (segments-T2.json), which is a
   tooling quantity the op6 path never reads (section 4) — but the true pace is 128 ms.
4. **BOAT OCEAN2@48 ms.** True scheduled time is 0 ms; 48 ms is the absolute-
   instruction model (3×16). Harmless offset (corr 0.997 measured by the architect),
   but v3 places it at 0 with evidence TIM:BOAT:chain0:instr3:ext14.
5. **Consequence for T4 acceptance.** The T4 BRIDGE criteria (clip ≈1888 ms ±1 frame,
   first sound ≤100 ms) encode the one-tick model and CANNOT be met by any clip built
   from the real chain data (window 13232 ms, first sound 1088 ms). v3 reports them
   as contract-vs-code mismatches with the numbers above instead of fudging the media.
   The SPIRIT of T4 (sound spread over the whole window, no "seconds of sound →
   silence", last sound ≥80 % of clip) IS met under the true model: max internal gap
   167 ms, last sound ends at 90.7 % of the window (section 12).
6. tim.json truncates 22 dead-code tail instructions of LOLINTRO chain0 (section 12)
   — no window member lost; noted for the census (other TIMs may carry the same
   truncation; v2 census is unaffected because the tail is unreachable).

## 15. What v3 takes from T0 (rules for T1/T2)

1. Scheduled time t(k) = 16 ms × Σ delay(i), i = 1..k, per chain; window-relative to
   the op2. op23 re-bases (no-op on schedule). No real-time catch-up modelling needed
   for pre-baked media; the scheduled timeline IS the game timeline when on schedule.
2. Cinematic member clip = [window start, window end] from op2..op3 of the referencing
   chain; video = the op6 frame sequence at chain pace (frame0 may also be drawn by
   initAnimStruct when wsaFlags & 4 / LoL & 7 — held from t=0); audio = op10/ext14/
   op7 events at their scheduled times with vol = param×255/100 (ext14: 255).
3. Script-driven members (WSA played through the animator part path, no op2..op3
   window in a TIM chain): keep the v2 behaviour (own delay), do not break it.
4. Loops: simulate FULL iterations (op20/21/22) — every pass through the body
   contributes its events at accumulated delay time; op22/op23-end conditions stop it.
5. Slot state at event time decides op10 resolution (loaded name vs playSoundEffect
   fallback); op9 before op10 ⇒ sfx track, not voice.
6. wav from the engine-selected path (eng language, sfx/ vs voice/ by isSfx=true).
7. Every sound gets evidence TIM:<file>:chain:<instr>:op; every silence gets the
   negative evidence (no sound op in the window / slot not loaded).
