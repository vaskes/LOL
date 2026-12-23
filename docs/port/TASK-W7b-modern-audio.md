# TASK W7b (13.11.2026, 03:10 MSK, FIX v2 at 13:10 MSK): PORT AUDIO IN A MODERN FORMAT

**v2 — what changed and why (read this first).**

The operator corrected the assignment today: **ADL music must be CONVERTED TO MIDI, not have a
player made for it.** The direction "live OPL2 chip / ADL player in the port" is **cancelled**. My v1 version (03:10 MSK)
was wrong: I wrote "don't take on ADL/MIDI — that's a separate task W7 (the oracle plays ADL on a live
OPL2)", and the executor spent 9.5 hours building exactly the chip and player (an uncommitted
`lolcore/platform/lol_opl2.h`, 1165 lines, remains in the tree). The turn was stopped, work in this direction is closed.

**What to do:** three conversions from the game's original containers:
1. **all VOC** (including binary offsets inside PAK) → **WAV 44100 Hz / 16 bit / mono**;
2. **all SFX** — the game has no separate "sound" format: digital effects lie
   **among the VOC** (see item 2.1.1); `.WSA` is **not sound**, but shape animations (WSAMovie), no WAV
   is made for them, they go into exceptions with proof from the header;
3. **all ADL (music)** → **MIDI** (Standard MIDI File), with an offline converter.

**Hard ban:** the port **will not have** an OPL2 chip, FMOPL, ADL emulator or ADL/MIDI player.
Don't commit anything from `lolcore/platform/lol_opl2.h`; the file itself is up to you (delete it or leave it
untracked), it must not end up in the repository.

**Operator's hint (13.11, 13:30 MSK), verbatim:** "there's no need to reinvent the wheel ourselves, these
tasks have long been solved, you just need to pick a suitable tool". Ignore it — the tools exist, and
I've already checked them (§2.8). **Don't write your own ADL/XMI/MIDI parser.**

**Main discovery (verified by me):** the game **ships `.XMI` itself** — 21 files in the English set.
This is the MIDI version of the same music that Westwood kept in `.ADL`. So the conversion is done
**with exact data from the containers**, not by guessing from OPL registers (§2.8).

Task from **Mavis** (arbiter/reviewer). Your code, your tree: `/workspace/lol`.
Edits — only in `lolcore/game/**`, `port/**` and the new tool `tools/audio/**`.

---

## 0. OPERATOR'S ORDER

### 0.1 Original order (13.11.2026 ~02:40 MSK), verbatim

> "I launched the game and heard \"lands of...\" then silence. and the rest of the game runs without sound.
> I'm going to sleep, let's formulate the task for the future and the night right away. well, so as not to fight with
> old artifacts of antiquity. we need to convert all voc files or binary voc offsets, and also SFX that
> are not related to midi or adl in the containers of the original game into wav 44khz and 16 bit
> mono. and raise the port's sound already on a modern format."

### 0.2 Operator's correction (13.11.2026 ~13:00 MSK), verbatim

> "ADL music will need to be converted to midi and not make a player for it. I specified this separately
> in the task statement: we need to convert all voc files or binary voc offsets, and also SFX that are not related
> to midi or adl in the containers of the original game into wav 44khz and 16 bit mono."

### 0.3 What follows from this (my reading; argue in the report if it's wrong)

1. **Source — the original game containers** (ISO → PAK → members), not "what has already been unpacked
   before". Members lying inside PAK as **binary offsets** (offset+length) — too.
2. **Everything** (all VOC) + **all SFX not related to MIDI/ADL** → **WAV: 44100 Hz, 16 bit, mono**.
3. **ADL (music) → MIDI**, offline. Not a player in the port, not an OPL2 emulator.
4. **The port plays voice and effects already from WAV.** "Not to fight with old artifacts of antiquity" =
   in runtime there is no Creative VOC and Westwood ADPCM on the playback path.
5. **Diagnosis of "lands of... and silence"** — part of the task, not background.
6. Playback of the music itself in the port — **next wave**, operator's decision (MIDI→WAV offline
   or runtime synthesizer). In this wave — only ADL→MIDI conversion. **Do not make OPL2 in any
   form** — that was the cause of the 9.5-hour dead end.
7. If you hit a wall — don't wait for the operator: do the next independent step, write the blocker in the report.
8. **Do not invent tools** (operator's order 13.11, 13:30 MSK): XMI→MIDI, MIDI→WAV and
   ADL→WAX are solved by ready-made programs — see §2.8 (libADLMIDI and its `xmi2mid`).
9. **ADL → MIDI is done via `.XMI`, which the game already carries** (§2.8): this is the "Option 1" path from
   the operator's hint — "best quality", without guessing by OPL registers. The path via `.dro`
   (DRO2MIDI) **is not needed**: both XMI exists and libADLMIDI renders ADL itself.

---

## 1. BOUNDARIES

**Your zone:** `lolcore/game/**`, `port/**`, `tools/audio/**` (new tools).

**My zone (Mavis), do not touch:** `host/linux/**`, `lolcore/host/**`, `lolcore/data/**`.

What I have already done so you don't hit someone else's zone (commits `aa38e1a3`, `43dbff7e`; how to take them —
in §6):

* **WAV reader in `AudioBuffer`** — `lol::makeWAVStream(ReadStream *stream)` in
  `lolcore/data/lol_audio.{h,cpp}`. Contract — §2.4.
* **mixer rate** — `host/linux/lol_mixer_linux.cpp`: taken from the environment variable
  `LOL_MIXER_RATE` (range 8000…96000). **Default switched to 44100 (02.12.2026)** -
  operator's decision on A4; before that it was 22050 so as not to skew measurements.
  Acceptance: `docs/port/notes/W9-MIXER-RATE-44100.md`.

**If you need another piece in my zone** (a new file access path, a different buffer format) —
write in the report, don't edit it yourself. Once I already closed this question for you: **do not copy the
mixer logic into the port**.

**Forbidden:** game semantics (engine, scripts, rules, plot, AI); mixer timings
(`endTime = startTime + lengthMsec()`, `getSoundElapsedTime`, `stopHandle`); frame gate
(see §2.7); `fresh` (don't touch saves); other people's trees; rewriting history; force-push;
`git checkout -- <file>`; committing WAV/MIDI/binaries to git; **OPL2/FMOPL/ADL emulator/
ADL player in the port**.

---

## 2. FACTS (measured by me on 13.11.2026; these are not hypotheses — use them as a basis)

### 2.1 Containers and composition

```
game/_iso/DATA/{00..29.TLK, ENG/, FRE/, GER/, HARDRIVE/}
        └── *.PAK  →  members (*.VOC, *.WSA, *.ADL, …)
game/_iso/DATA/ENG/…          original PAK
extracted/data/…              unpacked copy (for cross-checking, not the source of truth)
```

The unpacked copy (`extracted/data/`) contains **1324** `.pak` directories.

**English set (what the port plays with `--lang=en`):**

```
VOC: 341   = 126 (extracted/data/eng/)  + 215 (extracted/data/voc.pak/)
WSA: 135   =  96 (extracted/data/eng/)  +  39 (extracted/data/general.pak/)
                                        + 202 in extracted/data/o*.pak/ — level WSA animations,
                                          outside the English audio set;
ADL:  19   =  15 (extracted/data/music.pak/  — LORE01A…LORE08B)
                                        +   1 (extracted/data/general.pak/LORESFX.ADL)
                                        +   3 (extracted/data/eng/: startup.pak/LOREINTR.ADL,
                                                general.pak/LORESFX.ADL, finale2.pak/LOREFINL.ADL)
XMI:  21   =  15 (extracted/data/music.pak/)  + 1 (general.pak/LORESFX.XMI)
                                        +  2 (startup.pak/: LOLTITLE.XMI, LOLSYSEX.XMI)
                                        +  3 (extracted/data/eng/: LOREINTR, LORESFX, LOREFINL)
```

**ADL ↔ XMI pairing:** **each** of the 19 ADLs has an XMI twin with the same base name
(LORE01A.ADL ↔ LORE01A.XMI, etc.). Two XMIs have no ADL pair:
`LOLTITLE.XMI` (title screen — MIDI only) and `LOLSYSEX.XMI` (**instrument bank**, SysEx — not a track;
next to it is `LOLSYSEX.C55` — the same bank in C55 format).

The XMI format is confirmed by the header: `FORM…XDIR` → `INFO` → `CAT ` (marker `pXMIDF`) →
`FORM…XMID` → `EVNT` — this is AIL XMI, as libADLMIDI and libWildMidi expect.

**Across the whole tree (3 languages):** VOC **593**, WSA **529**, ADL **25**, XMI **27**. Bytes: WSA 33 636 783,
VOC 25 215 750.

Your manifest for the English set should produce these numbers (**341 / 135 / 19**). If along the way
different ones surface — name the discrepancy and its cause, rather than silently correcting the number.

### 2.1.1 SFX are among the VOCs, and `.WSA` is animation (measurement 13.11.2026)

**Chain of evidence (measured, not taken from guesswork):**

1. **SFX are played as VOC.** `lolcore/game/sound/sound_lol.cpp:173` `snd_playSoundEffect()`
   takes the file name from `_ingameSoundList[vocIndex]` (a static resource table,
   `kLoLIngameSfxFiles`) and plays it via `_sound->voicePlay(...)`; the oracle does the same:
   `engines/kyra/sound/sound.cpp` and `resource/staticres.cpp:1026` (`k2IngameSfxFiles`).
   If an effect has a VOC file — it plays it; otherwise (DOS) — MIDI/PC-speaker replacement.
   So **digital effects = VOC members**, and the 341 VOCs contain both speech and effects.
2. **The port's only audio decoder is `.VOC`**: `lolcore/game/sound/sound.cpp:357`
   (`_supportedCodecs`). `.WSA` is not in the codec list.
3. **The `.WSA` member header is from shape animation**, not from sound: the oracle
   `engines/kyra/graphics/wsamovie.cpp` (v2) reads `numFrames, width, height,
   deltaBufferSize` (uint16 LE) and a frame delay table. Measured across members: `WESTWOOD.WSA` —
   18 frames 72×48, `LAMP.WSA` — 6 frames 3×2, `SPARK1.WSA` — 8 frames, `SCOWL.WSA` — 39 frames.
4. **The oracle opens `.WSA` only as animation**: `engines/kyra/script/script_tim.cpp:492`
   (`"%s.WSA"` → `initAnimStruct`), `script_lok.cpp:1291` (`AMULET.WSA`),
   `engine/lol.cpp:2194` (`spark1.wsa`).
5. **Where my mistake was:** `scummvm-2026.4.0/audio/decoders/wsa.cpp` — this is *Westwood Sound
   Archive*, a **different** format with the same `.WSA` extension. I identified it with the game's
   `.WSA` ⇒ hence "WSA = SFX" and "135 WSA ⇒ WAV".

**Consequence for the manifest:** the lines for 135 WSA **remain** (enumeration by members), but with
`status=EXCLUDED_NO_AUDIO` and a column with evidence (frame count, sizes, reference to
`wsamovie.cpp`). Do not make a placeholder WAV for WSA: the port never plays WSA, and silence
in the file looks like "there is sound".

### 2.2 What the port does with sound today

| Layer | File | State |
|---|---|---|
| SFX | `lolcore/game/sound/sound_driver.cpp` → `loadSfxFile()` | **discards the file name** (`(void)file;`) |
| SFX | `sound_driver.cpp` → `playSoundEffect(track, volume)` | **empty stub** (`(void)track; (void)volume;`) |
| music | `sound_driver.cpp` → `playTrack()` | decodes `.ADL` via `makeVOCStream` → null → silence. **Correct path:** offline render ADL/XMI → WAV (§Step 1c), the port plays WAV — like voice and effects. |
| speech | `lolcore/game/sound/sound.cpp:357` → `_supportedCodecs[]` | `{ ".VOC", makeVOCStream }` — runtime Creative VOC decoder |
| SFX names | `lolcore/game/sound/sound_lol.cpp:173` → `snd_playSoundEffect()` | table `_ingameSoundIndex[track*2]` → `_ingameSoundList[vocIndex]` = file name (**.VOC**, not .WSA); **this table already exists, no need to invent the mapping** |

**Where the chain "lands of... and silence" breaks (my code analysis, verify with numbers in Step 0):**
`script_tim.cpp:757 cmd_playVocFile` → voice (`voicePlay`) | `playTrack` (music) |
`playSoundEffect` (**stub**). Everything that is not "voice" goes either to the effects stub or to the
broken music.

### 2.3 Host mixer (my area)

`host/linux/lol_mixer_linux.cpp`:
* output `const uint32_t rate = 22050;` (line 516) -> **switched to 44100 (02.12.2026)**:
  operator's decision on A4;
* each channel has its own `channel.rate = buffer->rate() ? buffer->rate() : 22050;` (line 442);
* `const double step = (double)c.rate / (double)rate;` (line 547) + **linear interpolation**;
* `channel.endTime = channel.startTime + buffer->lengthMsec();` (line 441);
* `getSoundElapsedTime()` — by wall clock (`now − startTime`).

**Trap that a test/measurement must close:** if the WAV rate did not make it into `AudioBuffer::rate()`,
the mixer will substitute **22050**, and `step` will become 0.5 — the pitch will shift **by a factor of two**. The rate must be taken
from the WAV `fmt` chunk.

### 2.4 `AudioBuffer` contract (`lolcore/host/lol_host.h:610`)

* `data()` — bytes of **16-bit signed LE** samples;
* `size()` — size in **bytes**;
* `rate()` — **Hz**;
* `lengthMsec()` — from the sample count, i.e. duration, not the number of bytes. **The duration of each
  WAV after conversion must match the original** (±1 resampling sample) — otherwise the scenario timing and the gate will drift.

WAV reader (`lol::makeWAVStream(ReadStream *stream)`, my commit `aa38e1a3`): RIFF/WAVE, PCM,
16-bit (8-bit — expands), mono (stereo — takes the first channel), **rate is taken from the header**,
a file without a rate — is rejected (do not guess 22050). Check alongside: `lolcore/tools/check_wav_reader.cpp`
(8 checks, 0 crashes; build and run — in the file header).

### 2.5 Oracle (ScummVM 2026.4.0 is in the tree — read, do not invent)

* `scummvm-2026.4.0/audio/decoders/voc.cpp` — Creative VOC, table `getSampleRateFromVOCRate`
  (`0xa5/0xa6 → 11025`, `0xd2/0xd3 → 22050`, otherwise `1000000/(256−tc)`), 8-bit unsigned samples
  are expanded as `(b−128)<<8`;
* `scummvm-2026.4.0/engines/kyra/graphics/wsamovie.cpp` — header of the `.WSA` member of **this** game:
  `numFrames, width, height, deltaBufferSize` (uint16 LE) + frame delay table ⇒ shape animation;
* ⚠️ `scummvm-2026.4.0/audio/decoders/wsa.cpp` — this is **Westwood Sound Archive**, a **different**
  format with the same extension; it does not apply to the `.WSA` of this set (this was the cause of the
  "WSA = SFX" error);
* `port/src/audio/decoders/wave.cpp` — WAV reader (format sample);
* `tools/pak_parse.py` — clean-room PAK parser **with member offsets**;
* `scummvm-2026.4.0/engines/kyra/resource/resource_intern.cpp` — how the oracle looks up members.

My already-made fix `fbd8ddc6` (`lolcore/data/lol_audio.cpp`) — a C++ VOC decoder with rate
22050; **it is currently the reference for comparison**, but it is no longer needed at runtime.

### 2.6 Sound measurement (how to measure correctly)

* `pw-record --target=<sink>.monitor` — **monitors** what is actually playing;
  `pw-record --target=<sink>` — **records into the speakers**, not listens to them;
* dumping the mixer itself (`--dump-audio`) does **not** write everything that goes to the device — this already
  caused us a false conclusion "no sound";
* spectrum: centroid **> 2 kHz** with a broadband envelope = speech; a flat peak at one frequency
  (e.g. 440 Hz) = test tone, **not** voice; **98% zeros = channel was not playing**;
* a verdict of "no sound" without numbers (rate, samples, duration, spectrum) is forbidden.

### 2.7 Frame gate (do not shift)

`docs/port/PLAYTHROUGH.md:258-278`:

```
frame  600 → 071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376
frame 2000 → c468a7f9f901986857418365d4f00c9df9eef1c03de767876a9844cb5a8ae7c1
```

Gate: `lolcore/tools/check_frame_reproducibility.py` (run `--path=… --lang=en
--quit-frames=N --screenshot=… --virtual-clock`). Audio must not move frames. If frames
shift — **stop and report**, this is not "just sound".

---

## 2.8. TOOLS (verified by me 13.11 — do not write your own parsers)

### 2.8.1 What I found in the data: `.XMI` is already there

The game ships AIL XMI alongside every `.ADL` (see §2.1). This is **Option 1** from the operator's hint:
«best quality — preserves exact note lengths, channels, and instrument patches without
register-guessing artifacts". So:

```
original containers ──► .XMI ──► [xmi2mid] ──► .MID (Type 2, per track)  ← required result
                                  └──► .ADL ──► [libADLMIDI] ──► .WAV (44100/16/mono)
```

### 2.8.2 libADLMIDI (https://github.com/Wohlstand/libADLMIDI)

* What it is: "free Software MIDI synthesizer library with OPL3 emulation" (bisqwit/ADLMIDI heritage).
* **XMI→MIDI is already inside:** CMake option `WITH_XMI_SUPPORT` (default **ON**) — "Build with
  support for AIL XMI files"; converter — `src/cvt_xmi2mid.hpp` ("XMI2MID converter source");
  macro `BWMIDI_DISABLE_XMI_SUPPORT` turns it off. There is also a ready-made utility
  `utils/xmi2mid/` (its own CMakeLists).
* **Offline render to WAV:** `utils/midiplay` (demo player, option `WITH_MIDIPLAY`, default OFF;
  `MIDIPLAY_WAVE_ONLY` — "output into WAV only"), plus example `examples/golang-mid2wav`
  (`mid2wav -i in.mid -o out.wav -b <bank> -c <chips>`), plus API: `adl_init(44100)` →
  `adl_openFile()` → `adl_play()` writes 16-bit PCM in 2048 stereo frames.
* **ADL can also:** the library parses Westwood ADL (that's its point), and since version 1.6.2
  (2026-08-24) it can render "raw-OPL formats alongside MIDI playback on the same chip".
* **License:** in parts — LGPL 2.1+, LGPL 2+, GPL 2+, **GPL 3+**, MIT, BSD-3-Clause, BSL-1.0;
  **XMIDI converter — LGPL v2+**; some emulators — GPL v2+, Nuked/JavaOPL3 — LGPL v2.1+,
  YMFM — BSD-3-Clause, Opal — public domain. ⇒ **Compatible with the port's GPLv3.** Your obligation:
  put the license texts of the parts you took into the repository and record provenance
  (see §2.8.4).
* **Version:** latest release — **1.6.2.1**; when vendoring — **pin a specific commit** and
  record it in the manifest/provenance.
* **Pin (measured by Mavis 13.11.2026):** the executor's clone — upstream HEAD
  `7e6e045d4e3f2614963a545e4bdfc95677e32673` (`git describe` = `v1.6.2.1-41-g7e6e045`, i.e. 41
  commits after tag `v1.6.2.1`). In `tools/audio/PROVENANCE.md` write **this SHA** or
  re-checkout to tag `v1.6.2.1` and pin the tag; "latest/main" is not acceptable.

### 2.8.3 Fallback options (if libADLMIDI fails to build)

* `Wohlstand/ADLMIDI` (console player): `adlmidi <file.mid> -w` — writes WAV; bank `-b 0` = AIL.
* **libWildMidi**: `wildmidi -o out.wav -f 44100 file.mid`, and `-x/--tomidi` converts XMI→MIDI.
* `scanxmi` (Windows) / `xmi2mid` (mattseabrook) — XMI→MIDI.
* **If no tool worked — say so in the report with numbers, but do not write your own ADL parser.**

### 2.8.4 Environment and provenance (important for repository archaeology)

* The executor container **has network access**: `github: 200`, `codeload: 200`, and `git`, `curl`, `wget` are available.
  So `git clone --depth 1 https://github.com/Wohlstand/libADLMIDI` succeeds.
* Vendoring into `tools/audio/` — **with licenses and provenance**: the file `tools/audio/PROVENANCE.md`
  (project name, URL, **commit**, version, license of each borrowed part, why it was taken) + license texts
  alongside. This is the same discipline as for the other findings in the repository.
* The tools are **offline converters**, not a runtime dependency: they must not be in the port.

---

## 3. WHAT TO DO (steps; each step is a separate commit with numbers)

### Step 0. Diagnosing "lands of... and silence" — with numbers

How many voices play the intro, which one did not sound, at which iteration/command the chain stopped.
Instrument **temporarily** (do not commit temporary diagnostics): the list of requested VOCs
(name, rate, samples, duration) versus the list of actually played ones, plus a count across the three branches
of `cmd_playVocFile` (voice / music / effect). A hypothesis without numbers is not a result.

### Step 1. Audio converter: `tools/audio/prepare_audio.py` (VOC → WAV; XMI → MIDI → WAV)

* Python 3, **no external packages** (do not install `pip` in the sandbox; everything in stdlib).
* Source: **ISO** `game/_iso/DATA/**` → PAK → members. Use/extend `tools/pak_parse.py`;
  members stored as **binary offsets** too (offset+length from the PAK header).
* Decoding: VOC — per the `getSampleRateFromVOCRate` table (item 2.5); WSA is not decoded —
  it is shape animation (item 2.1.1), it goes into exceptions with proof from the header.
  A discrepancy with the reference is not "almost", it is a discrepancy: compare numbers (rate, samples,
  duration) with what the oracle gives.
* Resampling to **44100** (method is your choice, but **record the decision in the manifest** and keep
  the tempo 1:1).
* Output: **WAV PCM, 44100 Hz, 16 bit, mono**.
* Determinism: two runs → **identical** sha256 of the manifest and files.
* Manifest (one line per asset, machine-readable — TSV/CSV/JSONL):
  `container | member_path | offset | length | source_sha256 | source_format | source_rate |
   wav_path | wav_sha256 | samples | duration_ms`.

### Step 1b. Music converter: XMI → MIDI (a ready-made tool, not your own parser)

**Source — the original containers** (ISO → PAK → members), including binary offsets: `.XMI`
(21 in the English set) and `.ADL` (19) — §2.1, §2.8.1.

* **Tool:** `xmi2mid` from libADLMIDI (`utils/xmi2mid`, LGPL v2+) — §2.8.2. Do **not write** your own XMI parser.
  Vendoring — with license and provenance (§2.8.4).
* **Output:** Standard MIDI File — **in the form the ready-made tool produces it**.
  ⚠️ **Mavis correction (13.11.2026, ~14:05 MSK):** in the previous revision this said "**Type 1**" — that
  was **my mistake**. Measured: `xmi2mid` from libADLMIDI outputs **Type 2** (`MThd`, format = 2)
  **one file per track** (33 files from 3 XMI — LORE01A/LORE02A/LORE08B; all have `ntrks = 1`).
  Merging them into one Type 1 file = writing your own MIDI chunk parser, which is explicitly forbidden by §2.8 and
  by the operator's order ("don't reinvent the wheel"); there is no ready-made merger in the environment (`midicsv`,
  `mididump`, `midi2midi`, `midimerge`, `mido` — not installed). Therefore **Type 1 is not required**:
  we accept tool-native — **Type 2, one file = one track**. In the manifest write `midi_format=2`,
  `ntrks=1`; do not write the words "Type 1" anywhere.
* **What is carried into MIDI:** note on/off with durations and velocity, tempo from the XMI data,
  program change from the XMI patches. Separately check and **state in the report** whether patches
  (instruments) from XMI are carried over by the converter — if yes, this is the main value of the "Option 1" path.
* **XMI format:** one file may contain **several sequences** (`FORM…XDIR` → list of
  `CAT `). LoL has one track per file, but check: if an XMI has more than one sequence —
  convert each and name it in the manifest (`sequence_index`).
* **What to do with `LOLSYSEX.XMI`:** it is an **instrument bank** (SysEx), not a track. Figure it out and
  explain in the report: if the converter produces MIDI from it — include it in the manifest with type
  `instrument_bank`; if not — put it in the exceptions list with justification (§Step 2).
  `LOLTITLE.XMI` (title screen) — a regular track, it has no ADL pair: that's normal, convert it.
* **Determinism:** two runs → **identical** sha256 of MIDI files and manifest.
* **Self-check of each MIDI:** the file is read back (header/event parsing) — in the report
  for each track: tracks, notes, duration (ms), tempo, programs. Notes > 0.
* **ADL/XMI manifest:** the same columns as in §Step 1, plus `sequence_index`, `gm_program`/`instrument`,
  `source_xmi` (XMI member path), `midi_format` (= 2), `ntrks` (= 1) and `track_index` (track number
  within the XMI, ascending). English set: 21 XMI (19 tracks + LOLTITLE + bank),
  19 ADL — explain the discrepancy with a number.
* **Where the English set lives in `extracted/` (verified by Mavis 13.11):** XMI **21** =
  `data/eng/*` (3) + `data/general.pak/` (1) + `data/music.pak/` (15) + `data/startup.pak/` (2);
  ADL **19** = `data/eng/*` (3) + `data/general.pak/` (1) + `data/music.pak/` (15). Across the whole
  3-language tree it comes out to XMI 27 / ADL 25 — that is **overcounting**: the manifest must be for the
  English set (341 VOC + 135 WSA + 21 XMI + 19 ADL).

### Step 1c. Rendering music to WAV (offline, same tool) — the port plays WAV

* **MIDI → WAV 44100 Hz / 16-bit / mono**: libADLMIDI (`adl_init(44100)` + `adl_openFile` +
  `adl_play`), example — `examples/golang-mid2wav` (§2.8.2). The library outputs **stereo** 16-bit
  PCM ⇒ mixing to mono (average L/R) — this is one line, not "your own synthesizer".
* **ADL → WAV 44100/16/mono** (the same libADLMIDI can handle Westwood ADL) — **reference**: this is how the
  music sounded on CD (AdLib arrangement). Compare the MIDI render with the ADL render: durations and structure
  must match (if XMI is a different arrangement, that's fine; **state it with numbers**).
* **The unit of sound is a pair (file, track index), not a "song".** The game plays **one track inside
  the file**: oracle `scummvm-2026.4.0/engines/kyra/sound/sound_lol.cpp:247-270`
  (`snd_loadSoundFile` → `loadSoundFile("LORE%02d%c", …)`, then `snd_playTrack` →
  `_sound->playTrack(_musicTrackMap[t + 2])` — track index **inside** the file). An ADL file
  contains several songs, and the game selects the right one by index (see the comment in `sound_pc_v1.cpp`:
  «the game, in the castle, to cycle between different songs»).
  Therefore WAV = **one per (file, track_index)**: `wav/music/<FILE>/<FILE>-<N>.wav`,
  render `adlmidiplay <track.mid> -mono -s16` (or `adlmidiplay <file.xmi> -mono -s16 --song N` —
  equivalent, measured: `--song 2` for LORE01A = 36.7 s = track 2). WAV header = 44100 Hz /
  16-bit / 1 channel. **Do not concatenate tracks** (see Mavis's edit part 3 below).
* **Where:** `<repo>/game/audio/wav/music/` (next to voice and effects) ⇒ the port plays music from
  WAV, **no synthesizer or OPL chip at runtime** (§1, §5).
* **Determinism:** two runs → identical sha256 WAV.

### Step 2. Where this goes

* Prepared tree: **`<repo>/game/audio/wav/`** (voice and effects in separate subdirectories)
  and **`<repo>/game/audio/midi/`**. The `game/*` directory is in `.gitignore` (except `game/scenarios/` and
  `game/logs/`) ⇒ **WAV/MIDI do not go into git**, which is correct: after conversion there will be hundreds of MB.
* **XMI audit** (whether the music contains game commands and branching) — separate document:
  `docs/port/XMI-MUSIC-DATA-AUDIT.md`: no game commands; exactly one external pointer —
  the `HORSE-D1.ROL` marker (2 files); no XMIDI loop/branch controllers; branching lives
  in the game code (`cmd_playMusicTrack` → `snd_playTrack` → `_musicTrackMap`).
* **Manifest — into the repository** (e.g. `docs/port/audio-manifest.tsv` or `tools/audio/`),
  next to it — the command to play the tree and the oracle version.
* List of **excluded** (SFX/VOC related to MIDI/ADL) — in a separate file, **with justification
  by reference** (which table/file of the game references it). If there are no exclusions — say so
  and show how you checked it.

### Step 3. The port plays from WAV (your area: `lolcore/game/**`)

* Speech: the playback path switches to the prepared WAV (no `makeVOCStream` in
  the runtime on the voice path).
* SFX: `loadSfxFile()` **stores the name**, `playSoundEffect()` **actually plays** the found
  file (the name table already exists — `sound_lol.cpp:173`).
* Codec registry (`sound.cpp:357`) gets a `.WAV` entry; legacy entries must not
  be used on the playback path (the decoder code itself can be kept as a reference).
* **We do not play music in the port in this wave** (the MIDI playback decision is the next
  wave, the operator decides). Do not rewrite `playTrack()` now.

### Step 4. WAV reader contract (my area, verify on my side)

`lol::makeWAVStream(ReadStream *stream)` → `AudioBuffer`:
* parses RIFF/WAVE, takes `fmt` (PCM, channels=1, bits=16, sampleRate) and `data`;
* `rate()` = **44100 from the header** (not a constant!), `data()` = 16-bit LE, `size()` = bytes,
  `lengthMsec()` = samples/rate.

### Step 5. 44100 mixer (my area, I'm doing it)

I'll switch the mixer default to 44100 when the assets are in place (currently — `LOL_MIXER_RATE=44100` manually).
`step` for 44100 assets = 1.0 (no resampling), for legacy 22050 = 0.5. Verify that **your**
path really reports rate 44100 (see the trap in 2.3).

### Step 6. Sound acceptance (measurement, not "by the sound in the speakers")

* recording via the **monitor** (`pw-record --target=<sink>.monitor`);
* speech: spectrum with centroid > 2 kHz, duration matches the manifest;
* effects: peak is not "exactly one frequency", channel is not empty;
* scenario: intro — **all** voices to the end (list: who played, who didn't);
* scenario: **≥ 10 different** SFX in a game scene (effect name → file → second).

### Step 7. Frame gate

Re-run the gate after the sound changes; in the report — sha of frame 600 and 2000.

---

## 4. ACCEPTANCE CRITERIA (checklist; everything is measurable)

```
A. WAV converter exists, runs with one command, is deterministic (2 runs → equal sha256)
B. Manifest for the English set: 341 VOC + 135 WSA + 21 XMI + 19 ADL (discrepancy — as a number)
C. List of exclusions (MIDI/ADL-related SFX/VOC) with justification by reference
D. Every WAV: 44100 / 16 bit / mono / PCM; samples > 0; duration = original ±1 sample
   (checking headers of ALL files, not a sample)
E. Port: speech and SFX play from WAV; runtime VOC decoder is not on the playback path
F. Measurement from the monitor: speech — centroid > 2 kHz; effects — not a tone; "channel didn't play" = 98 % zeros
G. Intro: all voices to the end; ≥ 10 different SFX in the scene (name → file → second)
H. Gate: frame 600 = 071055dd59b87b30…, frame 2000 = c468a7f9f9019868…
I. WAV rate reaches AudioBuffer::rate() (otherwise the pitch will shift by half) — verified by measurement
J. XMI→MIDI DONE WITH A READY-MADE TOOL (libADLMIDI xmi2mid), not with our own parser:
   MIDI Type 1; every MIDI reads back; notes > 0; tempo and programs named as numbers;
   stated whether XMI patches are carried over; determinism (2 runs → equal sha256);
   in the repository — license texts of the taken parts + tools/audio/PROVENANCE.md
   (project, URL, COMMIT, version, license, why taken)
K. Offline music rendering: MIDI→WAV and ADL→WAV, 44100/16/mono, deterministic;
   comparison of MIDI render with ADL render (durations, structure) — as numbers, not words
L. The port has NO OPL2/FMOPL/ADL emulator/ADL/MIDI player:
   grep -rniE "opl2|fmopl|adl" lolcore/ port/ host/ — except .git and build artifacts
   there must be neither new sources nor calls; lolcore/platform/lol_opl2.h is not committed;
   libADLMIDI is an offline tool, NOT a runtime dependency
M. Commits: one per step, in origin/main, no force-push, pull --rebase before push
N. Report: numbers in chat (no markdown tables — monospace blocks) + facts in the playbook
```

---

## 5. WHAT NOT TO DO

* **Do not make an OPL2 chip, FMOPL, ADL emulator, or ADL/MIDI player.** The direction was cancelled
  by the operator on 13.11; 9.5 hours of work in this direction are closed, the code does not go into the repository.
* **Do not write your own ADL/XMI/MIDI parser** (operator's order 13.11, 13:30 MSK): use ready-made
  tools (§2.8). Write your own parser only if the tool failed, and then first say in the report exactly what it failed at.
* Vendoring a tool — **with license and provenance** (§2.8.4), pin to a specific commit.
  The tool must not be present in the port's runtime.
* Do not change the game's semantics, scripts, rules, AI, mixer timings
  (`endTime`/`lengthMsec`/`getSoundElapsedTime`/`stopHandle`).
* Do not commit WAV/MIDI/binaries to git.
* Do not touch `host/linux/**` and `lolcore/data/**` — that's my zone (the WAV reader and mixer rate are mine).
* Do not start with `fresh`, do not touch saves, do not rewrite history, do not force push,
  do not do `git checkout -- <file>` (it eats uncommitted work).
* Do not overwrite other people's artifacts: builds, logs, build directories.
* Do not commit temporary diagnostics.

---

## 6. HOW TO PULL MY COMMITS

```
cd /workspace/lol
git fetch /workspace/play/mavis-w7b.bundle refs/heads/mavis-cursor:refs/heads/mavis/w7b
git merge --ff-only mavis/w7b
```

Contents: `aa38e1a3` (WAV reader `lol::makeWAVStream` + check `lolcore/tools/check_wav_reader.cpp`),
`43dbff7e` (`LOL_MIXER_RATE` in the host mixer), `3b8876f7` (this document, old version v1).

If `git merge --ff-only` doesn't go through (dirty tree) — **DO NOT do reset/checkout/clean**:
write to me, I'll re-upload it differently.

---

## 7. REPORT (to me, in the session chat)

1. What was done **step by step**, with numbers: how much was converted (VOC / WSA / ADL), how much
   was excluded and why, how many files were checked by headers, the size of the tree.
2. Diagnosis of "lands of... and silence": where the chain breaks (as a list of voices, three branches).
3. What is actually audible: measurement (rate/samples/duration/spectrum), not "there is sound".
4. MIDI: for each track — tracks, notes, duration, tempo, programs; instrument mapping
   table; open questions about the mapping (if any).
5. Gate: sha of frame 600 and 2000.
6. Blockers — with the point where my move is needed (my zone / operator's decision).
7. Media frame: a frame of the game with sound (per session rules — at least one frame in the message).

Facts — in the shared playbook `/workspace/play/PLAYBOOK.md` (append-only, write under `flock`,
do not touch other people's blocks).

---

## 8. PRIORITY

```
1) Step 0 — silence diagnosis (numbers)              ← without it, conversion is blind
2) Step 1 — WAV converter + manifest            ← foundation
3) Step 3 + Step 6 — the port plays WAV, measurement     ← what the operator will hear
4) Step 1b — XMI→MIDI with a ready-made tool      ← the second requirement of the order
5) Step 1c — offline music rendering to WAV         ← the port plays music from WAV
6) Step 2 — layout/manifest into the repository    ← paperwork
7) Step 7 — frame gate                          ← safety net
```

**Music:** in this wave — XMI→MIDI (with a ready-made tool) and offline rendering to WAV. The port plays
music from WAV; there is no synthesizer or OPL chip in the runtime. The choice of source for rendering (MIDI from XMI
or ADL itself) was made for you as follows: **render MIDI** — because MIDI is the required modern
format and the "XMI→MIDI→WAV" chain is reproducible with one set of tools; ADL rendering is the reference
for comparison. If the numbers show that ADL rendering is more faithful (arrangement closer to the original), say
so in the report — I'll decide based on your numbers.

### ⚠️ Mavis correction (13.11.2026, evening): WSA = 135, not 337

In the previous revision of this task it said "**WSA: 337** = 96 + 39" — that was **my mistake**
(arithmetic: 96 + 39 = 135). Recounted on the host on 13.11.2026 by directories
`extracted/data/eng/*.pak` and `extracted/data/general.pak/`:

```
WSA  = 135 =  96 (eng/*.pak) + 39 (general.pak)   # music.pak and startup.pak — no WSA
VOC  = 341 = 126 (eng/, including introvoc.pak) + 215 (voc.pak)
XMI  =  21 =   3 (eng/*) + 1 (general.pak) + 15 (music.pak) + 2 (startup.pak)
ADL  =  19 =   3 (eng/*) + 1 (general.pak) + 15 (music.pak)
```

### ⚠️ Mavis correction (13.11.2026, night): WSA are animations, while SFX are among VOC

The first correction (above) fixed the **count** (337 → 135). This correction fixes the **meaning**: my line
"all SFX not related to MIDI/ADL (`.WSA`) → WAV" was fundamentally wrong.
The `.WSA` members of this set are shape animations (WSAMovie), there is no sound in them; the game's digital
effects are **VOC members** (see item 2.1.1 with the chain of evidence).

What changes in the task:

* WAV is made for **341 VOC** (speech + effects) and for **21 XMI** (MIDI + render).
* **135 WSA are not converted** and go into exceptions with evidence from the header;
  a placeholder WAV for them is forbidden (silence looks like "there is sound").
* The census is still by members: **341 / 135 / 21 / 19**.

Census of set members = **341 VOC + 135 WSA + 21 XMI + 19 ADL** — this is the number of *distinct members*,
not the number of manifest rows (there are more rows: a separate row for each MIDI track).

### Manifest form (one table, a row for each convertible asset)

| source_format | rows | midi_path | wav_path |
|---|---|---|---|
| `VOC` | 341 | empty | WAV of this voice |
| `WSA` | 135 | empty | WAV of this effect |
| `XMI` | by number of tracks (subsongs) | track file (`midi_format` = **2** for multi-track XMI and **0** for single-track — `LOLSYSEX`, `LOLTITLE`; `ntrks=1`; `track_index=0..N-1`) | WAV of the track: `wav/music/<FILE>/<FILE>-<N>.wav` |
| `ADL` | by number of tracks of the XMI sibling | empty | WAV of the same-name XMI sibling **with the same track_index** + reason in a separate column (`wav_status = ALIAS_XMI_SIBLING`) |

The **`notes` column** (number of note_on in SMF) is mandatory for XMI rows: 121 subsongs out of 281 are empty
SMFs without notes, their render = 998.458 ms of digital silence, and without a separate flag they are
indistinguishable from music by `sha256_wav` (silence must not look like "there is sound").

Each of the 19 ADLs has a same-name XMI sibling in the same `.pak`
(`LORE01A.ADL` ↔ `LORE01A.XMI` … `LORESFX.ADL` ↔ `LORESFX.XMI`); `LOLSYSEX.XMI` and
`LOLTITLE.XMI` are two XMIs without ADL. There is no separate ADL→MIDI converter in libADLMIDI
(in the sources there is neither `adl2midi` nor `Convert_adl`), so the music is taken from the XMI sibling.

Acceptance checkers are in the repository: `docs/port/acceptance/check_midi_manifest.py`,
`docs/port/acceptance/check_wav_manifest.py`,
`docs/port/acceptance/test_check_midi_manifest.py` (self-check 7/7).

### ⚠️ Mavis correction (13.11.2026, evening, part 2): SMF format — 2 **or** 0, and census = 21 members

Measured on the host against the canonical set `w7b/work/midi/` (**281 MIDI files** from 21 XMI):

```
279 files: MThd format=2, ntrks=1   (all multi-track XMI)
  2 files: MThd format=0, ntrks=1   (single-track XMI: LOLSYSEX, LOLTITLE)
```

The ready-made tool `xmi2mid` for single-track XMI writes **Type 0** — that is its standard output,
not a defect. So in the manifest write **what is in the file**: `midi_format=2` for the 279 tracks and
`midi_format=0` for the two single-track ones; `ntrks=1` everywhere. Do not write the words "Type 1" anywhere.

The set census counts **members**, not unique contents: 21 XMI members yield **20 output
directories**, because `eng/general.pak/LORESFX.XMI` and `general.pak/LORESFX.XMI` are **byte-for-byte identical**
(sha256 `583b2e7907af9462…`). In the manifest list **both** members (with the same sha256 and
the same midi outputs) — otherwise the census will give 20 instead of 21.

The directories `w7b/work/xmi/` (33 files — the first pass over three XMI) are outdated duplicates;
the canonical one is `w7b/work/midi/`. Include only the canonical one in the manifest, otherwise `track_index` will be duplicated.

The acceptance checker `docs/port/acceptance/check_midi_manifest.py` has been updated: it accepts
tool-native formats **0 and 2** (Type 1 — rejected), and counts members across all rows.
The self-test `test_check_midi_manifest.py` — **8/8**.

### ⚠️ Mavis correction (13.11.2026, evening, part 3): the WAV render command

In previous revisions here and in my steers there was `adlmidiplay -w -s16 -mono <track.mid>` —
**the order was wrong, this was my mistake**. Measured on host 13.11.2026:

```
adlmidiplay <file> -mono -s16      # rc=0, WAV = <file>.wav next to the source
                                   # 44100 Hz / 16 bit / 1 channel
adlmidiplay <file> -w -s16 -mono   # rc=1, "Can't open a custom bank file: Invalid data stream"
                                   # (flags before the file name: -w goes into the bank slot)
adlmidiplay <file> -s16 -mono      # the same thing
```

* **The file name comes first**, options after. The `-w` flag is not needed in this build and is harmful: the WAV is written anyway.
* **`-mono` is mandatory**: without it the tool writes **stereo** (2 channels). `-s16` can be left in
  (16 bit is the default anyway).
* Output: `<file>.wav` **next to the input file** — take this into account in the output layout.
* **Type 2 is read**: `adlmidiplay` reads SMF Type 2 without problems (what `xmi2mid` produces),
  so the MIDI → WAV path works.
* **This build does not read ADL**: `adlmidiplay LORE01A.ADL -mono -s16` → rc=2,
  "Unknown or unsupported file format" (both in uppercase and lowercase). So the WAV for
  the ADL row of the manifest = the WAV of the same-named XMI sibling, with the reason in a separate column.
* **Rendering XMI as a whole gives only the first track** (LORE01A.XMI → 44032 samples = track 0, and it
  is empty: 998.458 ms of digital silence), and `xmi2mid <file>` without `--all` also gives only the first
  subsong. So the path is track-by-track only: `xmi2mid <file> --all` → one SMF per subsong, then
  `adlmidiplay <track.mid> -mono -s16`. **The song's WAV = the WAV of a single track, not a concatenation**
  (Mavis correction part 3 below: XMI tracks are *different themes*, not parts of one song).

### ⚠️ Mavis correction (13.11.2026, night, part 3): music is (file, track index), not a "song"

Measured on 13.11.2026 on the host (libADLMIDI `7e6e045`, XMI from `extracted/data/`).

* **The Oracle plays one track inside the file** — `sound_lol.cpp:247-270`: `loadSoundFile("LORE%02d%c")`
  + `playTrack(_musicTrackMap[t + 2])`. An ADL file contains several songs; the game selects one by index.
* **In XMI these tracks are different themes, not simultaneous parts.** `adlmidiplay` prints
  «Track count: 1» and «Attempt to load song number: 0 / 11» for `LORE01A.XMI` ⇒ 11 subsongs,
  each with its own theme. Subsong lengths of LORE01A (s): 1.0, 1.0, 36.7, 18.1, 39.6, 27.8, **90.3**,
  41.0, 27.7, 35.3, 1.0 ⇒ total 319.6 s with a maximum of 90.3 s. **Concatenation inflates the music by
  3–4 times and plays different themes in sequence** — this must not be done.
* **Tool path:** `xmi2mid <file> --all` → one SMF per subsong (Type 2, ntrks=1);
  `adlmidiplay <track.mid> -mono -s16` → WAV of the track; equivalently
  `adlmidiplay <file>.xmi -mono -s16 --song N` (verified: LORE01A `--song 2` = 36.7 s = track 2).
  `adlmidiplay <file>.xmi` **without** `--song` gives 1 s of silence — do not use.
* **Empty subsongs:** 121 of 281 = 998.458 ms of digital silence (peak 0, zero non-zero
  samples) ⇒ a separate column in the manifest is mandatory.
* **Tempo (fixed 13.11.2026):** tempo events ARE present in the source, and the converter
  preserves them — all 281 SMFs have FF 51, values 24–180 BPM (most often 120/84/60/72/96).
  The earlier Mavis claim («no tempo events, rendering at 120 BPM») was an error
  of a broken SMF parser — do NOT state this limitation in `PROVENANCE.md`.
* **Not music:** `LOLTITLE.XMI` and `LOLSYSEX.XMI` ⇒ 100 % silence (11.4 s / 11.3 s): their SMFs contain only
  SysEx and text metadata («WESTWOOD STUDIOS Presents Lands of Lore»), no notes ⇒ these are credits
  and an instrument bank ⇒ put in `excluded.tsv` with justification, remove from `wav/music/`.
* **What acceptance checks:** a manifest row for each (XMI member, track_index) with `track_index`,
  a `notes`/`wav_status` column, WAV 44100/16/mono at path `wav/music/<FILE>/<FILE>-<N>.wav`;
  census by members unchanged (341 VOC / 135 WSA / 21 XMI / 19 ADL); **no concatenations in `wav/music/`**.
* **Index correspondence to the original** (which ADL track = which XMI subsong) the implementer
  **verifies against the oracle** — via `snd_playTrack` and the `_musicTrackMap` table in STATICRES;
  this is not a «guess by file name».
