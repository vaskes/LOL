# M006 T1 — the full voice+SFX inventory of the 296 WSA members (v6, REPAIR #2)

Status: Phase A repair #2 (F5 duplicate rows + F6 branch/shared), STOP at the
T0/T1 gate. T2 NOT started.
Branch: card/M006.  Date: 2026-12-20.
Tool: `tools/kyra/v6/v6_inventory.py`.  Data on the kit `LOL.new`:
`run/INVENTORY-V6.tsv` (all event rows), `run/json-v6/inventory-v6.json`,
`run/M006-INVENTORY-SUMMARY.md`, `run/CLASS-V6.tsv`.

The inventory is the **per-member execution slice** (the F2 repair): each
member's own moment rooted at its `initAnimStruct` call site (or its TIM op2
bind), the helper calls inlined with the literal arguments of their call site,
the first voice line bound to the member's own window. The source tree is repo
main f594 (see M006-SOURCE-MODEL.md §0); `LOL.new` is data only.

## 0. Repair #2 (F5 duplicate rows + F6 branch/shared) — the measured result

| metric | repair #1 (rejected) | repair #2 (this) |
|--------|----------------------|------------------|
| total event rows | 882 | **736** |
| voice / sfx | 623 / 259 | **507 / 229** |
| duplicate extra rows | 27 exact / 35 same-key | **0** |
| audible / live-silent / dead | 233 / 59 / 4 | **230 / 62 / 4** |
| shared=1 / shared=0 rows | (all script rows shared=1) | **132 / 604** |
| members op2 in >1 TIM merged | yes (DRARCL_1 25, TOADY 24) | **no (one TIM each)** |
| longest member window | 34 640 ms | 34 640 ms |

296 rows / 0 unknown unchanged (CLASS-V6.tsv); core-6 voices and windows
unchanged (§2). The repair #1 numbers above (§1) are the F2 baseline; this
section supersedes them for F5/F6.

### F5 — the dedupe rule (no duplicate audio events anywhere)

Three sources of duplicates, all fixed:

1. **A member bound more than once in ONE TIM** (KING1.TIM strings has RICHARD2
   at 1/3/6 and RICHARD3 at 2/4; DRARCLE2.TIM has DRARCL_1 at 0/2) emitted the
   TIM's sound event once per slot binding. Fixed: `tim_member_events` keeps a
   `seen_ev` set — each (TIM, chain, instruction) sound event is emitted ONCE
   for the member. RICHARD2 21->7, RICHARD3 12->6, DRARCL_1's DRARCLE2 double
   bind gone.
2. **Identical events from alternative TIMs concatenated** (BOOK AUTOMAP t=0
   twice via AUTOMAP.TIM + AUTOMAP2.TIM; GASEXP1/2/3 EXPLODE2 t=0 twice). Fixed:
   the rows identical in (member, t_ms, kind, name, wav, volume, dur_ms) are
   collapsed into ONE row, all the source alternatives kept in one evidence
   string (`|| alt: AUTOMAP.TIM f0 i4; AUTOMAP2.TIM f0 i4`). 33 rows collapsed
   (26 groups).
3. **A member op2-bound by several alternative TIMs** (F6, below) — kept one TIM.

Result: **0 duplicate keys** in INVENTORY-V6.tsv (measured: the
(member,t_ms,kind,name,wav,volume,dur_ms) counter has no value > 1). The gate's
expected <= 847 unique keys: the measured number is **736 rows, 0 duplicates**
(the F6 one-TIM-per-member rule removes more than the pure dedupe).

### F6 — the DRARCL_1 / TOADY decision (option b, with the source proof)

**Source proof (the TIMs are runtime alternatives, NOT one sequential scene):**
LEVEL8 `sub_0063` loads DRARCLE1/2/4/5/6/7/8/9 (8 TIMs) inside mutually
exclusive `if ((RET)==0)` game-state branches; the same pattern is proved for
the LEVEL1 pairs by the `goto`-based if/else of f400 (VICTOR1 on game flag 12
== 0, `goto L0BE6`; VICTOR2 at `::L0BDB::` otherwise -- first visit vs revisit,
mutually exclusive). So the DRARCLE/VICTOR/GERIM/NATE/LYNN/ROLAND "1/2" pairs
are game-state alternatives: only one plays per run.

**Decision: option (b).** A member op2-bound by more than one literal TIM keeps
only its OWN moment -- the TIM in which it speaks the most
(`tim_member_voice_count`) -- and the other alternative TIMs are documented in
the notes, NOT merged. 14 members are affected (BOOK, DRARCL_1, GERIM1/4,
LYNN1/2, NATHANL1/2, ROLAND1-4, TOADY, VICTOR).

- **DRARCL_1** (tim-op2-bound): was 25 rows merging DRARCLE2+5+6; now **7 rows,
  all DRARCLE2.TIM** (its most-voice TIM, 4), DRARCLE5/6 documented as
  alternatives, shared=0. No merged alternative timeline.
- **TOADY** (scene-indoor, room member of sub_0063): was 24 rows merging
  DRARCLE1/2/3/4/7/9; now **5 rows = DRARCLE1.TIM (4, its most-voice) + 1 script
  event (INVISO)**, shared=0, the other DRARCLE TIMs documented. The script
  slice no longer concatenates them: an is_bg member whose binding function is a
  dispatcher (loads > 1 TIM -- sub_0063 loads 8) takes its OWN bind window, not
  the whole function (BRIDGE's f273 loads 0 TIMs -> a true room scene -> keeps
  the whole-function shared window).

**The shared-flag rule (the card's definition, written in the summary too):**
shared=1 ONLY when several members of one scene share the same audio -- the
room/background-layer members of a shared scene (BRIDGE1/2/3 share the scene
voice 000A0.24, shared=1) and the dynamic HistoryPlayer part (HIST18B..E share
the PS_7B voice, shared=1). A portrait's own moment (the core-6 close-ups) is
shared=0. Counts: **shared=1 132 rows, shared=0 604 rows.** ACCEPT and BIGVIC
are now shared=0 (they were shared=1 in repair #1); BRIDGE1/2/3 stay shared=1.

**The 3 members the dispatcher rule silenced (documented, not a loss):** FIRE,
DRA_HAND, HAG2 are is_bg members of a dispatcher function whose OWN bind window
carries no voice/SFX (FIRE: the engine fire overlay has no SFX and its LOLFINAL
window carries no voice; DRA_HAND/HAG2: the part's own moment is silent). Their
repair #1 rows came from the whole-function window concatenating the dispatcher's
alternative TIMs -- the F6 defect. DRA_FACE (6 rows), DRA_FOOT (2), HAG1 (3) keep
their own-moment audio. The live-silent count is therefore 59 -> 62.

**Remaining merges of mutually exclusive branches:** none carried. The top
members after F5/F6 (SUNRISE 34, VICBUSH1 27, RETURN1/2 23, BRIDGE 22, TIM 19,
SITEFLAG 17, TALAMSCA 17, DISOLVE 15, WATER 15) are single-TIM or single-moment
members; DRARCL_1 (7), TOADY (5), RICHARD2 (7), ROLAND1 (9), LYNN1 (4) are no
longer merged.

## 1. Before / after (the F2 repair, measured)

| metric | before (rejected delivery) | after (repaired) |
|--------|----------------------------|------------------|
| total events | 3284 | **882** |
| voice events | 2707 | **623** |
| sfx events | 577 | **259** |
| audible members | 254/296 | **233/296** |
| silent | 38 | **59 live silent + 4 dead = 63** |
| dead | 4 (HIST07, HIST21, NORM, SAP) | the same 4 |
| members with a window > 60 s | **51** | **0** |
| longest member window | 371 580 ms (DEDROEK/DROEK/W7*) | **34 640 ms** (VICBUSH1) |
| unresolved wav | 1 (GARDIAN1) | 1 (GARDIAN1, the D6 pack fact) |

The rejected delivery's defect: the linearized walk merged mutually exclusive
branches, callee call-site values and alternative helper TIMs into ONE serial
timeline (ACCEPT carried all of `sub_0063`'s TIMs and voices to 111 s; DEDROEK/
DROEK/W7* 108 events to 371 s). The repaired slice gives each member only its
own moment; the conditional branches of a room function (LEVEL10 f556: 11
if-blocks) and the following dialogue lines of a dispatcher are separate
documented possibilities, never concatenated.

**Top 10 member windows (ends), before -> after:**

| before (rejected) | ms | after (repaired) | ms |
|-------------------|----|------------------|----|
| DEDROEK/DROEK/W7* (108 ev) | 371 580 | VICBUSH1 (27 ev) | 34 640 |
| BRUCLIFF (61 ev) | 248 493 | DRA_FACE/DRA_FOOT/DRA_HAND/FIRE/TOADY | 25 458 |
| ACCEPT (41 ev) | 111 030 | WATER/WATER2 (15 ev) | 19 824 |
| BRUFRANK (24 ev) | 91 649 | BRUCLIFF (5 ev) | 18 637 |
| BIGVIC (17 ev) | 68 628 | WARNING (4 ev) | 16 829 |
| COMNDR2 (17 ev) | 68 628 | — | — |
| BRUSAM (8 ev) | 42 641 | — | — |

51 members ended > 60 s before; **0 after** (the longest is 34.6 s). The
repaired BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM windows are the core-6 source proof
(§2); the remaining long windows (VICBUSH1, DRA_*, WATER) are room/scene members
whose own moment is genuinely that long (their first voice line + scene clock).

## 2. The core-6 vs the source proof (the gate)

| member | type | window | events | voice / sfx | truth |
|--------|------|--------|--------|-------------|-------|
| ACCEPT | portrait-dialogue | **2688 ms** | 1 | ACCEPT2 sfx @t0 | ACCEPT2@t0, win 2688 ✓ |
| BIGVIC | portrait-dialogue | **8595 ms** | 3 | 005A0..005A2.23 | 005A0..2, ~8595 ✓ |
| BRUCLIFF | portrait-dialogue | **18637 ms** | 5 | 117_0..117_4.22 | 117_0..4, ~18637 ✓ |
| BRUFRANK | portrait-dialogue | **1969 ms** | 1 | 131_0.22 | 131_0, ~1969 ✓ |
| COMNDR2 | portrait-dialogue | **14306 ms** | 4 | 000_0..000_3.23 | 000_0..3, ~14306 ✓ |
| BRUSAM | portrait-dialogue | **1834 ms** | 1 | 104_0.22 | 104_0, ~1834 ✓ |

BRIDGE1/2/3 (one room scene, bound together): all **scene-indoor**, all the
same shared scene audio (000A0.24 @t192, window 2041 ms), shared=1.

## 3. The exact rows the gate asked for

```
ACCEPT.WSA     portrait-dialogue win=2688  ev=1   t=0 sfx ACCEPT2 (sfx/voc.pak/ACCEPT2.wav, dur 1611) sh=1
BIGVIC.WSA     portrait-dialogue win=8595  ev=3   t=0/1672/4188 voice 005A0/1/2.23 (voice/tlk/23/...) sh=1
BRUCLIFF.WSA   portrait-dialogue win=18637 ev=5   t=0/2790/5731/10366/15409 voice 117_0..4.22 (voice/tlk/22/...) sh=1
BRUFRANK.WSA   portrait-dialogue win=1969  ev=1   t=0 voice 131_0.22 (voice/tlk/22/131_0.22.wav, dur 1969) sh=1
COMNDR2.WSA    portrait-dialogue win=14306 ev=4   t=0/4548/7561/10461 voice 000_0..3.23 (voice/tlk/23/...) sh=1
BRUSAM.WSA     portrait-dialogue win=1834  ev=1   t=0 voice 104_0.22 (voice/tlk/22/104_0.22.wav, dur 1834) sh=1
BRIDGE1.WSA    scene-indoor win=2041 ev=1  t=192 voice 000A0.24 (voice/tlk/24/000A0.24.wav, dur 1849) sh=1
BRIDGE2.WSA    scene-indoor win=2041 ev=1  t=192 voice 000A0.24 (shared, identical to BRIDGE1) sh=1
BRIDGE3.WSA    scene-indoor win=2041 ev=1  t=192 voice 000A0.24 (shared, identical to BRIDGE1) sh=1
BOAT.WSA       cinematic-tim win=(tim) ev=1  t=0 sfx OCEAN2 (sfx/voc.pak/OCEAN2.wav, dur 9296) sh=0
BRIDGE.WSA     intro-sequence win=(tim) ev=22  t=1088.. voice portcul x5 (sfx/eng/introvoc.pak/PORTCUL.wav) + galuprd1 ... sh=0
BEZEL.WSA      engine-spell win=(engine) ev=1  t=0 sfx BEZEL (sfx/voc.pak/BEZEL.wav, dur 2889) sh=0
MISTS1.WSA     engine-spell win=(engine) ev=2  t=0/896 sfx MSTDOOM1 (sfx/voc.pak/MSTDOOM1.wav) sh=0
LITNING1.WSA   engine-spell win=(engine) ev=4  t=0/384/768/1152 sfx BOLT3 (sfx/voc.pak/BOLT3.wav) sh=0
LYNN1.WSA      tim-op2-bound win=(tim) ev=5  t=160.. voice 014A0/019_0/015_0/016A0/017_0.02 (voice/tlk/02/...) sh=0
ROLAND1.WSA    tim-op2-bound win=(tim) ev=18  t=1920.. voice 001_*/008_*.04 (voice/tlk/04/...) sh=0
HIST01.WSA     prologue-history win=(hist) ev=3  t=0/2834/7186 voice PS_1A/1B/1C (voice/eng/introvoc.pak/PS_1*.wav) sh=0
```

Note on **LYRI**: there is no member `LYRI` in the census (the members starting
`LY` are LYLE, LYNN1, LYNN2). The gate's "LYRI/ROLAND" is read as the card's
**LYNN**/ROLAND (the card's baseline: "LYNN/ROLAND TIM-bound ... ext7/ext13
voices"); LYNN1 and ROLAND1 rows are above. `win=(tim)` / `(engine)` / `(hist)`:
the moment window is recorded for the script-bound members; the TIM / engine /
HistoryPlayer members are inherently bounded by their TIM duration / engine loop
/ history case (their events are listed above and fit it).

## 4. Repaired samples (>= 2 per type)

| type | member | window | ev | first event |
|------|--------|--------|----|-------------|
| portrait-dialogue | ACCEPT | 2688 | 1 | sfx ACCEPT2 @t0 |
| portrait-dialogue | BIGVIC | 8595 | 3 | voice 005A0.23 @t0 |
| scene-indoor | BRIDGE1 | 2041 | 1 | voice 000A0.24 @t192 |
| scene-indoor | BRIDGE2 | 2041 | 1 | voice 000A0.24 @t192 |
| sfx-scene | FLAGON2 | 2240 | 1 | sfx SLIDEMUG @t1344 |
| sfx-scene | PORTCLIS | 960 | 1 | sfx KEEPXIT2 @t0 |
| ambient-silent | UNBARIER | 2880 | 2 | sfx SHIELD1 @t160 |
| cinematic-tim | BARRIER | (tim) | 3 | sfx SAP2 @t1600 |
| cinematic-tim | BOAT | (tim) | 1 | sfx OCEAN2 @t0 |
| engine-spell | BEZEL | (engine) | 1 | sfx BEZEL @t0 |
| engine-spell | DARKLITE | (engine) | 13 | sfx GOOD2 @t640 |
| intro-sequence | BRIDGE | (tim) | 22 | voice portcul @t1088 |
| intro-sequence | DAWNFIN | (tim) | 2 | voice FDAWN1 @t0 |
| tim-op2-bound | CONFRONT | (tim) | 14 | voice 095_0.01 @t320 |
| tim-op2-bound | DRARCL_1 | (tim) | 25 | voice 024_0.08 @t0 |
| prologue-history | HIST01 | (hist) | 3 | voice PS_1A @t0 |
| prologue-history | HIST02 | (hist) | 1 | voice PS_2A @t0 |
| other-dead | HIST07 / HIST21 / NORM / SAP | — | 0 | negative evidence (below) |

## 5. The silent members (59 live + 4 dead = 63; the F4 count)

Stated exactly: **233 audible + 59 live silent + 4 dead = 296.** (The rejected
delivery said "silent 38" against 296-254=42; after the repair the slice
re-measures 59 live silent + 4 dead = 63, and 296-233 = 63.)

Silent by type: ambient-silent 15, scene-indoor 19, portrait-dialogue 8,
intro-sequence 7, cinematic-tim 6, engine-spell 2, tim-op2-bound 2.

The negative evidence, by group:

- **The 4 dead** (HIST07, HIST21, NORM, SAP): zero reference in the 60 asm
  scripts (initAnimStruct sites), the 145 TIMs (op2), the engine literals and
  format families, the kLoLHistory table. (HIST21C.WSA is alive — the history
  table names hist21c.wsa; HIST21.WSA is a different member and is dead.)
- **The 5 DOR** (DOR_BRNO, DOR_CNCL, DOR_FLCH, DOR_SADY, DOR_VCTR): bound by the
  ONE computed `initAnimStruct` (LEVEL22 sub_03AA) through the computed
  `M.strings` index; no literal lua bind site, no voice/SFX resolves in the
  computed-bind moment (door animations). Negative evidence: the computed bind
  carries no sound call.
- **CHARGEN**: engine-referenced (HistoryPlayer CHARGEN.WSA,
  sequences_lol.cpp:343) but NOT in the kLoLHistory prologue table; no PS_ voice
  resolves. Negative evidence: absent from the history table.
- **WRITING**: an engine literal, but its engine sound event does not resolve to
  a wav in the inventory (the write-family SFX are carried by WRITE2E..6G).
  Negative evidence: no resolved sound event.
- **PGAS**: bound by the asm-only `initAnimStruct` of LEVEL14/LEVEL9 (the lua
  drops it; the card's computed-initAnimStruct note); its binding scenes carry no
  resolved voice/SFX in the slice. Negative evidence: no sound call in the bind.
- **The 15 TIM op2 silent** (BLINK, CLOSEUP, RICH3, DRNATHAN, LIZ_BIRD, ...):
  op2-bound in a TIM whose bind-window carries no voice event. DRNATHAN/LIZ_BIRD:
  their TIMs are pure animation (0 voice events, 800/1840 ms). RICH3/CLOSEUP/
  BLINK: LOLINTRO/LOLFINAL members whose op2 window falls between the intro's
  voice events. Negative evidence: the TIM simulation finds no voice in their
  window.
- **The 15 ambient-silent + the rest**: the member's own moment slice (its bind
  window, first voice line) carries no voice and no SFX; the negative evidence
  (the empty slice, the binding scene) is in `run/M006-INVENTORY-SUMMARY.md`.

## 6. The mechanism coverage (the gate)

Every sound mechanism of the card is covered by the inventory:

- **script voice/SFX**: playCharacterScriptChat / playDialogueTalkText /
  characterSays / queueSpeech (id+1000 file3 @NNNNs) / playSoundEffect — the
  core-6 rows, LYNN1, ROLAND1.
- **TIM ext7/ext13/ext14**: LYNN1/2, ROLAND1-4 (ext7/ext13 voices), the TIM
  SFX (ext14) via _ingameSoundIndex/vocList.
- **TIM op8/op10**: the intro/outro voice mechanism (BRIDGE: PORTCUL, GALUPRD1).
- **animator part sfx** (sfxIndex/sfxFrame, TimAnimator::update:212-213):
  UNBARIER (SHIELD1), DROEK (SNORT part sfx).
- **HistoryPlayer** (PS voices + HIST table + dynamic HIST18B-E): HIST01 (PS_1A/
  1B/1C), HIST02 (PS_2A), the 29 prologue members.
- **engine spells** (19 literal + mists4/litning4/gasexp3/write15 dynamic):
  BEZEL, MISTS1, LITNING1, DARKLITE, the 43 engine-spell members.
- **assignCustomSfx mutation**: applied per member moment (the track plays the
  custom name afterwards).
- **OUT OF SCOPE (evidence, never mixed)**: environmental SFX, music,
  printMessage — counted in `run/M006-INVENTORY-SUMMARY.md` (out of scope:
  music 108, print-message 3, tim-music 8, sfx-track-no-voice-file 1).

## 7. What was not measured (the honest list)

- The runtime party slot of a tlk voice (the speaker letter): the first letter
  with files is taken; the alternatives are the other letters of the same id.
- The runtime branch of the helper TIM loads (23 sites) and of a room function's
  conditional blocks: all possibilities are documented, none concatenated.
- The environmental SFX, the music, the printMessage: evidence only.
- The op21 random wait factor: taken as 0.
- **T2 (the build) and T3 (the acceptance) are NOT started and NOT claimed.**
  This delivery stops at the T0/T1 gate for the architect's validation.