# EXTRACTION — our own project on the LoL-specific code

Task: `docs/port/TASK-W3-extraction.md` (commit `65e5f4c0`).
Phase 3.0 — inventory. **This document changes no code.**

Everything below was measured, not estimated. The measuring tools are in `tools/`
(`port_reach.py` — symbol-closure over the already-built objects of `port/`).

---

## 0. The reference frame (captured before any work)

The gate for phase 3.2/3.4 is a byte-for-byte comparison against the frame the
current `lolport` produces. The reference was taken **before** any change, from the
binary built by commit `65a4f7e7`:

```
cd port && ./build/bin/lolport --path=/workspace/lol --lang=en \
    --screenshot=/workspace/lol-ref/ref_f600.bmp --quit-frames=600
```

| property | value |
|---|---|
| sha256 | `23199d29040266bc052e5bda98132b7b9a863da0032f3b9f78bcf7d5c7eb82f7` |
| size | 192 054 B (320×200, 24-bit BMP) |
| distinct colours | 112 |
| determinism | 3/3 runs byte-identical (`ref_run1`, `ref_run2` = same sha256) |
| second checkpoint | `--quit-frames=1200` → `f57688e65079b445200aa01ffb54d17bb15a257ec53aa864ea9c1ce9d38c50af` |

`--quit-frames=600` and `--key=` sequence are fixed for the whole wave: no `--key=`
is passed by default (the reference run with `--key=32` produces the *same* sha256 as
without, so the key path is not exercised by the frame gate; the frame gate therefore
uses the plain `--quit-frames=600` invocation above).

Reference frames live in `/workspace/lol-ref/` (outside the repo — they are build
artifacts, not sources).

---

## 1. What the code actually is

Measured on `port/src/` (the tree as built by the current `lolport`):

```
684 .cpp, 1396 .cpp+.h
src/common      305 files  35 346 lines
src/gui          91 files   9 489 lines   11 MB (with the theme assets)
src/graphics    119 files  11 866 lines
src/audio       284 files  26 634 lines
src/image        93 files   8 267 lines
src/video        33 files   6 148 lines
src/backends    177 files   7 532 lines
src/base          9 files     469 lines
src/engines     215 files  22 964 lines   <- the Kyra engine + base/ + detection
```

### 1.1 The LoL-specific code

`src/engines/kyra/**` contains **196 files, 140 366 lines**. Split:

| set | files | lines |
|---|---:|---:|
| LoL-specific (`*_lol.*`) | 15 | **14 929** |
| `engine/lol.{cpp,h}` (the engine class itself) | 2 | 5 974 |
| Kyra base shared with other Kyra games | 179 | 119 447 |

The task statement quotes "19 files `*_lol.*`". Measured: **15** files match `*_lol.*`
(plus `engine/lol.cpp` + `engine/lol.h` = 17 files containing "lol" in the name).
The **14 929 lines** figure is confirmed exactly. The file count in the task text is
the one number that does not reproduce — 15, not 19 — and the inventory below is
built on the measured 15. The `*_lol.*` files and their line counts:

| file | lines | framework refs |
|---|---:|---:|
| `engine/items_lol.cpp` | 593 | 0 |
| `engine/scene_lol.cpp` | 1 582 | 13 |
| `engine/sprites_lol.cpp` | 1 559 | 0 |
| `engine/timer_lol.cpp` | 205 | 1 |
| `graphics/screen_lol.cpp` | 904 | 1 |
| `graphics/screen_lol.h` | 105 | 0 |
| `gui/gui_lol.cpp` | 2 949 | 62 |
| `gui/gui_lol.h` | 180 | 6 |
| `gui/saveload_lol.cpp` | 586 | 14 |
| `resource/staticres_lol.cpp` | 907 | 22 |
| `script/script_lol.cpp` | 3 053 | 14 |
| `sequence/sequences_lol.cpp` | 1 572 | 46 |
| `sound/sound_lol.cpp` | 302 | 18 |
| `text/text_lol.cpp` | 363 | 13 |
| `text/text_lol.h` | 69 | 0 |
| **total** | **14 929** | **210** |

The task's "19 files" counts `*_lol.*`; the repository has 15 such files. The
`14 929` line figure matches the 15 files exactly, so the line number is the load-bearing
one and the file count in the task text is a miscount. Noted, not treated as a blocker.

### 1.2 The coupling to the framework

Measured on the 15 `*_lol.*` files — **201 `Common::`, 7 `Graphics::`, 2 `Audio::`**,
exactly the figures in the task. Plus `engine/lol.{cpp,h}` (115 + 19 refs) and the Kyra
base the engine inherits from, which brings the total for the carried set to:

| namespace | refs in the 61 carried files |
|---|---:|
| `Common::` | 1 339 |
| `Audio::` | 51 |
| `Graphics::` | 38 |
| `GUI::` | 9 |
| **total** | **1 437** |

42 distinct `Common::` symbols account for the 201 references in the LoL files
(plus 7 `Graphics::Surface` and 2 `Audio::Mixer`).

---

## 2. Dependency closure — what is really needed

`tools/port_reach.py` walks the link graph of the 683 built objects, starting from the
13 `*_lol.o` objects, following undefined symbols to their definers.

```
closure from the LoL objects: 301 objects
  kyra engine objects reached: 97
  framework objects reached:   204
    src/audio       41      src/common    53
    src/backends    10      src/graphics  42
    src/base         2      src/gui       31
    src/engines      7      src/image     15
    src/port         2      src/video      1
```

The 204 framework objects are reached for one of three reasons, and only the first
is a real dependency of the game:

1. **Real** — the game calls into it (`Common::String`, `Common::SeekableReadStream`,
   `Common::Path`, `Common::Archive`, `Common::Error`, `Audio::Mixer`,
   `Graphics::Surface`, `Common::Keymap`, `Common::Event`, `Common::ConfigManager`).
2. **Plugin registration** — `engines/kyra/metaengine.o` references every Kyra engine
   constructor, which is why `kyra_lok.o`, `kyra_mr.o`, `kyra_hof.o` are in the closure.
   LoL never calls them. **Cut.**
3. **Vtable collateral** — `resource/staticres.o` and `graphics/screen.o` contain
   inline template instances and vtables for *other* games' classes
   (`Common::Functor1Mem<Kyra::Button*, int, Kyra::GUI_LoK>`,
   `vtable for Kyra::ChineseOneByteFontHOF`). Those drag in
   `gui/gui_lok.o`, `gui/gui_mr.o`, `gui/gui_hof.o`, `gui/gui_v2.o`,
   `graphics/screen_lok.o`, `screen_mr.o`, `screen_hof.o`, `engine/items_{lok,mr,hof,v2}.o`,
   `scene_{lok,mr,hof,v2}.o`, `timer_{lok,mr,hof}.o`, `text_{lok,mr,hof}.o`,
   `sound_{lok,digital_mr,amiga_lok,mac_lok,pc98_lok,pc98_v2,towns_lok}.o`,
   `sequence/seqplayer_lok.o`, `script/{lok,mr,hof,v2}.o` — 50 objects.
   **Cut**, by splitting the shared tables so the LoL-only ones stay.

Cutting (2) and (3) is what makes the extraction tractable: the 97 reached Kyra
objects shrink to **the 26 files of the carried set below**.

---

## 3. Per-file decision table

Legend: **KEEP** = carry into `lolcore/game/` with framework calls replaced;
**REPLACE** = the file's job is done by our own code in `lolcore/platform/` or
`lolcore/host/`; **CUT** = not carried, with the reason.

### 3.1 The LoL-specific code — KEEP (15 files, 14 929 lines)

| ScummVM file | decision | → in `lolcore/` | why |
|---|---|---|---|
| `kyra/engine/items_lol.cpp` | KEEP | `game/engine/items_lol.cpp` | LoL item definitions only; 0 framework refs — pure game data/logic. |
| `kyra/engine/scene_lol.cpp` | KEEP | `game/engine/scene_lol.cpp` | LoL scene/room logic. `Common::String`/`Path`/`SeekableReadStream` (13 refs) → platform + host. |
| `kyra/engine/sprites_lol.cpp` | KEEP | `game/engine/sprites_lol.cpp` | LoL sprite tables; 0 framework refs. |
| `kyra/engine/timer_lol.cpp` | KEEP | `game/engine/timer_lol.cpp` | LoL timer callbacks; 1 `Common::Functor1Mem` → platform `Functor`. |
| `kyra/graphics/screen_lol.cpp/.h` | KEEP | `game/graphics/screen_lol.cpp/.h` | LoL screen: palette handling, overlays. `_system->` graphics calls → host graphics interface. |
| `kyra/gui/gui_lol.cpp/.h` | KEEP | `game/gui/gui_lol.cpp/.h` | LoL in-game GUI (menus, options, save-name entry). 62 refs: `Common::Event`/`Keymap`/`KeyState` → host input; `Common::Language` → platform enum; `Graphics::Surface` → host surface. |
| `kyra/gui/saveload_lol.cpp` | KEEP | `game/gui/saveload_lol.cpp` | LoL savegame slots. `Common::InSaveFile`/`OutSaveFile` → host filesystem. |
| `kyra/resource/staticres_lol.cpp` | KEEP | `game/resource/staticres_lol.cpp` | LoL static resources (shapes, palettes, strings). |
| `kyra/script/script_lol.cpp` | KEEP | `game/script/script_lol.cpp` | The LoL opcode interpreter — the heart of the game. 14 refs → platform. |
| `kyra/sequence/sequences_lol.cpp` | KEEP | `game/sequence/sequences_lol.cpp` | LoL cutscenes/sequences. 46 refs, mostly `Common::String::format` → platform string. |
| `kyra/sound/sound_lol.cpp` | KEEP | `game/sound/sound_lol.cpp` | LoL sound slots/talk files. `Audio::Mixer` (2) → host audio. |
| `kyra/text/text_lol.cpp/.h` | KEEP | `game/text/text_lol.cpp/.h` | LoL text display. |
| `kyra/engine/lol.cpp/.h` | KEEP | `game/engine/lol.cpp/.h` | The engine class: init, game loop, opcode table, save/load. 134 refs, the largest single coupling in the project — this is the file that forces the host interface to be right. |

### 3.2 The Kyra base LoL inherits from — KEEP, split where it carries other games

The inheritance chain, measured from the headers:

```
LoLEngine → KyraRpgEngine → KyraEngine_v1 → Engine (ScummVM base)
Screen_LoL → Screen_v2 → Screen
GUI_LoL    → GUI_v1 → GUI
TextDisplayer_LoL → TextDisplayer_rpg → TextDisplayer
```

| ScummVM file | decision | → in `lolcore/` | why |
|---|---|---|---|
| `kyra/kyra_v1.h`, `kyra/engine/kyra_v1.cpp` | KEEP | `game/engine/kyra_v1.cpp/.h` | `KyraEngine_v1`: the game loop, timers, the `Engine` base replacement. 73+40 refs. `Engine` (ScummVM) → our own `Game` base in `lolcore/game/game.h`. |
| `kyra/engine/kyra_rpg.cpp/.h` | KEEP | `game/engine/kyra_rpg.cpp/.h` | `KyraRpgEngine`: RPG rules LoL inherits. 43+21 refs. |
| `kyra/engine/util.cpp/.h` | KEEP | `game/engine/util.cpp/.h` | path/string utilities used by the engine. 40+15 refs. |
| `kyra/engine/timer.cpp/.h` | KEEP | `game/engine/timer.cpp/.h` | `TimerManager`: the game clock. 17+6 refs → host time. |
| `kyra/engine/sprites.cpp/.h` | KEEP | `game/engine/sprites.cpp/.h` | `SpriteManager`: shape cache. 1 ref. |
| `kyra/graphics/screen.cpp/.h` | KEEP (split) | `game/graphics/screen.cpp/.h` | `Screen`: the 320×200 CLUT8 page manager. 106+28 refs, almost all `_system->` graphics calls → host graphics. **Split required:** the `Font`/`DOSFont`/`AMIGAFont`/`SJISFont`/`ChineseFont` classes for HoF/MR/LoK are cut; `ChineseOneByteFontLoL`/`ChineseTwoByteFontLoL` stay. |
| `kyra/graphics/screen_v2.cpp/.h` | KEEP | `game/graphics/screen_v2.cpp/.h` | `Screen_v2` between `Screen` and `Screen_LoL`. 0 framework refs — clean carry. |
| `kyra/graphics/wsamovie.cpp/.h` | KEEP | `game/graphics/wsamovie.cpp/.h` | WSA movie playback (the intro). 1 ref. |
| `kyra/graphics/vqa.cpp/.h` | KEEP | `game/graphics/vqa.cpp/.h` | VQA video decode. 26+16 refs → host/platform. |
| `kyra/graphics/animator_tim.cpp` | KEEP | `game/graphics/animator_tim.cpp` | `TimAnimator`. 0 refs — clean carry. |
| `kyra/gui/gui.cpp/.h` | KEEP | `game/gui/gui.cpp/.h` | `GUI` base: button list, save-slot list. 25+8 refs. |
| `kyra/gui/gui_v1.cpp/.h` | KEEP | `game/gui/gui_v1.cpp/.h` | `GUI_v1`: widget list, mouse handling. 40+7 refs → host input. |
| `kyra/gui/gui_rpg.cpp` | KEEP | `game/gui/gui_rpg.cpp` | `GUI_rpg`: RPG-specific widgets. 2 refs. |
| `kyra/gui/saveload.cpp` (+ `gui/saveload.h` in `src/gui/`) | KEEP | `game/gui/saveload.cpp/.h` | `SaveLoadManager`. 23 refs. `Common::OutSaveFile` → host filesystem. |
| `kyra/gui/debugger.cpp/.h` | KEEP (trim) | `game/gui/debugger.cpp/.h` | `Debugger` base + `Debugger_LoL`. 12+1 refs. The ScummVM `GUI::Debugger` base is **REPLACED** by our own 20-line console in `lolcore/game/debugger.h`. |
| `kyra/resource/resource.cpp/.h` | KEEP | `game/resource/resource.cpp/.h` | `Resource`: the asset facade the engine talks to. 97+71 refs. **This is where the asset layer is re-plumbed** (§3.4). |
| `kyra/resource/resource_intern.cpp/.h` | KEEP (trim) | `game/resource/resource_intern.cpp/.h` | The PAK/loader implementations. 108+71 refs. `ResLoaderPak` (PAK byte-stream parser) is **CUT** — the decomposed tree has no container files; `ResLoaderTlk` stays (talk files are whole-file containers). `ResLoaderInsMalcolm` (Kyra3) **CUT**. `StuffItLoader` (Mac) **CUT**. |
| `kyra/resource/staticres.cpp` | KEEP (split) | `game/resource/staticres.cpp` | `StaticResource`: the static-resource table walker. 86 refs. **Split required:** the `initStaticResource()` bodies for LoK/HoF/MR and their static tables are **CUT**; only the generic table-walking machinery and the LoL branch stay. |
| `kyra/resource/staticres_rpg.cpp` | KEEP | `game/resource/staticres_rpg.cpp` | RPG static init. 1 ref. |
| `kyra/script/script.cpp/.h` | KEEP | `game/script/script.cpp/.h` | `Script` base + `IFFParser` use. 9+7 refs. `Common::IFFParser` (124-line framework file) → our own 30-line IFF walker in `lolcore/game/script/iff.h`. |
| `kyra/script/script_v1.cpp` | KEEP | `game/script/script_v1.cpp` | `Script_v1`. 0 refs — clean carry. |
| `kyra/script/script_tim.cpp/.h` | KEEP | `game/script/script_tim.cpp/.h` | TIM format — the animation format used by the intro. 19+5 refs. |
| `kyra/sound/sound.cpp/.h` | KEEP | `game/sound/sound.cpp/.h` | `Sound` base + `MixedSoundDriver`. 33+18 refs → host audio. |
| `kyra/text/text.cpp/.h` | KEEP | `game/text/text.cpp/.h` | `TextDisplayer` base. 25+2 refs → host text. |
| `kyra/text/text_rpg.cpp/.h` | KEEP | `game/text/text_rpg.cpp/.h` | `TextDisplayer_rpg`. 27+2 refs. |

Carried set: **61 files, 44 291 lines**. This is the *whole* of what `lolcore/game/`
will contain before the framework calls in it are replaced.

### 3.3 The framework — CUT or REPLACE

| ScummVM file / area | decision | → in `lolcore/` | why |
|---|---|---|---|
| `common/str.{h,cpp}` (929 lines), `common/ustr.*`, `common/str-base.*`, `common/str-enc.*` | REPLACE | `platform/lol_string.{h,cpp}` | `Common::String` is 58 of the 201 LoL references. Its API surface used by the game: `c_str`, `size`, `empty`, `format`, `contains`, `equalsIgnoreCase`, `hasSuffix`, `toUppercase`, `toLowercase`, `find`, `substr`, `erase`, `append`. We write **our own** string over `std::string` — not a copy of ScummVM's. |
| `common/stream.{h,cpp}` (614), `common/substream.h`, `common/concatstream.*` | REPLACE | `platform/lol_stream.{h,cpp}` | `SeekableReadStream` is the asset byte interface. The game needs: `readByte`, `readSByte`, `readUint16LE/BE`, `readSint16LE/BE`, `readUint32LE/BE`, `readSint32LE/BE`, `read`, `seek`, `pos`, `size`, `eos`, `skip`. Our own interface over a byte buffer. |
| `common/path.{h,cpp}` (1 301) | REPLACE | `platform/lol_path.{h,cpp}` | `Common::Path` — 100 refs in the carried set. The game needs only a *path string* (asset names are flat, `A/B.C` style) plus `toString`, `appendInPlace`, `joinInPlace`, `getParent`, `baseName`, `equalsIgnoreCase`. Our own class over `std::string`. |
| `common/array.h`, `common/list.h`, `common/hashmap.h` | REPLACE | `platform/lol_array.h` (`std::vector`/`std::list`/`std::unordered_map`) | `Common::Array` is a hand-rolled vector; the C++ standard library already is one. Used API: `push_back`, `size`, `begin`, `end`, `clear`, `reserve`, `erase`, `back`, `front`, `pop_back`, `empty`. **We use `std::` directly** — no wrapper class needed. |
| `common/error.{h,cpp}` (106) | REPLACE | `platform/lol_error.h` | `Common::Error` = a code + a message. Our own 30-line type. |
| `common/language.{h,cpp}` | REPLACE | `platform/lol_language.h` | `Common::Language` enum + `getLanguageCode`/`parseLanguage`. 27+ refs. Our own enum with the 5 languages LoL ships (en/fre/ger/jpn/zhtw). |
| `common/random.{h,cpp}` | REPLACE | `platform/lol_random.h` | `getRandomNumber` — used 11× in the game. Our own PRNG (xorshift), seeded explicitly. |
| `common/util.h` (`strlcpy`, `strnlen`, `find_if`, `sort`, `move`, `fill`) | REPLACE | `platform/lol_util.h` | Small free functions; `strlcpy`/`strnlen` are POSIX — `lol::` versions keep the exact truncation semantics. |
| `common/rect.h`, `common/point.h` | REPLACE | `platform/lol_rect.h` | `Common::Rect`/`Point` — plain geometry. |
| `common/ptr.h` (`SharedPtr`, `ScopedPtr`, `Functor*`, `BasePtrTracker`) | REPLACE | `platform/lol_ptr.h` | The `Functor0/1/2Mem` family (4 refs) and `SharedPtr` — `std::function` and `std::shared_ptr`/`std::unique_ptr` cover them. The `BasePtrTracker` machinery is ScummVM's intrusive-refcount scheme and is **not** carried. |
| `common/events.h`, `common/keymap.h` | REPLACE | `host/lol_host.h` (input) | `Common::Event`/`KeyState`/`Keymap`/`Action` — the input layer. 16 `KeyState` + 8 `Event` + 12 `Keymap` refs. Becomes the host input interface. |
| `common/config-manager.{h,cpp}` | REPLACE | `host/lol_host.h` (settings) | `ConfMan` — 60+ calls. The game reads language, volumes, render mode, walk speed, a handful of flags. Becomes a host settings interface; no persisted config file, no domain machinery. |
| `common/searchman.*`, `common/fs.*`, `common/file.*` | REPLACE | `lolcore/data/` + host FS | `SearchMan`/`FSNode`/`FSDirectory` exist to search a game directory. Our asset layer addresses the decomposed tree by (layer, container, member) — no directory search. |
| `common/archive.{h,cpp}` | REPLACE | `lolcore/data/lol_archive.h` | `Common::Archive`/`ArchiveMemberPtr`/`ArchiveMemberList` — the asset interface. 42+31+17 refs. Our own archive interface over the decomposed tree. |
| `common/formats/iff_container.cpp` (124) | REPLACE | `game/script/iff.h` | IFF chunk walking for the script loader. Our own 30-line reader. |
| `common/debug.cpp` (`error()`, `warning()`) | REPLACE | `platform/lol_log.h` | The game's `error()`/`warning()` calls → our own logging. |
| `common/ustr.*`, `common/encodings/*`, `common/punycode.cpp`, `common/unicode-bidi.cpp`, `common/md5.cpp`, `common/hashmap.cpp` | CUT | — | Unicode/encoding/md5 machinery; LoL's DOS text is 8-bit CP437/CP850. The one thing needed is the code-page conversion for text output → `host/lol_host.h` (text). |
| `common/memory.{h,cpp}`, `common/memorypool.cpp`, `common/mutex.cpp`, `common/random.cpp` | CUT / REPLACE | `platform/lol_memory.h` | `Common::MemoryReadStream` → our own stream; `MemoryPool`/`Mutex` → not needed (single-threaded host). |
| `common/compression/*` (16 files), `common/zip-set.cpp`, `common/macresman.cpp` | CUT | — | Installer/archive compression for other platforms and games. The decomposed tree is already uncompressed on disk. |
| `common/formats/{ini-file,markdown,po_parser,winexe*,xmlparser}.cpp` | CUT | — | Launcher/config formats, PE/NE executables. Not game data. |
| `common/textconsole.cpp`, `common/text-to-speech.cpp` | CUT | — | Console debug UI, TTS. |
| `common/platform.cpp`, `common/rendermode.cpp`, `common/rotationmode.cpp`, `common/savestate.cpp` | CUT / REPLACE | `platform/lol_platform.h` | `Common::kPlatformDOS` (12 refs) etc. are compile-time platform selectors. LoL is DOS-only: the selectors collapse to one platform constant. `Common::RenderMode` → host setting. |
| `graphics/surface.{h,cpp}` (689), `graphics/pixelformat.{h,cpp}` (483) | REPLACE | `host/lol_host.h` (graphics) | `Graphics::Surface` — 7 refs in the LoL files, 38 in the carried set. It is the framebuffer/screenshot type. Becomes the host's 320×200 CLUT8 surface. |
| `graphics/{blit,cursorman,font,fontman,fontman,macgui/*,managed_surface,nine_patch,palette,primitives,renderer,sjis,thumbnail,transform_tools,VectorRenderer*,yuv_to_rgb}.cpp` | CUT | — | Blit pipelines, the macgui theme toolkit, vector renderer, thumbnails. LoL draws into a CLUT8 page directly. |
| `audio/*` (284 files, 26 634 lines) | CUT / REPLACE | `host/lol_host.h` (audio) | The whole ScummVM audio stack: mixer, soft synths (MT32, OPL, PC98, Towns), mods, MIDI drivers, decoders. LoL needs: play a decoded buffer at a volume, stop it, ask if it is still playing. `Audio::Mixer` (16 refs) → host audio; `Audio::SeekableAudioStream` (8 refs) → host audio stream. |
| `image/*` (93 files) | CUT | — | PNG/JPEG/BMP/GIF decoders, Cinepak/indeo3 video codecs, dithering. LoL's images are its own CLUT8 formats (`*.SHP`, `*.CMP`) decoded by the game itself. |
| `video/video_decoder.cpp` | CUT | — | The video framework; the game uses WSA/VQA directly. |
| `gui/*` (91 files, 9 489 lines, 11 MB) | CUT | — | The ScummVM GUI: launcher, options dialog, theme engine, widgets, saveload dialog. The launcher/options/settings are explicitly cut by the task. The *game*'s own GUI is Kyra code (§3.2), not this. |
| `backends/*` (177 files) | CUT / REPLACE | `host/linux/` + `host/lol_host.h` | The backends are the platform implementations: keymapper, savefile, graphics manager, MIDI, FS. Their roles → the host interface + its Linux implementation. `backends/keymapper/*` (the `Common::Action`/`Common::Keymap` machinery) → host input. |
| `base/*` (9 files) | CUT | — | `base/main.cpp` bootstrap, plugin registry, `base/plugins.h`. The port's own `main.cpp` replaces it; the plugin registry is what dragged in every other Kyra engine (§2, reason 2). |
| `engines/engine.{h,cpp}` (817), `engines/game.{h,cpp}`, `engines/dialogs.cpp`, `engines/achievements.cpp`, `engines/savestate.cpp`, `engines/metaengine.cpp`, `engines/advancedDetector.cpp` | REPLACE / CUT | `lolcore/game/game.h` + `lolcore/host/` | `Engine` is the base class `KyraEngine_v1` inherits: run loop, feature flags, save-state plumbing, dialogs, debugger. We write our own ~150-line `Game` base in `lolcore/game/game.h` — it is the game, not the framework. `metaengine`/`advancedDetector`/detection tables: the launcher is cut, the game is started directly. `dialogs.cpp`/`achievements.cpp`: cut. |
| `engines/kyra/detection.{h,cpp}`, `detection_tables.h` (2 250 lines) | CUT | — | Engine auto-detection — the launcher scans a directory for a matching game. We start the game explicitly. |
| `engines/kyra/metaengine.cpp` | CUT | — | Plugin registration; the reason 4 other Kyra engines are in the closure. |
| `math/*` (51 files) | CUT | — | Fixed-point math. The Kyra engine uses its own integer math, not ScummVM's `Common::` fixed-point. |

### 3.4 The asset layer — KEEP (this is the valuable part)

The task calls the asset layer "the valuable part". It is ours already — written in
wave 2D, not ScummVM's. It moves as-is, with `Common::Archive`/`Common::Path`/
`Common::String` replaced by our own types.

| ScummVM file | decision | → in `lolcore/` | why |
|---|---|---|---|
| `port/decomposed_archive.{h,cpp}` | KEEP | `data/decomposed_archive.{h,cpp}` | The archive of one logical container over the decomposed tree; `DecomposedContainerArchive` is the namespace over all containers. Re-parented from `Common::Archive` onto our `lol::Archive`. |
| `port/container_index.{h,cpp}` | KEEP | `data/container_index.{h,cpp}` | The (layer, container, member) → file index. Our own; no framework dependency. |
| `backend/container_index.h` (350 KB) | KEEP | `data/container_index_data.h` | The generated index data. |
| `backend/container_index.json` (542 KB) | CUT | — | The JSON the index is generated *from*; a build input, not runtime data. |
| `backend/manifest_index.h` (231 KB) | KEEP | `data/manifest_index_data.h` | The manifest index (member → sha256). |
| `port/engine_data.{h,cpp}` | KEEP | `data/engine_data.{h,cpp}` | The `KYRA.DAT` engine-data lookup. |
| `port/filesystem.{h,cpp}`, `port/sound.{h,cpp}`, `port/screen.{h,cpp}`, `port/system.{h,cpp}`, `port/main.cpp` | REPLACE | `host/linux/` | These are the *port's* Linux backend — the headless framebuffer, the null mixer, the event source, the CLI. Their role in the new project is exactly the "host" role, so they become `host/linux/` (the working implementation) rather than game code. `port/` itself is **not touched** — it stays the oracle. |

### 3.5 Codecs and drivers — CUT (each with its reason)

The task asks for justification per codec rather than a blanket cut.

| codec / driver | decision | why |
|---|---|---|
| `USE_BINK` (`image/codecs/indeo3.cpp`, `smc.cpp`) | CUT | LoL 1994 CD has no Bink or Indeo video; the intro is WSA/VQA. Measured: no reference from any LoL file. |
| `USE_INDEO3` | CUT | same. |
| `USE_CURL` | CUT | networking; the game is offline. `common/` net code unreferenced from the game. |
| `USE_FREETYPE2` (`graphics/fonts/ttf.cpp`) | CUT | LoL ships bitmap fonts in its own `*.SHF`/DOS font files, decoded by `Screen::DOSFont`. No TTF in the game tree. |
| `USE_ALSA` / MIDI / FMOPL (`audio/mididrv*`, `audio/softsynth/opl/*`, `audio/fmopl.cpp`, `audio/mpu401.cpp`, `audio/mt32gm.cpp`) | CUT | LoL CD audio is PCM/ADL; the music tracks are the game's own. `sound_lol.cpp` only needs "play this buffer at this volume". |
| `mpeg2` (`video/`) | CUT | no MPEG video in the game tree. |
| `USE_PNG/JPEG/GIF` | CUT | LoL's images are CLUT8 `*.SHP`/`*.CMP`, decoded by the game. No PNG/JPEG/GIF member in the container index. |
| `USE_VORBIS/FLAC/MAD` | CUT | no compressed audio member in the tree. |
| `USE_ZLIB` | CUT | the decomposed tree is uncompressed on disk. |
| `USE_TRANSLATION` (`common/translation.cpp`) | CUT | the launcher theme's translation manager; the game has its own `*.TXT` string tables. |
| `USE_NULL_DRIVER` | REPLACE | becomes the Linux host's audio/video null backends. |
| ADPCM/PCM decoders (`audio/decoders/{adpcm,raw,g711}.cpp`) | CUT | LoL's own sound code handles its ADL/ADPCM format. |

---

## 4. The 201 `Common::` references, grouped by purpose

**42 distinct symbols** carry the 201 `Common::` references (plus 7 `Graphics::` and
2 `Audio::`, 210 references total). Grouped by *what we do with them*, not by name.
The subtotals are checked: 118 + 19 + 40 + 24 = **201**.

### 4.1 → our own platform utility (`lolcore/platform/`) — 118 refs, 22 symbols

| symbol | refs | what it is | our replacement |
|---|---:|---|---|
| `Common::String` | 58 | ScummVM's string class | `lol::String` over `std::string` |
| `Common::strlcpy` | 17 | bounded copy | `lol::strlcpy` |
| `Common::SeekableReadStream` | 7 | byte stream | `lol::ReadStream` |
| `Common::strnlen` | 7 | bounded length | `lol::strnlen` |
| `Common::Path` | 6 | path value | `lol::Path` over `std::string` |
| `Common::Array` | 3 | vector | `std::vector` |
| `Common::kNoError` | 3 | error code | `lol::Error` |
| `Common::Error` | 2 | error result | `lol::Error` |
| `Common::Functor1Mem` | 2 | callback | `std::function` |
| `Common::sprintf_s` | 1 | sprintf | `lol::sprintf_s` |
| `Common::move` | 1 | move | `std::move` |
| `Common::sort` | 1 | sort | `std::sort` |
| `Common::Greater` | 1 | comparator | `std::greater` |
| `Common::find` | 1 | search | `std::find` |
| `Common::Point` | 1 | 2D point | `lol::Point` |
| `Common::List` | 1 | list | `std::list` |
| `Common::InSaveFile` | 1 | save file | host filesystem |
| `Common::SeekableReadStreamEndianWrapper` | 1 | endian wrapper | `lol::ReadStream` (endianness as a parameter) |
| `Common::OutSaveFile` | 1 | save file | host filesystem |
| `Common::kUnknownError` | 1 | error code | `lol::Error` |
| `Common::Functor2Mem` | 1 | callback | `std::function` |
| `Common::Functor0Mem` | 1 | callback | `std::function` |

### 4.2 → the host interface (`lolcore/host/lol_host.h`) — 19 refs, 11 symbols

| symbol | refs | host subsystem |
|---|---:|---|
| `Common::KEYCODE_ESCAPE` | 7 | input — key codes |
| `Common::KEYCODE_RETURN` | 2 | input — key codes |
| `Common::EVENT_KEYDOWN` | 2 | input — event queue |
| `Common::KEYCODE_SPACE` | 1 | input — key codes |
| `Common::KEYCODE_SLASH` | 1 | input — key codes |
| `Common::KEYCODE_BACKSPACE` | 1 | input — key codes |
| `Common::Event` | 1 | input — event |
| `Common::EVENT_LBUTTONDOWN` | 1 | input — event queue |
| `Common::EVENT_RBUTTONDOWN` | 1 | input — event queue |
| `Common::KeyCode` | 1 | input — key code type |
| `Common::Keymap` | 1 | input — key bindings |

The two non-`Common::` namespaces go to the host as well:
`Graphics::Surface` (7 refs) → **host graphics**; `Audio::Mixer` (2 refs) → **host audio**.

### 4.3 → language enum, kept as our own — 40 refs, 4 symbols

| symbol | refs | what it is | our replacement |
|---|---:|---|---|
| `Common::Language` | 27 | the language enum | `lol::Language` (en/fre/ger/jpn/zhtw) |
| `Common::JA_JPN` | 9 | Japanese | `lol::Language::kJapanese` |
| `Common::ZH_TWN` | 3 | Traditional Chinese | `lol::Language::kChineseTraditional` |
| `Common::RU_RUS` | 1 | Russian | `lol::Language::kRussian` |

### 4.4 → platform selectors that collapse — 24 refs, 3 symbols

| symbol | refs | what it is | our replacement |
|---|---:|---|---|
| `Common::kPlatformPC98` | 15 | platform selector | collapsed: LoL is DOS-only |
| `Common::kPlatformDOS` | 6 | platform selector | collapsed |
| `Common::kPlatformFMTowns` | 3 | platform selector | collapsed |

LoL shipped as a DOS CD title and a Mac title; every one of these 24 references is a
branch that is dead on DOS. They collapse to one constant.

### 4.5 → dropped entirely

**Nothing.** All 201 `Common::` references land in one of the four groups above.
That is the point of the grouping: every reference has a named destination, and
none of them requires the framework to survive.

---

## 5. Subsystem map: ScummVM → UE 5.8

| ScummVM subsystem | files | in `lolcore/` | in UE 5.8 |
|---|---:|---|---|
| `graphics/surface` (`Graphics::Surface`) | 689 | host graphics | `UTexture2D` / `FTexture2DDynamic`, 320×200 `PF_B8G8R8A8` |
| `graphics/pixelformat` | 483 | host graphics | `EPixelFormat` |
| `backends/graphics` (`GraphicsManager`, `copyRectToScreen`, `updateScreen`) | ~10 | host graphics | offscreen render target + `UKismetRenderingLibrary::DrawMaterialToRenderTarget` |
| `backends/keymapper` (`Common::Keymap`, `Common::Action`, `Common::KeyState`) | ~7 | host input | `FInputAction` / `APlayerController` |
| `common/events` (`Common::Event`, event manager) | ~8 | host input | `APlayerController` input events |
| `common/config-manager` (`ConfMan`) | ~4 | host settings | `UDeveloperSettings` / `GameUserSettings` |
| `audio/mixer` (`Audio::Mixer`, `Audio::SoundHandle`) | ~6 | host audio | `USoundWave` + `UAudioComponent` |
| `audio/decoders`, `audio/softsynth` | 284 | host audio | `USoundWave` (decode at import), `USoundWave` streaming for music |
| `common/fs`, `common/file`, `common/searchman` | ~10 | host filesystem | `IPlatformFile` / `FPakFile` |
| `common/archive` (`Common::Archive`) | ~2 | `lolcore/data/` | `IFileHandle` over the decomposed tree, or a UE pak |
| `common/str`, `common/path`, `common/stream` | ~10 | `lolcore/platform/` | `FString`, `FPaths`, `TArrayView` — our own thin wrappers |
| `common/error`, `common/util`, `common/random`, `common/rect` | ~8 | `lolcore/platform/` | `FString` + `FRandomStream` + `FIntRect` |
| `common/events` (timer) | ~2 | host time | `FPlatformTime::Seconds()`, world delta |
| `graphics/fontman` + `graphics/fonts/*` | ~11 | host text | UE font, or the game's own bitmap font |
| `common/translation` | ~2 | cut | the game's own string tables |
| `gui/*` (launcher, options, theme, widgets) | 91 | cut | UE menus (`UMenuWidget`) — the ScummVM GUI has no UE equivalent and is not needed |
| `base/*` (bootstrap, plugins) | 9 | cut | UE module startup (`FDefaultGameModuleImpl`) |
| `engines/{engine,game,metaengine,advancedDetector,dialogs,achievements,savestate}.cpp` | ~15 | `lolcore/game/game.h` (our own base) | `AGameModeBase` / `UGameInstance` |
| `common/formats/*`, `common/compression/*`, `image/*`, `video/*` | ~160 | cut | not needed by the game |
| `math/*` | 51 | cut | the engine uses its own integer math |

---

## 6. The host interface, in outline (phase 3.1)

The host is what UE 5.8 implements. Six subsystems, per the task's table:

```c
lolcore/host/lol_host.h
  host_graphics : surface(320x200 CLUT8), palette set/grab, present, screenshot
  host_audio    : play buffer / stop handle / is playing / volume
  host_input    : key state, key codes, event queue
  host_time     : millis, delay
  host_fs       : open/read asset, save/load file
  host_text     : draw string, code-page conversion
```

**Ceiling: ≤ 8 kLOC** for interface + the Linux implementation in `host/linux/`.
That ceiling is the discipline against a second ScummVM growing inside `lolcore/`.
The `lolcore/platform/` utilities are *not* part of that ceiling — they are the
replacement for `Common::String`/`Path`/`Stream`, and they are counted separately
and reported.

---

## 7. What phase 3.0 commits

Only this document. No code changes.

```
git commit -m "port: the extraction inventory — what we carry, what we replace, what we cut"
```

The next phase (3.1) is the host interface and its Linux implementation.

---

## Which edition we are making (operator's decision, 11.11.2026)

The working game is the **CD version (talkie), trilingual: eng / fre / ger**; it is extracted from the
CD image `game/_iso/`. The DOS floppy version (`game/data/`) remains in the repository as
**additional reference content** — for archaeology and cross-checks, but not as working data
and not in frame gates. Details: `docs/port/DATA-SOURCES.md`.
