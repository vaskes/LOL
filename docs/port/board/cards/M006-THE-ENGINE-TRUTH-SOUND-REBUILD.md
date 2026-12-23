# M006 — THE ENGINE-TRUTH SOUND REBUILD (v6)

Lane: work | Area: E
Status: assigned
Card date: 2026-12-20, base commit: 2214b198a3b284ec65a89cbe705b67af572f99b2
Executor: Worker M006 (Qwen4-35B-A3B, Qwen4@workstation, via `delegate_task`, the only route `qwen4`),
staged in two sequential subagent sessions on the same branch `card/M006`:

- **Phase A — T0 + T1**: the source model, the classification of all 296, the full voice+SFX
  inventory. The subagent stops at the gate and reports; the architect validates T0/T1
  before Phase B is launched.
- **Phase B — T2 + T3 + T4**: the one-pass build of all 296 into v6, the batch acceptance with
  the measured defect rate, REPORT-M006.md + LISTEN-V6.tsv.
Supersedes: M004 (v4) and M005 (v5). All v1..v5 catalogs on the kit are READ-ONLY.

---

## Goal

One engine-truth pipeline rebuilds ALL 296 WSA members in ONE pass: every member is classified
by its real role in the engine, its clip window and frame pacing are derived from the engine,
and its audio track carries every voice acting line and SFX the game plays for that member,
placed at the engine's time. Measured defect rate <= 10% (operator tolerance 5-10%); the
operator's listening is the final arbiter. No per-member hand polishing; defects are listed.

## Read first (only this)

- `docs/port/board/README.md` (the board, the lifecycle, the non-negotiables)
- `docs/port/board/TEMPLATE-REPORT.md`
- `docs/port/context/10-KIT-RECIPES.md`
- this card (the source model and the task text below)

The source files named in the appendix are the engine truth of this card; read the named
functions, not the whole tree. Working data on the kit stays in `run/*v6*` and
`tools/kyra/v6/`; the repository receives only tools and text/numbers.

## Facts on main 2214b198a (20.12.2026)

- Census: 296 WSA members (`run/CENSUS-V3.tsv`, kit `LOL.new`): 241 in the filedata index of
  1274 files + 55 WSA outside that index; the `game/graphics/wsa/*.json` metadata count 296.
- TIM data: `port/data/tim.json` 145 TIMs, 149 chains, 5792 instructions; instruction is
  `[op, delay_ticks, flags, params...]` (script_tim.cpp:184-275).
- Script sources: 60 `.lua` + 60 `.asm` in `docs/port/scripts` / `docs/port/census/asm`
  (levels 1..29 and the INI scripts); `docs/port/census/scenes/backgrounds.tsv` 311 rows.
- v5 exists only on the kit (`run/movies-v5` 296, `run/audio-v5` 296, `run/json-v5` 304,
  `tools/kyra/v5` 5 scripts, `run/REPORT-M005.md` 234 lines); zero v4/v5 commits in the repo.
- v5 report claims `defect_rate = 0.00% (0/296)` but itself records 42 members (14.2%) with
  inventory-quality discrepancies, > the operator's 10% cap. v5 audit counts (a_quiet 214 OK,
  b_fingerprint 195 OK/16 WARN/3 SKIP, c_window 296, d_distribution 214, e_silent 82).
- v5 type census: intro-sequence 24, prologue 29, portrait-dialogue 20, scene-indoor 84,
  cinematic-tim 16, sfx-scene 51, tim-op2-bound 7, ambient-silent 16, other 49.
- The 49 `other` of v5 = 38 engine-driven members (false: engine code opens them), 5 DOR_*
  (false: bound through computed `M.strings` index in LEVEL22 `sub_03AA`), 3 TIM-bound
  (RICHARD1/RICHARD3 in KING1.TIM, SCOTIA in SCOTIA1.TIM), and 3 truly unreferenced
  (HIST07.WSA, HIST21.WSA, SAP.WSA). NORM.WSA is also unreferenced (`scene-indoor` in v5 is
  false). 4 members have no reference in any source (HIST07, HIST21, NORM, SAP).
- v5 7 `tim-op2-bound` (DRNATHAN, LIZ_BIRD, LYNN1, LYNN2, ROLAND1, ROLAND2, ROLAND3) all carry
  0 sounds; false: LYNN1.TIM/LYNN2.TIM play `ext7 characterChat` + `ext13 playDialogueTalkText`
  (voice ids 14..19), ROLAND1.TIM binds ROLAND1..4 and plays voice ids 1..10; the sound exists.
- v5 scene-indoor window defect: `BRIDGE1.WSA` has 62 frames at 8 ticks = 7936 ms of animation;
  v5 window = 1849 ms, clip = 1872 ms (run/json-v5/BRIDGE1.WSA.json; the v4 voice-duration
  window), i.e. the room animation is cut to a voice length. v4 itself admitted (REPORT-M004
  F1) that only 20 of its 103 members are confirmed speaking; 83 were scene-voice members.
- Repo guard at 2214b198a: `guard: OK HEAD: files=2372 (limit 4000)`; tree clean.
- Sync: gitea main `bc93c1016` (this card); the origin (GitHub) push refused from the
  sandbox for lack of credentials — also `gh-sync-pending bc93c1016` (origin main remains
  2214b198a).

## THE SOURCE MODEL (established by the architect, 20.12.2026)

Read the cited functions yourself; the numbers below are the baseline to reproduce/extend.
The engine truth wins over this summary (precedent M003 D1/D2): a discrepancy is written in
the report, not silently fixed.

### 1. Units, clocks, execution

- **Tick = 16 ms**: `kyra_v1.cpp:62-67` (`_gameSpeed=60`; `_tickLength=(uint8)(1000.0/60)`).
- **TIM interpreter** `script_tim.cpp:383-450`: every TIM has `TIM::kCountFuncs` function
  streams (`chains` in tim.json = functions; `buildTimFromData` lines 184-275). `func[0].ip`
  starts at chain 0 on exec; other functions start by op4 `initFunc` (973-981) or op26
  `initFuncNow` (1135-1141). A stream executes while `cur.nextTime <= now`; after an
  instruction `cur.ip += len; cur.nextTime += delay * tickLength` (lines 440-444). A `loop`
  arg and op20/21/22 govern loops (1074-1100, LoL overrides 1376-1413). op23 resets runtimes,
  op27 stops a function, op30 returns -1 (table in `script_tim.cpp:1161-1201`).
- **TIM command numbers** (LoL table at `script_tim.cpp:1161-1201`): 0 initFunc0, 1
  stopCurFunc, 2 initWSA, 3 uninitWSA, 4 initFunc, 5 stopFunc, 6 displayFrame, 7 displayText,
  8 loadVocFile, 9 unloadVocFile, 10 playVocFile, 12 loadSoundFile, 13 nop, 14 playMusicTrack,
  20 setLoopIp, 21 continueLoop, 22 resetLoopIp, 23 resetAllRuntimes, 25 execOpcode (the
  external table), 26 initFuncNow, 27 stopFuncNow, 28 processDialogue, 29 dialogueBox,
  30 return -1. Intro/outro TIMs use the same interpreter with different ext tables.
- **TIM op25 external tables** (`script_lol.cpp:3254-3325`):
  - ingame (`_timIngameOpcodes`, 17 entries): 0 initSceneWindowDialogue, 1 restore..., 3
    giveItem, 4 setPartyPosition, 5 fadeClearWindow, 6 copyRegion, 7 `tlol_characterChat`
    (voice), 8 drawScene, 9 update, 10 clearTextField, 11 loadSoundFile, 12 playMusicTrack,
    13 `tlol_playDialogueTalkText` (voice), 14 `tlol_playSoundEffect` (SFX track), 15
    `tlol_startBackgroundAnimation`, 16 `tlol_stopBackgroundAnimation`.
  - intro (`_timIntroOpcodes`, 8): 4 `tlol_processWsaFrame`, 5 `tlol_displayText` (+ palettes).
  - outro (`_timOutroOpcodes`, 16): 5 `tlol_fadeInScene`, 8 fadeInPalette, 11 fadeOutSound,
    12 `tlol_displayAnimFrame`, 13 delayForChat, 14 displayText (+ palettes/resources).
- **Script scenes** (EMC; `lolcore/game/script/script_lol.cpp`, decompiled
  `docs/port/scripts/LEVEL*.INF.lua`, disasm `docs/port/census/asm/*.asm`): entry functions
  are triggered by the level tables (`M.masks`); calls are inlined by the context-sensitive
  resolver pattern `tools/graphics/wsa_lua_resolver.py`. Blocking primitives:
  `olol_delay(n)` waits n ticks (script_lol.cpp:317-322); `olol_playAnimationPart(slot, f0,f1,
  delay)` plays frames f0..f1 blocking at `delay` ticks/frame (`script_lol.cpp:647-652`;
  `animator_tim.cpp:227-252`); `olol_processDialogue` waits (kyra_rpg.cpp:295-394);
  `olol_loadTimScript/runTimScript/releaseTimScript` (1345-1363) loads and executes a TIM.
  `olol_startBackgroundAnimation`/`stop` (723-728, 845-849) start/stop the async animator;
  `olol_setupBackgroundAnimationPart` (717-721) defines parts (see 3 below). `olol_update`
  (1524-1528) calls update() and does not advance a clock by itself.
- Voice calls are blocking on the previous voice: `snd_playCharacterSpeech` waits while a
  voice is playing and while all voice channels busy (sound_lol.cpp:103-107) before it
  starts the new line; voices are therefore serialized. SFX are independent channels.

### 2. How a WSA member comes into the game

- **TIM op2 initWSA** `script_tim.cpp:886-951`: arg `[slot, stringIdx, x, y, offscreen,
  flags]`; the member name is `tim->strings[stringIdx]`; `wsaFlags` bit 0x04 sets the scene
  background `<name>.CPS` (940-944); `initAnimStruct` returns `slot.anim = index + 1`
  (LoL override 1217-1274); LAMP and SITEFLAG are ruled out in specific scenes (902-928).
  `tim->wsa[slot].anim` is used by the ext handlers (2619-2626, 2920-2936).
- **Script op25 initAnimStruct** `script_lol.cpp:632-645`: args `(stringIdx, slot, x, y,
  frameDelayTicks, wsaFlags)`; member = `M.strings[stringIdx]`. `M.strings` is 0-based
  (see the end of each LEVEL*.lua). The literal call sites parsed in the 60 asm files name
  146 census members; one computed call (LEVEL22.INF.asm:1029 = `sub_03AA`) binds 5 more:
  M.strings 9 DOR_SADY, 12 DOR_VCTR, 16 DOR_FLCH, 22 DOR_CNCL, 45 DOR_BRNO (call sites
  LEVEL22.INF.lua:2159/2660/3271/3818/5369). 146 + 5 = 151 script-bound members.
- **TIM op2-bound in script-run TIMs**: 75 census members appear in some TIM op2; 24 in
  LOLINTRO/LOLFINAL, 51 in level TIMs. E.g. DRNATHAN.TIM binds DRNATHAN; LIZ_BIRD.TIM binds
  LIZ_BIRD; LYNN1.TIM/LYNN2.TIM bind LYNN1+LYNN2; ROLAND1.TIM binds ROLAND1..4; KING1.TIM
  binds THRNDOOR/RICHARD1..3; SCOTIA1.TIM binds XFORM+SCOTIA. Some TIMs rely on slots bound
  by the script (`BRUCLIFF.TIM` op6 displays slot 3 with no op2: BRUCLIFF is bound by
  LEVEL22 `initAnimStruct(..., "BRUCLIFF", slot 3, ...)`).
- **Level scripts load TIMs** via `olol_loadTimScript(slot, nameStringIdx)`; 91 calls in the
  asm (59 literal names; 21 unresolved `(?,?)`/`(1,?)` requiring Lua dataflow).
- **Prologue HistoryPlayer** (`sequences_lol.cpp:828-1021`): table `kLoLHistory`
  (`static-data-v2.json` id 1008) is 465 raw bytes = 31 records of 15 bytes: 2 chars voice
  suffix (`1a`..`9h`) + 13-byte lowercase WSA filename; 30 voices; 25 unique names in the
  records. **case 22** (`:916-930`) builds `hist18a..e` dynamically: HIST18B/C/D/E are used
  but never named in the table. Used prologue members = 25 + 4 = 29. HIST07.WSA and
  HIST21.WSA are never referenced. Voice is `sound->voicePlay("PS_1a"..)` directly
  (language voice path); WSA frames are played by `HistoryPlayer::playWsa` (1045-1061):
  15 frames per pass, 3 ticks each (48 ms/frame), directions from cases at 870-990.
  `FIRE.WSA` is opened at :938 (also op2 in LOLFINAL f2).
- **Intro / outro** (`sequences_lol.cpp:258-324`, `1139-1243`): `showIntro` loads
  LOLINTRO.TIM with `_timIntroOpcodes`, `showOutro` loads LOLFINAL.TIM with
  `_timOutroOpcodes`; op2 gives 24 census members (26 names with EYE/VIRGIN not in census).
- **Engine-hardcoded spell/menu animations** (`lol.cpp`, `scene_lol.cpp`, `gui_lol.cpp`,
  `sequences_lol.cpp`, `script_lol.cpp`): 19 literal member names opened in logic code:
  BEZEL (lol.cpp:4104), CHARGEN (sequences 343), DARKLITE (script_lol 2430), FIRE
  (sequences 938), FOG (lol 3843), GETSPELL (4226), GUARDIAN (4021), HAND (3692), ICE
  (3440), SHATTER (4985), SITEFLAG (script_tim 922), SNOW (3436), SPARK1 (3162), SPARK2
  (3184), SPELLEXP (4251), SWARM (3922), TRUTH (gui 1406), VIPER (4935), WRITING (4258).
  Dynamic families (formatted names): `mists%0d.wsa` spellLevel+1 → MISTS1..4
  (lol.cpp:3781), `litning%d.wsa` → LITNING1..4 (3812), `gasexp%0d.wsa` dist 1..3 →
  GASEXP1..3 (scene_lol.cpp:1474), `write%0d` + e/f/g + `.wsa` spells 2..6 → WRITE2E..6G
  (15 census members; lol.cpp:4217-4220). Union 19 + 4+4+3+15 = 45 census members.
  `lolcore/data/lol_container_index_data.h` lists every member; it is an index, NEVER usage
  evidence. Engine-waived members: 45. Truly unreferenced: HIST07, HIST21, NORM, SAP (4).

### 3. Sound sources the game actually uses (resolved to WAV by the engine tables)

- **SFX track** `snd_playSoundEffect(track, volume)` `sound_lol.cpp:180-245`: track index into
  `_ingameSoundIndex` (int16 pairs; `[track*2]` vocIndex, `[track*2+1]` priority; tables in
  `static-data-v2.json` id 945/944, loaded at `staticres_lol.cpp:401,466-471`); `vocIndex` →
  `_ingameSoundList[vocIndex]` → `voicePlay(name, ..., volume, priority, isSfx=true)`.
  track 19 is remapped to 135 WALLHIT (196-199); vocIndex -1/EMPTY falls to MIDI tables the
  port does not carry (231-243); volume -1 becomes 255 after the volTable (206-218). Example
  track 118 → ACCEPT2.wav; track 47 → OCEAN2; track 71 → ICESPEL2; track 135 → WALLHIT.
  Called by `olol_playSoundEffect` (script_lol 1404-1408), `tlol_playSoundEffect`
  (2801-2805, from TIM ext14), `TimAnimator::update` for part sfx (animator_tim.cpp:212-213),
  and directly by engine spell code.
- **WAV resolution is not a direct path guess**: `Sound::wavFileOf` (sound.cpp:220-274)
  indexes `game/audio/wav/index.tsv` (name → candidate paths); it filters candidates by
  `isSfx ? "sfx/" : "voice/"`, scores the language dir (eng) as +2 and the container
  (ENG/INTROVOC.PAK/...) as +1, and takes the best. `getVoiceStream` (313-348);
  `isVoicePresent` (279-296). A voice name has candidates in voice/ and sfx/, and the
  language duplicate is preferred: e.g. PORTCUL exists as sfx/voc.pak/PORTCUL.wav and
  sfx/eng/introvoc.pak/PORTCUL.wav; the engine picks the eng introvoc candidate. The worker
  MUST reproduce wavFileOf, not hard-code sfx/voc.pak/<NAME>.wav.
- **Script voice chat** `olol_playCharacterScriptChat` (1508-1515) → `playCharacterScriptChat`
  (`lol.cpp:2907-2975`): charId maps to party slot/`ch` per lines 2911-2938 (charId -1/1 →
  selected party, charIds with 0x70 bits XOR 0x70, then party `_characters[i].id` match;
  ch is the party slot index used as the speaker); voice id = stackPos(2) = the lang string
  id; `snd_playCharacterSpeech(id, ch, 0)` at 2947-2950.
- **Dialogue talk text** `olol_playDialogueTalkText` (1828-1838) / `tlol_playDialogueTalkText`
  (2794-2799) → `snd_playCharacterSpeech(id, speaker=0)`; speaker 0 = party slot 0.
- **characterSays** `olol_characterSays` (2545-2560) → `characterSays` (lol.cpp:2875-2905):
  charId 1→selected, <=0→slot0, else party id match; then `snd_playCharacterSpeech(track,
  slot)`. **queueSpeech** (2562-2569) sets `_nextSpeechId=track+1000`, `_nextSpeaker=charId`;
  `snd_updateCharacterSpeech` (sound_lol 141-161) plays it when the current voice ends.
- **Voice file naming** `snd_playCharacterSpeech` (sound_lol.cpp:49-139): speaker <65 →
  `_characters[speaker].name[0]` if flags&1 else 0; speaker≥65 is an ASCII char. pattern2 =
  `id & 0x4000 ? "00" : _curTlkFile`; pattern1 = `id&0x4000 ? "%03X"(id&0x3FFF) : id<1000 ?
  "%03d"(id) : (id>=1000 uses file3 "@%04d%c.%s", id-1000, speaker, pattern2)`; otherwise
  loop symbol '0'+i: file1 `pattern1+speaker+symbol.pattern2`, else file2
  `pattern1+"_"+symbol.pattern2`; stop at the first symbol with neither file. Multi-segment
  voice = the range of files f1/f2 for i=0,1,2,...; they play sequentially via the speech
  queue. tlk file number `_curTlkFile` = the current level: `loadTalkFile(index)`
  `lol.cpp:2862-2873`, called by `loadLevel` `scene_lol.cpp:86`; level L uses TLK `%02d`.
  Character names are in `kLoLCharacterDefs` (static-data-v2 id 943): Michael (M), Timothy
  (T), Baccata (B), Lora (L), Conrad (C), Paulson (P), Dawn (D), Kieran (K), Ak'shel (A);
  voice speaker letters in files are A,B,C,K,M,P,L,T,_.
  packet example: BIGVIC voice id 0x4084? resolved per source (worker verifies): segments
  005A0.23, 005A1.23, 005A2.23 with 3 chars prefix+speaker+symbol.ttlk.
- **TIM op8/op10 voice files** `script_tim.cpp:1003-1057`: op8 `cmd_loadVocFile(stringId,
  index)` stores the text string minus 4 chars (`.VOC`) in `_vocFiles[index]`; op10
  `cmd_playVocFile(index, volPct)` → `voicePlay(_vocFiles[index], nullptr,
  (volPct*255)/100, 255, isSfx=true)` (so the sfx/ candidates of wavFileOf!). This is the
  intro/outro voice mechanism (PORTCUL, GALUPRD1/2, etc).
- **Script animator parts (async background animation)** `olol_setupBackgroundAnimationPart`
  (script_lol 717-721) → `TimAnimator::setupPart` (animator_tim 129-139); start
  `olol_startBackgroundAnimation` (723-728) → `TimAnimator::start` (141-156); engine calls
  `updateSequenceBackgroundAnimations` (`lol.cpp:2852-2860`) each update for slots 0..5; a
  part stores `sfxIndex`/`sfxFrame`; `TimAnimator::update` (168-225) advances on the
  frameDelay/partDelay tick clock and at line 212-213 fires `snd_playSoundEffect(sfxIndex)`
  when `curFrame == sfxFrame`. This SFX source is missed by earlier pipelines.
- **Engine-hardcoded spell SFX**: every engine WSA animation has its SFX tracks next to the
  code: processMagicSpark (lol.cpp:3165 track72, spark1/2), processMagicIce (:3447 71, :3456
  165; SNOW/ICE), processMagicHandOfFate (3687.., 173/151/18; hand), processMagicMistOfDoom
  (3767-3800, 155 + `_mistAnimData` tracks; mists), processMagicLightning (3802-3837,
  `_lightningProps.sfxId` + callback 4056..; litning), processMagicFog (3847 145; fog),
  processMagicGuardian (4021.., 156/176; guardian), drinkBezelCup (4091/4101 73; bezel),
  transferSpellToScollAnimation (4210-4275: sounds `_spellBookAnim[spell].soundId`,95,128,
  168; getspell/spellexp/writing/write*), launchMagicViper (:4932 148, :4948 172; viper),
  breakIceWall (:4988 166; shatter), clickedInventorySlot (gui_lol 1413 99; truth),
  processGasExplosion (scene_lol.cpp:1459-1500: sounds 98,167,167,168 for dist; gasexp1..3),
  olol_restoreMagicShroud (script_lol 2429; darklite).
- **Environmental SFX** `olol_playEnvironmentalSfx` (57 calls in the scripts; stateful
  `_environmentSfx`, volume by block distance, kyra_rpg.cpp:415-446) is gameplay ambient, not
  attributable to a member clip: record it as OUT-OF-SCOPE with evidence, do not mix it.
- **Music** (`playMusicTrack`/op14, `setMusicTrack`, `snd_playTrack`): OUT-OF-SCOPE; do not
  put music in member clips; note the calls in evidence if they appear in the driver.
- **No source is invented**: a silent member must have negative evidence: all search places
  (scripts/asm, TIMs, engine literals + format families, history table) with zero hits.

### 4. The v5 failure in the engine's terms (why M006 exists)

- v5 reused v4 (102 video sources) and v3; v4's scene model got only 20 confirmed speaking
  members out of 103 and excluded 83 shared scene-voice members; v5 copied that attribution
  into its inventory. INVENTORY-V5 gives 84 scene-indoor members a voice-duration window
  (BRIDGE1: 1849 ms vs native 7936 ms) — the room animation is cut; the scene's SFX and
  part SFX are absent.
- v5 classified 38 engine-driven members as `other` (silent), although the engine code opens
  them and plays SFX next to them (e.g. BEZEL, mists1..4, litning1..4, gasexp1..3,
  write2E..6G); 5 DOR_* as other despite the computed LEVEL22 binding; 3 TIM-bound as other
  (RICHARD1/3, SCOTIA); 4 truly dead. v5 has 82 silent (27.7%) and 49 other (16.6%) while the
  source union covers 292/296.
- v5 audit criteria were changed during the run (report log: 23/296 7.77% → 1/296 0.34% →
  0/296 0.00%) and the final 42 soft discrepancies (14.2%) exceed the 10% cap. M006 freezes
  the acceptance checks BEFORE looking at the clips (hash recorded), reports every change
  with before/after numbers, and never changes a check to make a defect disappear.

## Tasks

### T0 — the source model and the classification of all 296 (Phase A)

Deliverables on the kit: `run/M006-SOURCE-MODEL.md` (English), `run/CLASS-V6.tsv` (296 rows
+ header; columns member, type, driver, sound_mechanisms, evidence). On the repo branch:
`tools/kyra/v6/v6_classify.py` (the script producing the TSV) and the report doc
`docs/port/board/reports/M006-SOURCE-MODEL.md` (the same model, text only) with the summary
numbers.

Rules:
- Types follow the engine driver and the operator's vocabulary: intro-sequence (LOLINTRO/
  LOLFINAL), prologue-history (HistoryPlayer), portrait-dialogue (script close-up that
  speaks), scene-indoor (room/background animation with a scene background), sfx-scene
  (script scene with SFX; no tlk voice), cinematic-tim (TIM op2-bound in a level TIM),
  tim-op2-bound (member bound inside a script-run TIM, e.g. LYNN/ROLAND/DRNATHAN/LIZ_BIRD),
  engine-spell (engine-hardcoded spell/menu WSA), ambient-silent (proven silent), other-dead
  (zero reference in EVERY source incl engine code format families and history table).
  Overlaps resolved by the primary driver; document the rule and any double-use in the row.
- Each row: exactly one type, evidence (file:line / TIM:function:instr / script function /
  engine function), all sound mechanisms it uses, window source. Gate: 296 rows, 0 unknown,
  no member typed dead unless the negative evidence covers scripts, TIMs, engine code, the
  history table; no member typed silent unless the same. The 4 dead must reproduce
  HIST07/HIST21/NORM/SAP or correct the list with facts.
- Resolve the 21+ unresolved TIM loads and the ONE computed initAnimStruct by Lua dataflow
  (tools/graphics/wsa_lua_resolver.py pattern); do NOT use the old CLASS-V5 as truth.
- Do not load pixel data; metadata and text only. Do not touch run/*v1..v5*.

### T1 — the full voice+SFX inventory for all 296 (Phase A)

Deliverables on the kit: `run/INVENTORY-V6.tsv` (events; columns member, t_ms, kind
(voice|sfx), name, wav, volume, dur_ms, shared, evidence), `run/json-v6/inventory-v6.json`,
`run/M006-INVENTORY-SUMMARY.md`. On the repo: `tools/kyra/v6/v6_inventory.py` and
`docs/port/board/reports/M006-INVENTORY.md` (the summary, text/numbers only).

Rules:
- Every member: ALL sounds the game plays for it — voice lines and SFX — with a t_ms
  relative to the member window start, resolved wav via wavFileOf (language/container
  scoring), duration from the WAV (ffprobe), volume (255 unless op10 computes another),
  and evidence (source file:line / TIM function:instr / script function + address / engine
  function:line). Silent members: negative evidence with the search list.
- Shared scene: a script scene function that binds several members shares the scene's
  voice/SFX events; put the events in the inventory of EVERY member bound in that scene and
  mark `shared=1` (this is the operator's scene type; do NOT drop shared voices as v4 did).
- Timing model: TIM chain clock (script_tim.cpp:383-450, ext tables, op2 window; reproduce
  the chain simulation), script blocking primitives (playAnimationPart frames×delay,
  olol_delay ticks, voice waits/serialization, TIM exec, animator part clock, HistoryPlayer
  cases, engine spell loops/frame delays). Do not put events at t0 when the source gives a
  later time; do not silently guess. A branch that depends on runtime state (choice/flag)
  is resolved with all sound events documented; the assumption is stated in the row/report.
- Engine spells: timings from the function's code constants + the member's own frame metadata
  (frameDelay constants in playSpellAnimation etc); map `_mistAnimData`/`_lightningProps`/
  `_spellBookAnim` field meanings from the static tables/sources — do not invent sound ids.
- Gate: 296 rows; every expected sound for every non-silent member has evidence and an
  EXISTING wav (path + size checked); every silent member has negative evidence; zero
  unresolved sounds; report the total events, voice/SFX split, silent count, dead count,
  per-type counts, any assumption. Sample 2 members per type (>=18) with full event
  evidence printed in the summary for the architect’s independent check.
- Phase A stops here: commit tools + docs on `card/M006`, push `gitea`, write the Phase A
  report, STOP; do NOT start T2.

### T2 — the ONE-PASS rebuild of all 296 into v6 (Phase B, after the architect gate)

Deliverables on the kit: `run/movies-v6/` 296 mp4, `run/audio-v6/` 296 wav, `run/json-v6/`
296 member JSON + inventory-v6.json, `run/MANIFEST-V6.tsv`, `run/M006-BUILD-SUMMARY.md`;
repo: `tools/kyra/v6/v6_build.py`.

Rules:
- One pipeline, all 296, from the pack frames `game/graphics/png/WSA/<member>/frame_NNN.png`
  (read-only) and the validated T1 inventory. READ-ONLY v1..v5 artifacts; never touch them.
- Masters: 44100 Hz mono s16le, NO resampling (verify every source WAV rate 44100; report
  exceptions); mp4 H.264 CRF<=16 preset slow yuv420p native res padded even, AAC>=192k
  44.1k mono; clip_ms = max(video_ms, last audio event end) — never truncate a sound; last
  frame cloned for the audio tail (tpad or equivalent), no -shortest.
- Video pacing is engine truth per member, not reused from v4/v5: TIM chain display
  schedule (op6/op25 ext display on the tick grid, 16 ms), script playAnimationPart /
  background-animation part clock, HistoryPlayer cases (15 frames ×3 ticks, directions),
  engine spell playSpellAnimation/frameDelay loops; portrait dialogue holds/loops the
  member at its effective delay over the voice/scene window; scene-indoor uses the member's
  own engine animation window extended to cover the last sound; a short animation loops to
  fill the window, a long one is cut at the scene window (documented), NEVER cut the room
  animation to a voice duration.
- Audio: every event placed at t_ms, mixed by summing on the engine mixer rules; voices of
  one speaker line serialized back-to-back (multi-segments), SFX overlapped, SFX during
  voices mixed; clip length extended for the last sound end; silent members get a silent
  track of clip length.
- Gate: 296/296 mp4 ffprobe clean (h264 video + aac audio, duration>0); Σ durations; 0 FAIL;
  determinism: rebuild one sample per type twice and compare md5/sha256 (report).
- No hand polishing, no per-member edits: defects go to a list.

### T3 — the batch acceptance and the measured defect rate (Phase B)

Deliverables on the kit: `run/AUDIT-V6.tsv`, `run/LISTEN-V6.tsv`, `run/REPORT-M006.md`
(English) + repo `docs/port/board/reports/M006-REPORT.md`, `tools/kyra/v6/v6_audit.py`,
`v6_report.py`.

Rules:
- Freeze the audit checks in code BEFORE inspecting clips; record the sha256 of the audit
  code in REPORT. Any later check change: report the reason and BOTH numbers (before/after);
  the architect re-runs. Changing a threshold to hide a defect is a violation.
- Checks per member (all deterministic, measured): (a) expected-audible member is not silent
  (mean dB > -45 unless documented quiet), expected-silent is silent; (b) for every expected
  sound event: resolves in the rendered AAC audio at the event t_ms ± 1 tick (correlation >=
  0.9 for the main event; control at +1 s ~0; overlap-aware overlap accounting); a missing or
  misplaced expected sound is a DEFECT; (c) clip window/pacing equals the T1 model ±1 frame
  (16 ms) and video frame count/duration checks; (d) distribution: last audio event end >=
  80% of clip length or a documented reason (engine tail after speech); (e) no unexpected
  sound (control windows silent; negative evidence matches silent clips).
- defect_rate = DISTINCT DEFECT MEMBERS / 296; operator tolerance 5-10%; REPORT the measured
  honest number, the defect list (member, check, reason, suggested fix), per-type counts,
  total sounds, reuse of sources. Do NOT claim quality from structure: if the inventory is
  wrong that is a defect in the list; do not tune checks.
- LISTEN-V6.tsv: at least 2 per type (>=20 rows, plus the operator's core-6 ACCEPT/BIGVIC/
  BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM, BOAT, BRIDGE, BRIDGE1, BEZEL, MISTS1, LITNING1, GASEXP1,
  WRITE2E, LYNN1, RICHARD1, HIST01 and the 4 dead as silent) with member, type, clip_ms,
  events, fingerprint result, listen_for.
- Final report fields: Step/Done/Gate/Not done/Next; numbers every line; discrepancies
  D1..Dn; assumptions; what was not measured ("did not measure"). Commit tools + docs on
  `card/M006`, push `gitea`, attempt origin (refusal → say in report, do not rewrite
  history), final message 10 lines pointing to the report. Never push main, never merge,
  never touch BOARD.md.

## Acceptance (numbers)

- T0: 296 rows, 0 unknown; types from the engine driver; 4 dead proven; 29 prologue, 24
  intro/outro, 151 script-bound, 51 level-TIM, 45 engine-driven as measured by the source
  census (overlaps documented; the union of the source reference sets = 292/296).
- T1: 296 rows; every expected voice/SFX has evidence + existing wav; silent with negative
  evidence; totals reported; sample >= 2/type printed.
- T2: 296/296 mp4 ffprobe clean; 0 FAIL; determinism sample identical md5 (2 runs);
  masters 44100 mono s16; no sound truncated; clip>=last sound end.
- T3: measured defect_rate <= 10% (state the number; list defects); audit code hash frozen;
  changed checks reported before/after; LISTEN-V6 >=20 rows incl core-6 and the problem
  members; report complete per TEMPLATE-REPORT.
- Operator listening is the final arbiter; a wrong clip found by the operator is a defect.

## Do not touch

- `docs/port/board/BOARD.md` (architect only), `ARCHITECT.md`, any other card/notes.
- main branch; never push main, never merge; no force-push (in any remote), no filter-branch,
  no add -f, no rm --cached, no LFS; guard before every push; hooksPath `.githooks`.
- v1..v5 catalogs on the kit (run/*v3*, v4, v5, export/neural-v*): READ-ONLY.
- kit `lolcore/`, `host/`, `port/src/`, `build-x4/` (never overwrite); saves read-only
  (`cp saves/lol.NNN /tmp/pl/M006/lol.000` only if a run is needed; no save edits).
- game data, the pack, `port/data/` except reading; no images/screenshots/saves/assets in
  the repository (numbers/text only); `run/` data stays on the kit (LOL.new).
- Basalt, /opt services, cron jobs (none); configs Hermes not touched.
- Do not load pixel/sprite bytes into the report; only metadata/numbers/evidence.

## Deliverable

- branch `card/M006` pushed to gitea (origin attempted; refusal stated) with tools
  `tools/kyra/v6/*.py` and reports/docs `docs/port/board/reports/M006-*.md`; data on kit
  `run/*v6*`;
- Phase A: M006-SOURCE-MODEL.md + CLASS-V6.tsv + INVENTORY-V6.tsv (+ summary docs) and
  tools, STOP at the T0/T1 gate;
- Phase B: movies-v6/audio-v6/json-v6 + AUDIT-V6.tsv + LISTEN-V6.tsv + REPORT-M006.md +
  tools, final message 10 lines.

---

## Appendix: source line index (read these, not the whole tree)

    lolcore/game/engine/kyra_v1.cpp          62-67   tick length 16 ms
    lolcore/game/script/script_tim.cpp        184-275 buildTimFromData (chains=functions)
                                               383-450 exec (nextTime += delay*ticks)
                                               693-830 initAnimStruct (base)
                                               886-951 cmd_initWSA (op2; flags 0x04 bg)
                                               953-971 uninitWSA; 990-993 displayFrame op6
                                               1003-1057 loadVoc/playVoc (op8/op10)
                                               1074-1149 loops/op25/op26/op27
                                               1161-1201 command table (LoL)
                                               1217-1274 LoL initAnimStruct
                                               1281-1350 speech/dialogue state
                                               1364-1457 LoL loops, processDialogue, dialogueBox
    lolcore/game/script/script_lol.cpp        317-322 olol_delay
                                               632-659 init/play/freeAnimStruct
                                               717-728 setup/start bg animation
                                               845-849 stop bg animation
                                               1345-1363 load/run/release TIM
                                               1404-1419 playSoundEffect/processDialogue/stopTim
                                               1508-1522 playCharacterScriptChat / env sfx
                                               1822-1838 playDialogueText / TalkText
                                               2077-2093 assignCustomSfx (mutates sound list)
                                               2545-2569 characterSays / queueSpeech
                                               2598-2838 TIM ext handlers (intro/outro/ingame)
                                               2946-3325 opcode + TIM ext tables
    lolcore/game/engine/lol.cpp               2875-2905 characterSays; 2907-2975 script chat
                                               2862-2873 loadTalkFile (TLK %02d = level)
                                               3158-3165 spark; 3368-3456 ice; 3687-3702 hand
                                               3767-3837 mist/lightning; 3838-3874 fog
                                               3922-3935 swarm; 4015-4038 guardian; 4103-4104 bezel
                                               4210-4275 spellbook (getspell/spellexp/writing/write)
                                               4932-4988 viper/shatter; 2852-2860 animator update
    lolcore/game/engine/scene_lol.cpp         86 loadTalkFile(level); 1459-1500 gasExplosion
                                               1568-1625 prepareSpecialScene (not sound)
    lolcore/game/sequence/sequences_lol.cpp   258-324 showIntro; 828-1021 HistoryPlayer
                                               1045-1061 playWsa (15 frames x 3 ticks)
                                               1139-1243 showOutro; 343 CHARGEN; 775 ci01; 938 FIRE
    lolcore/game/sound/sound_lol.cpp          49-139 snd_playCharacterSpeech (naming, queue)
                                               141-178 speech update/stop; 180-245 SFX track
                                               2862-2873 (lol.cpp) loadTalkFile
    lolcore/game/sound/sound.cpp              140-191 wav index load; 210-274 wavFileOf scoring
                                               279-380 isVoicePresent/getVoiceStream/voicePlay/
                                               playVoiceStream (16 channels priority)
    lolcore/game/graphics/animator_tim.cpp    77-126 init/reset/displayFrame; 129-225 parts/update
                                               212-213 part sfx trigger; 227-252 playPart blocking
    lolcore/game/engine/kyra_rpg.cpp          295-394 processDialogue; 415-446 environmental sfx
    lolcore/game/gui/gui_lol.cpp              1406/1413 truth.wsa + track 99
    lolcore/game/resource/staticres_lol.cpp   399-405,466-471 ingame sound tables; 1017-1022 names
    port/data/tim.json (kit)                 145 TIMs; chains/functions/strings; 5792 instr
    port/data/static-data-v2.json (kit)      id 1008 history raw 465 B; 943 character names;
                                             id 945/944 ingame SFX index/files; 949 etc MIDI
    game/audio/wav/index.tsv (kit)           name -> candidate paths; wavFileOf picks
    docs/port/scripts/LEVEL*.lua (kit)       decompiled EMC; M.strings 0-based
    docs/port/census/asm/LEVEL*.asm (kit)    disasm with string comments
    tools/graphics/wsa_lua_resolver.py       inlining resolver pattern; do not trust old
                                             scene tables as sound truth
    run/REPORT-M005.md, run/CLASS-V5.tsv    the v5 baseline (numbers above); READ-ONLY

The charter rules: W42.95-THE-RULES-OF-THE-REPO.md (§0.0 of ARCHITECT.md) — guard before
push, file count <=4000, hooksPath `.githooks`, only tools/ docs/ text/numbers in repo,
e-mail hermes-bot <mavis-agent@llmhost2.local>, English one-line commits ending
`(Hermes, 2026-12-20)`, never push/merge main; a finding of the source that contradicts this
card is recorded in the report, not silently "fixed".
