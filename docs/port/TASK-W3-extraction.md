# Task W3 — extracting LoL code into its own project

**Assignee:** wave 2D (port). **Arbiter:** Mavis. **Repository:** `vaskes/lol`, branch `main`.

---

## 0. What changed in the statement — read first

The previous goal of wave 2D was: "build ScummVM so that it reads assets from `extracted/` and shows the first frame". This goal is achieved: `port/build/bin/lolport` works and produces a frame.

**But the project's goal is a port to UE 5.8, and the current result is useless for it.** The project contains the entire ScummVM framework. We will not drag ScummVM into Unreal: we are writing **our own project on code specific only to the LoL game**.

New goal of the wave:

> **Our own project (`lolcore/`), in which all the game code is pulled out of ScummVM, and the entire ScummVM framework is cut out. The game in this project launches and produces the same frame. Then this project is ported to UE 5.8.**

Extracting the game code is not "throw out the excess for size". Binary size is a side effect. The goal is **the absence of the framework in the project and in the linking**.

---

## 1. Facts — measured, no need to re-check, but also do not "estimate them yourself"

```
code specific to LoL:  19 files *_lol.* in src/engines/kyra/**   — 14 929 lines
connection of LoL code to the framework:  Common:: — 201 references,  Graphics:: — 7,  Audio:: — 2
current build: 684 .cpp (all of ScummVM), binary 62 545 904 B
    of which debug info DWARF ≈ 51.9 MB,  code+data ≈ 8.6 MB
engines actually included in the binary:  LoLEngine + KyraRpgEngine (the rest are cut out by ENABLE_*)
theme assets (gui-icons.dat 3.3 MB, translations.dat 3.7 MB, shaders.dat 657 KB) are NOT embedded in the binary
game data (extracted/, decomposed) are NOT embedded in the binary — read from disk at runtime
```

What follows from this (and this is no longer a subject of discussion):

- "All of ScummVM in the project" — yes, this is a fact: `port/src` = 29 MB of framework sources.
- But the game is **14 929 lines**. The rest is scaffolding that will be replaced in UE.
- The connection of the game to the framework is small and mostly goes through `Common::` (File, String, Stream, Timer, ConfigManager, EventManager, Archive, SeekableReadStream) — that is, through utilities, not through GUI/mixer/launcher.

---

## 2. Boundary: what we carry over, what we don't

| Layer | Decision | What exactly |
|---|---|---|
| LoL game code | **CARRY OVER** | `engines/kyra/**/*_lol.*` — 19 files, 14,929 lines |
| Kyra base actually used by LoL | **CARRY OVER file by file** | `kyra/engine/{engine,screen,timer,util}.*`, `kyra/resource/*`, `kyra/script/*`, `kyra/sequence/*`, `kyra/sound/*`, `kyra/text/*` — but other Kyra games' code (Kyra3–Kyra5) lives there too; drop the excess, decide per file with justification |
| Asset layer (decomposed) | **CARRY OVER, this is the valuable part** | `port/src/port/decomposed_archive.*`, `container_index.*`, `port/src/backend/{container_index,manifest_index}.h` — our own container format, our own index, our own manifest |
| ScummVM framework | **CUT OUT** | `gui/` (11 MB), `backends/`, `graphics/`, `audio/`, `image/`, `video/`, `sound/`, `common/` (except needed utilities) |
| Launcher / theme / options / settings | **CUT OUT** | ThemeManager, OptionsDialog, keymapper, ConfigManager, EventManager, MixerManager, SavegameManager |
| Codecs and drivers not needed by LoL | **CUT OUT** | `USE_BINK`, `USE_INDEO3`, `USE_CURL`, `USE_FREETYPE2`, `USE_ALSA`/MIDI/FMOPL, mpeg2 — LoL 1994 doesn't use them. Check and justify, don't just cut out |

**About `Common::` (201 references).** Part of this is our own utility that we write ourselves (`String`, `File`, `Stream`, `Timer`), part is stuff that gets replaced by UE classes in UE (events, config, file access). The decision is **per class**, with justification in the phase 3.0 report. There must be no blind copy-paste of the framework under new names: that's the same failure as now, just in a different folder.

---

## 3. Architecture: core + host

```
lolcore/                  ← our project
  game/                   ← extracted game code: logic, opcode interpreter, scenes,
                             resources, scripts, sequences, sound, text
  data/                   ← asset layer: decomposed archive, container index, manifest
  host/lol_host.h         ← ONLY the host interface: graphics, sound, input, time, FS, text
  platform/               ← our utilities (String/File/Stream/Timer), if needed
  tools/                  ← independence check
host/linux/               ← working host implementation on Linux (for verification, not for UE)
```

**The rule this is all about:** in `lolcore/` there is not a single `#include` from the ScummVM framework and not a single reference to `Common::`, `GUI::`, `Graphics::`, `Audio::`, `Image::`, `FS::`, `Events::`. The core knows only about the host interface.

The host is exactly what will later be implemented in UE 5.8:

| Host subsystem | How it will be in UE 5.8 |
|---|---|
| Graphics (320×200 frame) | offscreen render target + `UTexture2D` / `FTexture2DDynamic` |
| Sound and music (CD tracks) | `USoundWave`/AudioMixer, music — streaming |
| Input | `FInputAction` / `APlayerController` |
| Time | `FPlatformTime`, delta world |
| Files (extracted/, decomposed) | `IPlatformFile`, pak |
| Text and fonts | UE fonts or bitmap font |

**Host layer ceiling: ≤ 8 kLOC total** (interface + Linux implementation). This is a constraint against a "grown second ScummVM" inside `lolcore/`. If it doesn't fit — then the host boundary is drawn wrong, we discuss it rather than silently expanding it.

---

## 4. Phases and gates

The gate is checked by the arbiter (Mavis). Each phase is a separate commit to `origin/main`, rollback is a new commit, we don't rewrite history.

### Phase 3.0 — inventory (no code changes)

Document `docs/port/EXTRACTION.md`:

1. Per-file table: `ScummVM file → decision (port / replace / drop) → where in lolcore/ → rationale`.
2. Breakdown of all 201 references to `Common::`, grouped by purpose: what becomes our utility, what goes to the host, what we drop.
3. Map "ScummVM subsystem → equivalent in UE 5.8".

**Gate:** the document exists, every decision has a reason. Only the document is committed.

### Phase 3.1 — host interface

`lolcore/host/lol_host.h` + minimal Linux implementation in `host/linux/`.

**Gate:** it builds; the size of the host layer is calculated and reported.

### Phase 3.2 — extracting the game code

Porting into `lolcore/game/` and `lolcore/data/` with framework references replaced by the host. We **do not touch** the `port/` directory — it is the reference and oracle.

**Gate — the main one:** the frame matches the reference **byte-for-byte**.

The reference is captured before work begins, in the same way and with the same `--quit-frames=N`/`--key=` sequence as the reference binary:

```
lolport --path=<root with extracted/> --quit-frames=N --screenshot=<file.bmp>
```

Comparison is by file (sha256), not "by eye" and not "looks similar".

**Gate rule (11.11.2026, after independent re-verification by the arbiter).** The gate is two-sided: the frame
must both (a) match the reference byte-for-byte and (b) be **reproducible** — two runs
with the same N produce the same sha256.

The game executes its scripts by wall clock (`lolcore/game/script/script_tim.cpp`, loop
`TIMInterpreter::exec`: `cur.nextTime <= _host->getMillis()`), so the frame at a given N depends on
both N and the launch time. Measured: at N=4000 two consecutive runs of the **reference** give different
sha256 (`cbfefe22c8e167fe` and `1271e3763fe041a1`), and at N=1200 two runs of the port diverge
(`95da3195ddda4969` and `f57688e65079b445`). This means **reproducibility is not guaranteed at
any N** in real-clock mode — a "diff" at late N is not itself a port defect.

Hence the rule:

* **parity is checked ONLY in virtual-clock mode** — deterministic time on
  both sides; in real-clock mode, frame comparison is **diagnostics, not a gate**;
* virtual clock: value = (game tick number) × `_tickLength` (1000/60 ms), does not
  change within a tick; the tick comes from **the game's waits**, not from displayed frames; we do not touch
  game logic — port: `host/linux/lol_host_linux.cpp` (`LinuxHost::getMillis`),
  oracle: `port/src/port/system.cpp` (`PortOSystem::getMillis`);
* the `--virtual-clock` flag on both sides, by default the previous behavior (real clock).

Gate on virtual clock (measurement 11.11.2026, port `BUILD=` outside `build/`, 63 objects):

| N | reference sha256 | port sha256 (run A) | port sha256 (run B) | det | parity |
|---:|---|---|---|:---:|:---:|
| 600 | `23199d29040266bc` | `23199d29040266bc` | `23199d29040266bc` | SAME | SAME |
| 1200 | `295b821d897c3c0e` | `295b821d897c3c0e` | `295b821d897c3c0e` | SAME | SAME |
| 2000 | `28d152668c61210d` | `28d152668c61210d` | `28d152668c61210d` | SAME | SAME |
| 2500 | `295b821d897c3c0e` | `295b821d897c3c0e` | `295b821d897c3c0e` | SAME | SAME |
| 3000 | `295b821d897c3c0e` | `295b821d897c3c0e` | `295b821d897c3c0e` | SAME | SAME |
| 4000 | `376abf9c79ac6af8` | `415b8ac26cca4a4f` | `415b8ac26cca4a4f` | SAME | **DIFF** |

Determinism (the "b" half) holds on **all** measured N. Parity holds for
N ≤ 3000; at N = 4000 the port lags behind the reference by several animation frames (first divergence
— N = 3002, 67 bytes at N = 3060). Procedure and all numbers — `docs/port/FRAME-GATE.md`;
tool — `lolcore/tools/check_frame_reproducibility.py` (flag `--virtual-clock`);
build target — `make -f lolcore/Makefile frame-gate`.

### Phase 3.3 — independence gate

`lolcore/tools/check_independence.py`: scans `#include` and forbidden symbols (`Common::`, `GUI::`, `Graphics::`, `Audio::`, `Image::`, `FS::`, `Events::`) across `lolcore/` → exit 0 / exit 1. The script runs in the build.

**Gate:** on a clean tree, exit 0. **And test the tool itself:** temporarily inject a foreign include — the script must return exit 1 (show this in the report, then roll back).

### Phase 3.4 — framework removed

Final build: only `lolcore/` + host. There is not a single framework object file in the link.

**Gate:** the frame still matches byte-for-byte (on a stable prefix N — see the gate clarification
in phase 3.2) + in the report — the list of build object files, binary size, line counts by layer.

### Phase 3.5 — UE 5.8 map

`docs/port/UE5-MAP.md`: for each core subsystem — what exists in UE and which class/system replaces it. We do not write UE code at this step.

---

## 5. Prohibitions

- **Do not move the framework into `lolcore/` under new names.** A renamed copy-paste of ScummVM = phase failure, even if the frame matches.
- Do not touch the RE wave (`overlay-symbols/`, `ail-json/`, branch `re`) or the game session trees.
- Do not break or delete `port/` — it is the oracle for frame comparison.
- Do not rewrite history; rolling back a step is a new commit.
- New external dependencies — only with my approval.
- GPLv3 attribution is preserved; in files taken from ScummVM, there is a header with the source.
- Binary size is not a criterion. The criterion is the absence of the framework. An incidental reduction to ~9 MB is nice, but by itself proves nothing.

---

## 6. Report — for each phase

- what was done (files, lines);
- numbers: lines by layer, binary size, host layer size;
- verification commands and their actual output;
- gate result: passed / failed, and if failed — which one exactly and what was done;
- list of commits;
- 1–2 frames as confirmation.

Report with facts, without "it worked / it didn't work". If the gate is not passed — write which one exactly, and continue working rather than stopping with a question.

---

## 7. What counts as success for the wave

1. `lolcore/` exists, and it contains no ScummVM framework (gate 3.3 is green and verified by mutation).
2. The game on this core launches and produces a frame matching the reference byte-for-byte.
3. `docs/port/EXTRACTION.md` and `docs/port/UE5-MAP.md` exist and answer the question "what do we port to UE and what replaces it".
4. The `port/` directory is intact and works as before.
