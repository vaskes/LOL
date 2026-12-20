# M006 T0 — the engine-truth source model of the 296 WSA members (v6, REPAIRED)

Status: Phase A repair (T0+T1), STOP at the T0/T1 gate. T2 NOT started.
Branch: card/M006.  Date: 2026-12-20.
Tools: `tools/kyra/v6/v6_classify.py` (this model and `run/CLASS-V6.tsv`),
`tools/kyra/v6/v6_inventory.py` (the inventory; summary `run/M006-INVENTORY-SUMMARY.md`).
Data on the kit `LOL.new`: `run/CLASS-V6.tsv` (296 rows + header),
`run/INVENTORY-V6.tsv`, `run/json-v6/inventory-v6.json`,
`run/M006-INVENTORY-SUMMARY.md`.

## 0. The source tree (the F1 repair — this supersedes the rejected delivery)

The engine truth is **repo main f594** (`/workspace/wt-M006/lolcore`, identical
to the kit `/home/vaskes/loltest/LOL/lolcore`, `script_tim.cpp` md5
`b4edaa4dbf86ce1f841825e317debc41`, 1460 lines). The rejected delivery read
`lolcore` from the kit `LOL.new` (a stale 2026-12-15 copy, `script_tim.cpp`
md5 `45a2acd6335ceb989407288c0c40bd90`, 1382 lines); every citation and the
conflicts D1/D2/D3 below are re-run against the repo tree. **`LOL.new/lolcore`
is NEVER used as source truth; `LOL.new` is data only** (the scripts, TIMs,
static data, wav index and census are kit data and are unchanged).

The 12 semantic files were diffed repo-vs-`LOL.new`: **identical** —
`sound/sound.cpp`, `sound/sound_lol.cpp`, `sequence/sequences_lol.cpp`,
`graphics/animator_tim.cpp`, `script/script_lol.cpp`,
`resource/staticres_lol.cpp`, `engine/kyra_rpg.cpp` (their citations below are
therefore valid in both trees); **differ** — `engine/lol.cpp`,
`engine/scene_lol.cpp`, `gui/gui_lol.cpp`, `engine/kyra_v1.cpp`,
`script/script_tim.cpp` (their citations below are the repo tree's).

Every number below was measured on the kit on 2026-12-20. The call sites are
the disassembly `docs/port/census/asm/*.asm`; the data is `port/data/tim.json`
(145 TIMs, 149 chains, 5792 instructions), `port/data/static-data-v2.json`,
`game/audio/wav/index.tsv`, `docs/port/scripts/*.lua` (60), `run/CENSUS-V3.tsv`
(296).

## 1. Units, clocks, execution (the card's section 1, verified in the repo tree)

- Tick = 16 ms: `kyra_v1.cpp:64-67` (`_gameSpeed = 50` or `60`,
  `_tickLength = (uint8)(1000.0 / _gameSpeed)`).
- The LoL TIM command table: `script_tim.cpp:1161-1201` (the `COMMAND(...)`
  list of the LoL override): 0 initFunc0/stopAllFuncs/initWSA/uninitWSA,
  4 initFunc/stopFunc/wsaDisplayFrame, 8 loadVocFile/unloadVocFile/playVocFile,
  12 loadSoundFile/return/playMusicTrack, 20 setLoopIp/continueLoop/
  resetLoopIp/resetAllRuntimes, 25 execOpcode/initFuncNow/stopFuncNow,
  28 processDialogue/dialogueBox, 30 return -1. `cmd_initWSA` (op2) at
  `script_tim.cpp:886`; `cmd_loadVocFile` (op8) at `:1003`,
  `cmd_playVocFile` (op10) at `:1021` (`case 2:` volume `(pct*255)/100`).
- **LAMP / SITEFLAG rules: `script_tim.cpp:897-928`** (the F1 correction — see
  D1). The lamp of the camp table (`LAMP` at `:902`) and the prologue camp flag
  (`SITEFLAG` at `:917-928`): in the camp scenes the lamp animation is left out
  and the SITEFLAG animation slot is reset so the lamp function draws nothing
  (`getenv("LOL_TRACE_SCENES")` tracing at `:906`). The card's citation
  reproduces in the repo tree.
- The op25 external tables (`script_lol.cpp:3254-3325`, identical file):
  ingame 17 entries (7 `tlol_characterChat` voice, 13
  `tlol_playDialogueTalkText` voice, 14 `tlol_playSoundEffect` SFX, 15/16
  start/stop background animation), intro 8, outro 16.
- Script primitives (`script_lol.cpp`, identical file): `olol_delay(n)` waits
  n*16 ms (`:317-322`); `olol_playAnimationPart(slot,f0,f1,delay)` plays
  (|f1-f0|+1) frames blocking at delay*16 ms/frame (`:647-653`,
  `animator_tim.cpp:227-252`); `olol_loadTimScript/runTimScript` (`:1345-1363`);
  `olol_setupBackgroundAnimationPart` (`:717-721`) / `start` (`:723-728`) /
  `stop` (`:845-849`).
- The voices are serialized: `snd_playCharacterSpeech` waits while a voice plays
  (`sound_lol.cpp:103-107`, identical file).

## 2. How a WSA member comes into the game (measured; kit data)

- **Script-bound: 151 members.** The literal `olol_initAnimStruct` call sites of
  the 60 asm files name 146 census members; the ONE computed call
  (LEVEL22.INF.asm word 03BA, `sub_03AA`, `olol_initAnimStruct(?, 1, 168, 16,
  0, 40)`) binds 5 more through the computed `M.strings` index: the Lua call
  sites pass a1 = 9/12/16/22/45 = DOR_SADY, DOR_VCTR, DOR_FLCH, DOR_CNCL,
  DOR_BRNO. 146+5 = 151.
- **TIM op2-bound in level TIMs: 51 census members.** 91 `olol_loadTimScript`
  call sites in the asm: 68 literal names (59 distinct TIMs) + 23 computed
  (`(?,?)` x21, `(1,?)` x2). All 23 computed sites resolved by the Lua dataflow
  (see D5).
- **Intro/outro: 24 census members** bound by the op2 of LOLINTRO.TIM /
  LOLFINAL.TIM (+2 non-census: EYE, VIRGIN).
- **Prologue: 29 members.** `kLoLHistory` (static-data id 1008): 30 voices, 25
  unique names; case 22 (`sequences_lol.cpp:908-930`) builds HIST18B/C/D/E
  dynamically. 25+4 = 29.
- **Engine-driven: 45 members** = the 19 literal names opened in logic code
  (BEZEL, CHARGEN, DARKLITE, FIRE, FOG, GETSPELL, GUARDIAN, HAND, ICE, SHATTER,
  **SITEFLAG**, SNOW, SPARK1, SPARK2, SPELLEXP, SWARM, TRUTH, VIPER, WRITING)
  + the formatted families: mists%0d.wsa -> MISTS1..4 (`lol.cpp:3781`),
  litning%d.wsa -> LITNING1..4 (`lol.cpp:3812`), gasexp%0d.wsa -> GASEXP1..3
  (`scene_lol.cpp:1474`), write%0d+e/f/g spells 2..6 -> WRITE2E..6G
  (`lol.cpp:4217`, 15 members). All 45 in the census.
- **Union of the reference sets: 292/296.** The dead: **HIST07, HIST21, NORM,
  SAP** — zero hits in the 60 asm scripts, the 145 TIMs (op2), the engine
  literals and format families, the history table. The card's 4 reproduce.
- Overlaps (the union counts each once): script&levelTIM {CLEANGD, GERIM1,
  GERIM4, GUARD, TOADY}; script&engine {FIRE}; introoutro&engine {FIRE,
  SITEFLAG}.

## 3. The sound sources (the card's section 3, verified)

- **SFX track** `snd_playSoundEffect(track, volume)` (`sound_lol.cpp:180-245`):
  track 19 remapped to 135 WALLHIT; track indexes `_ingameSoundIndex`
  (static-data id 945, 500 records); soundIndex -> `_ingameSoundList` (id 944,
  230 names); `voicePlay(name, 0, volume, priority, isSfx=true)`. Verified:
  track 47 -> OCEAN2, 71 -> ICESPEL2, 118 -> ACCEPT2, 135 -> WALLHIT.
- **The wav resolution** `Sound::wavFileOf` (`sound.cpp:218-277`), reproduced by
  the tools: container +1, candidates of `game/audio/wav/index.tsv`, isSfx
  prefix (`sfx/` vs `voice/`), language eng +2, best score, index order on tie.
  PORTCUL -> the engine picks sfx/eng/introvoc.pak/PORTCUL.wav (isSfx, eng +2).
  The tools never hard-code `sfx/voc.pak/<name>.wav`.
- **The tlk voice naming** `snd_playCharacterSpeech` (`sound_lol.cpp:49-139`):
  pattern2 = `%02d` tlk; pattern1 = `%03X`(id&0x4000) / `%03d`(id<1000);
  id>=1000 -> file3 `@%04d%c.%s` (id-1000, speaker, tlk); else the symbols loop
  file1 `pattern1+speaker+symbol.tlk`, file2 `pattern1+"_"+symbol.tlk`. The tlk
  file = the level (`loadTalkFile` `lol.cpp:2862`, called by loadLevel).
- **TIM op8/op10** (`script_tim.cpp:1003-1037`): op8 stores the string minus the
  last 4 chars; op10 plays `voicePlay(name, nullptr, (pct*255)/100, 255,
  isSfx=true)` — the intro/outro voice mechanism (PORTCUL, GALUPRD1/2, ...).
- **TIM ext7/ext13** (`script_lol.cpp:2750-2754, 2794-2799`): ext7
  `tlol_characterChat(charId, mode, voiceId)`; ext13
  `tlol_playDialogueTalkText(voiceId)` -> `snd_playCharacterSpeech(voiceId, 0)`.
  Verified: LYNN1.TIM plays ext7+ext13 voice ids 14..19 (LYNN1 inventory has
  014A0.02, 015_0.02, 016A0.02, ...); ROLAND1.TIM binds ROLAND1..4, voice ids
  1..10.
- **Script voice chat** `olol_playCharacterScriptChat` (`script_lol.cpp:1508`)
  -> `playCharacterScriptChat` (`lol.cpp:2806`): voice id = stackPos(2);
  `snd_playCharacterSpeech(id, ch, 0)`.
- **characterSays / queueSpeech** (`script_lol.cpp:2545-2569`): characterSays(-2)
  = update (plays the queued speech); queueSpeech sets `_nextSpeechId =
  track+1000, _nextSpeaker = charId`; `snd_updateCharacterSpeech`
  (`sound_lol.cpp:141-161`) plays it when the current voice ends.
- **assignCustomSfx** (`script_lol.cpp:2077-2091`): mutates
  `_ingameSoundList[_ingameSoundIndex[track*2]]` — the track plays the custom
  name afterwards. The inventory applies it per member moment.
- **The animator part sfx** (`animator_tim.cpp:168-225`): a part stores
  sfxIndex/sfxFrame; `TimAnimator::update` fires `snd_playSoundEffect(sfxIndex)`
  when `curFrame == sfxFrame` (`:212-213`); frames advance on frameDelay*16 ms.
- **HistoryPlayer** (`sequences_lol.cpp:828-1021`): voice `PS_<digit><letter>`
  (`voicePlay`, isSfx=false -> voice/ candidates: PS_1A ->
  voice/eng/introvoc.pak/PS_1A.wav, measured); `playWsa` = 15 frames x 3 ticks =
  720 ms; the cases at 870-990; case 29 opens FIRE.WSA (`:938`); CHARGEN.WSA at
  `:343`.
- **The engine spell SFX** (the card's list, verified in the repo tree): spark
  72/162 (`lol.cpp:3158`), ice 71/165 (`:3368`), hand 173/151/18 (`:3687`), mist
  155 + _mistAnimData.sound 155/174/175 (`:3767`, staticres_lol.cpp:1179),
  lightning _lightningProps.sfxId 171/171/170/170/169 (`:3802`, callback
  `:3819`), fog 145 (`:3838`), guardian 156/176 (`:4015`), bezel 73 (`:4097`),
  spellbook _spellBookAnim.soundId (`:4221/4267`) + 95/128/128/168, viper
  148/172 (`:4918`), shatter 166 (`:4976`), truth 99 (`gui_lol.cpp:1413`), gas
  98/167/167/168 (`scene_lol.cpp:1459`, sounds[] `:1463`), darklite 95/91/131,
  swarm 74 (`:3875`).
- **OUT OF SCOPE (evidence, never mixed)**: the environmental SFX
  (`kyra_rpg.cpp:415-446`), the music (op14, `olol_playMusicTrack`,
  `olol_setMusicTrack`, `olol_loadSoundFile`), the `olol_printMessage` feedback.
  The counts are in `run/M006-INVENTORY-SUMMARY.md`.

## 4. The classification (run/CLASS-V6.tsv, 296 rows, 0 unknown) — the F3 repair

The subtype of a script-bound member is decided by **the member's own creation
context**, not the whole scope (the rejected delivery's whole-scope rule saw a
`loadBitmap(.CPS)` in a callee and typed ACCEPT scene-indoor; the arbitrary
">=8-frame part" threshold flipped BRIDGE2/3). The threshold is DROPPED. The
rule, in order:

1. **background-layer / room scene -> `scene-indoor`**: the member's slot is set
   up or started as a background animation (setupBackgroundAnimationPart /
   startBackgroundAnimation on the member's own slot in the binding function),
   OR the binding function's OWN direct calls load a `.CPS` (the scene
   background; callees excluded). BRIDGE1/2/3 (one room scene, bound together)
   are all scene-indoor; the scene audio is shared (shared=1).
2. **speaking portrait -> `portrait-dialogue`**: not a background layer and a
   voice in the member's own moment slice OR a voice call of the binding
   function. The core-6 (ACCEPT, BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM)
   are portrait-dialogue.
3. **`sfx-scene`**: not a background layer, no voice, SFX in the moment.
4. **`ambient-silent`**: none of the above (the negative evidence in the summary).

The other types are unchanged: `other-dead` (4), `prologue-history` (29),
`intro-sequence` (24), `engine-spell` (43), `tim-op2-bound` (26),
`cinematic-tim` (20).

The repaired type census: **scene-indoor 88, portrait-dialogue 44, engine-spell
43, prologue-history 29, tim-op2-bound 26, intro-sequence 24, cinematic-tim 20,
ambient-silent 16, sfx-scene 2, other-dead 4 = 296.**

## 5. The gate numbers (T0, re-measured after the repair)

| what | the card | measured |
|------|----------|----------|
| census members | 296 | 296 (the wsa json equal: true) |
| CLASS-V6 rows / unknown | 296 / 0 | 296 / 0 |
| script-bound | 151 (146+5) | 151 (146 literal + 5 DOR) |
| intro/outro op2 | 24 (+EYE/VIRGIN) | 24 (+EYE, VIRGIN) |
| level-TIM op2 | 51 | 51 |
| prologue | 29 | 29 (25 + 4 dynamic) |
| engine-driven | 45 | 45 |
| union | 292/296 | 292/296 |
| dead | HIST07, HIST21, NORM, SAP | the same 4 |
| unresolved TIM loads | 21 | **23 sites, 23 resolved** (D5) |
| computed initAnimStruct | 1 (LEVEL22 sub_03AA) | 1, resolved (5 DOR) |
| audible / silent / dead | — | **233 / 59 live silent + 4 dead = 63** (F4) |

## 6. The contradictions of the card with the source — corrected against main f594

- **D1 — SITEFLAG. VOID (the rejected delivery was wrong; it read the stale
  `LOL.new` tree).** The repo tree (main f594) HAS the LAMP/SITEFLAG rules at
  `script_tim.cpp:897-928` (LAMP `:902`, SITEFLAG `:917-928`); the card's
  citation reproduces. SITEFLAG is one of the 19 engine literals (the card's 45
  stands with SITEFLAG counted as engine-driven). The rejected delivery's claim
  ("the kit source has NO such code") was an artifact of the stale tree.
- **D2 — the line offsets. VOID.** The card's appendix line numbers match the
  repo tree (the command table `script_tim.cpp:1161-1201`, processMagicSpark
  `lol.cpp:3158`, ice `:3368`, hand `:3687`, mist `:3767`, lightning `:3802`,
  fog `:3838`, swarm `:3875`, guardian `:4015`, bezel `:4097`, viper `:4918`,
  shatter `:4976`). The rejected delivery's "shifted offsets" were the stale
  `LOL.new` tree's. The citations of this report are the repo tree's.
- **D3 — the BIGVIC example. VOID (the card was right; the rejected delivery
  was wrong).** The card: "BIGVIC ... segments 005A0.23, 005A1.23, 005A2.23".
  The repaired per-member slice (F2) resolves BIGVIC to exactly 005A0..005A2
  (3 segments, window 8595 ms). The rejected delivery's "000_*" resolution was
  the F2 over-collection (the linearized walk grabbed the wrong scene's voice).
- **D4 — the @-file speaker letters. KEEP (a measured supplement, not a card
  contradiction).** The pack index: the tlk files (id<1000) use the speaker
  letters A,B,C,K,M,P,L,T,_; the @ files (id>=1000, the queueSpeech mechanism)
  use B,G,N,P,S,V,W. Both lists are in the inventory.
- **D5 — the unresolved TIM loads. KEEP (the card correction: 23, not 21).**
  The card: "21 unresolved `(?,?)`/`(1,?)`". Measured: 21 `(?,?)` + 2 `(1,?)`
  = **23 sites; all 23 resolved by the Lua dataflow** (the enclosing function by
  the word of its body, the occurrence of the call inside it, the inlining
  instances rooted at the function). Recorded as a correction of the card.
- **D6 — the GARDIAN1 pack fact. KEEP (verified against the index).** The
  GUARDIAN spell plays the track 156 -> GARDIAN1 (sound_lol.cpp:229
  isVoicePresent first); `game/audio/wav/index.tsv` has GARDIAN2 but NO
  GARDIAN1 -> the engine plays nothing there (measured; the inventory row
  carries the evidence, wav empty). The only unresolved wav in the inventory.

## 7. What was not measured (the honest list)

- The runtime party slot of a tlk voice (the speaker letter): the inventory takes
  the first letter with files; the alternatives are the other letters of the
  same id (the assumption is in every row's evidence and in the summary).
- The runtime branch of the helper TIM loads (the 23 sites): all the possible
  TIMs are documented; which one runs depends on the game state.
- The runtime branch of a room function's conditional blocks (e.g. LEVEL10
  f556: 11 if-blocks): the member's clip is its first moment (the first voice
  line); the other branches are separate documented possibilities, never
  concatenated (the F2 repair).
- The environmental SFX, the music and the printMessage feedback: counted as
  evidence, not inventoried (out of scope by the card).
- The op21 random wait factor of the TIM loops: taken as 0 (the simulation).
- The v1..v5 artifacts were not used as truth (the card's rule); CLASS-V5 /
  INVENTORY-V5 were not read for the model.
- T2/T3 (the build and the acceptance) are NOT started and NOT claimed.