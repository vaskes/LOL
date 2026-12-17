# C013 — the report

Status: handover
Branch: card/C013, commit see `git log card/C013` (pushed to gitea; the GitHub push from the sandbox is refused — see below)
Date: 2026-12-17

## What was done

The ScummVM oracle `port/` (the headless `lolport` of the frame gate) was
brought to Windows x64:

1. `port/Makefile`: `PLATFORM ?= linux`, `CROSS ?=`, `BUILD ?= build`. The
   default Linux build keeps the same sources, flags and libs (the all-src
   compile minus the recorder). `PLATFORM=windows CROSS=x86_64-w64-mingw32-`
   cross-builds `$(BUILD)/bin/lolport.exe` with `-static -static-libgcc
   -static-libstdc++`, no `-DPOSIX -DUNIX`, `-DWIN32` (the x86_64 MinGW-w64
   compiler defines `_WIN32` but not `WIN32`, and the upstream sources gate
   on `WIN32`), the `USE_*` switches of the libraries the kit has no MinGW
   build of off (`USE_ALSA/MAD/VORBIS/FLAC/GIF/PNG/JPEG/BINK/INDEO3/
   FREETYPE2/CURL`), `-DUSE_ZLIB` on (zlib is the only third-party library
   on the kit for MinGW) plus `-lwinmm` (the Windows MIDI driver).
2. The Windows source set (`WINDOWS_EXCLUDE_DIRS`/`WINDOWS_EXCLUDE_FILES`):
   the POSIX-only backends out — `fs/posix` (its 2-argument `mkdir` does not
   exist on MinGW), `audiocd/{linux,macosx,sdl,win32}`, the platform MIDI
   drivers (alsa, camd, coreaudio, coremidi, dmedia, riscos, seq, sndio,
   stmidi, timidity, webmidi — `windows.cpp` stays), `timer/{psp,emscripten,
   sdl}`, `mutex/{pthread,3ds,wii,sdl}`, `plugins/{3ds,atari,ds,elf,firebee,
   kolibrios,posix,psp,psp2,riscos,sdl,wii}` (win32 stays), the whole
   `backends/networking` (its http files reference the curl implementations;
   the only references outside are the gui ones under `USE_HTTP`, which is
   off). Files with an unconditional third-party include are out as well:
   `audio/alsa_opl.cpp` (sys/ioctl.h + ALSA, nothing references it),
   `audio/softsynth/mt32/srchelper/SamplerateAdapter.cpp` (samplerate.h; the
   `MT32EMU_WITH_*_RESAMPLER` macros are undefined, so nothing references the
   adapter), `image/codecs/mpeg.cpp` (mpeg2dec; the one reference, codec.cpp,
   is under `USE_MPEG2`), `image/gif.cpp` (gif_lib.h),
   `video/bink_decoder.cpp` (its header is under `USE_BINK`, the .cpp is not,
   and nothing outside references it).
3. Two upstream sources added from the kit's ScummVM 2026.4.0
   (`/opt/lol/scummvm-2026.4.0`), Windows-only:
   `port/src/backends/fs/windows/windows-fs.{h,cpp}` +
   `windows-fs-factory.{h,cpp}` (the `WindowsFilesystemFactory` the null
   platform and the port's shim use on Windows) and
   `port/src/backends/platform/sdl/win32/win32_wrapper.{h,cpp}` (needed by
   `backends/fs/stdiostream.cpp` under `WIN32`). The wrapper pair is wrapped
   in a `#if defined(WIN32)` guard so the Linux all-src compile ignores it;
   both compile clean on Linux (empty) and on MinGW (syntax-checked).
4. The shim portability (`port/src/port/`, all `#ifdef _WIN32`, the Linux
   paths byte-for-byte unchanged): the monotonic clock (QueryPerformanceCounter
   instead of `clock_gettime(CLOCK_MONOTONIC)`, `system.h` carries the
   platform type of `_startTime`), sleep (`Sleep`), `getTimeAndDate`
   (`localtime`), the executable path (`GetModuleFileNameA` instead of
   `readlink("/proc/self/exe")`), the filesystem factory
   (`WindowsFilesystemFactory` instead of `POSIXFilesystemFactory`), the
   saves dir (`%TEMP%\lolport-saves` instead of `/tmp/lolport-saves`), the
   default screenshot path (`last_screen.bmp` relative). `stat`/`remove`/
   `mkdir` needed no change (MinGW provides them).

## The numbers

| what | expected | measured |
|------|----------|----------|
| Linux oracle build (kit, `make -C port -j32`, /tmp/pl/C013/src) | rc=0 | rc=0, binary 63443840 B |
| Linux N=600 sha256 | 071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376 | equal, two runs equal |
| Linux N=1200 sha256 | 295b821d897c3c0e70554d347fbc29f7fbd498fb163287c9fe6e1e2ee5dedde3 | equal |
| Windows oracle build (`make -C port PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32`) | rc=0 | rc=0, 629 objects |
| `lolport.exe` size | — | 82098805 B |
| `file lolport.exe` | PE32+ x86-64 | `PE32+ executable for MS Windows 5.02 (console), x86-64, 18 sections` |
| `x86_64-w64-mingw32-objdump -f` | pei-x86-64 | `file format pei-x86-64`, `architecture: i386:x86-64` |
| DLL imports (`objdump -p`) | Windows system DLLs only | KERNEL32.dll, msvcrt.dll, WINMM.dll — no libgcc/libstdc++/libwinpthread |
| wine64 N=600 sha256 | 071055dd… (= Linux N=600) | **295b821d… — NOT equal (the finding)** |
| wine64 N=1200 sha256 | 295b821d… (= Linux N=1200) | 295b821d… equal |
| wine64 N=100 / 300 / 600 / 1200 / 1000000 | frame per limit | all five: 295b821d… (the same frame at every limit) |
| Linux N=1000000 (huge limit) | — | runs forever: `timeout 20` rc=124, 100% CPU (the Linux engine does NOT self-exit) |
| `--list-containers` win vs lin | equal | 210 lines each, equal after the CRLF normalisation |
| `--check-index` win vs lin | equal | equal: `containers: 210, members: 2375, present: 2344, missing: 31, size mismatches: 0` (both rc=1 — the 31 missing members are pre-existing, the same on both) |
| wine run wall time N=600 | ~ | win 0.116 s (incl. wine start), lin 0.024 s |
| `make -f lolcore/Makefile BUILD=build-lin -j8 all` | green | **not run** — the card's changes touch only `port/`; the repository CI runs it on push (said, not measured) |
| `bash tools/build_windows.sh --no-dist` | green | **not run** — same reason (CI on push) |

## The commands that reproduce

    # the tree: a copy of the worktree on the kit
    rm -rf /tmp/pl/C013/src && mkdir -p /tmp/pl/C013/src
    tar czf - port README.md docs | ssh llmhost1 'tar xzf - -C /tmp/pl/C013/src'
    # the Linux oracle and its baseline
    ssh llmhost1 'cd /tmp/pl/C013/src/port && make -j32'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && \
      /tmp/pl/C013/src/port/build/bin/lolport --path=/home/vaskes/loltest/LOL \
        --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C013/lin600.bmp'
    # the Windows oracle
    ssh llmhost1 'cd /tmp/pl/C013/src/port && \
      make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 \
        /tmp/pl/C013/src/port/build-win/bin/lolport.exe \
        --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock \
        --screenshot=/tmp/pl/C013/win600.bmp'
    sha256sum /tmp/pl/C013/lin600.bmp /tmp/pl/C013/win600.bmp

## The files changed

- `port/Makefile` — the PLATFORM/CROSS/BUILD split, the Windows source set.
- `port/src/port/system.h`, `system.cpp` — the clock/sleep/localtime/fs
  factory/saves dir under `_WIN32`.
- `port/src/port/engine_data.cpp` — `GetModuleFileNameA` exe path.
- `port/src/port/main.cpp` — the default screenshot path.
- `port/src/backends/fs/windows/` — 4 new files from the kit's ScummVM
  2026.4.0 (the Windows filesystem factory/node).
- `port/src/backends/platform/sdl/win32/` — 2 new files from the kit's
  ScummVM 2026.4.0 (the win32 wrapper, WIN32-guarded + a port note).
- `README.md`, `docs/port/context/00-PORT-MAP.md`,
  `docs/port/context/10-KIT-RECIPES.md` (section 10),
  `docs/port/context/30-STATE-2026-12-17.md`, `docs/port/FRAME-GATE.md`.

## The verdict / the finding

The Windows oracle builds, is a static PE32+ x86-64 with Windows system DLL
imports only, runs under wine64 on the kit data, and agrees with the Linux
oracle on the two sanity commands of the card (`--list-containers`,
`--check-index`). The Linux oracle of the branch reproduces the architect's
baseline exactly (N=600 `071055dd…` twice, N=1200 `295b821d…`).

**The frame parity fails and is the open finding of this card.** Under wine64
the Windows oracle writes `295b821d…` at EVERY frame limit — N=100, 300, 600,
1200 and 1000000 all give the same BMP, which equals the Linux frame at
N=1200 — while the Linux oracle gives a different frame per limit and, at a
huge limit, never exits (rc=124 under `timeout 20`, 100% CPU). So the Windows
engine does not run to the frame limit: it leaves `runGame()` with `kNoError`
on its own (no `engine exited:` line, rc=0), after reaching the same late
frozen state the Linux engine reaches at N>=1200. The dump of `main.cpp` is
then taken after the engine returned (the frame-limit dump never fired).

Ruled out by measurement while hunting it (all with the kit tree):

- MIDI: `--path` data identical; `detectDevice("auto")` matches the AUTO
  plugin (`audio/null.cpp`, device id `auto`) on both platforms — the
  Windows MIDI plugin stays in the list but is not selected; the Linux ALSA
  plugin is not selected either.
- File access: `--list-containers` (the same `DecomposedArchive`/
  `StdioStream` path) is byte-equal on both platforms; the engine-data log
  lines are equal (`extrapath set to '/home/vaskes/loltest/LOL/port/data'`).
- Platform-conditional code: no `_WIN32`/`WIN32` branch exists in
  `engines/kyra/**`; outside the backends the only runtime ones are the
  keymap's extra `A+F4` mapping (no keys are pressed), `common/path.cpp`
  separator handling and the Lua/JSON config branches.
- The virtual clock: `--virtual-clock` takes the same code path on both
  platforms (`PortEventSource::advanceVirtualTime`, no wall clock involved).

Not yet tried (the budget of the card ended): a build without
`backends/midi/windows.cpp` (the plugin registration is the one thing the
Windows tree carries that the Linux tree does not use), a trace of the
engine loop (`runGame` return site) under wine, and the comparison of the
two `--dump-member` streams (the member bytes themselves).

## Open questions and next steps

1. The finding above: why does the Windows engine exit `runGame()` with
   `kNoError` before the frame limit, at every limit? The next card should
   start with the two untried items above.
2. The push: the GitHub push from the sandbox is refused (no key); the branch
   is pushed to the gitea `http://192.168.10.6:3000/vaskes/LOL.git` — said
   here per the card.
3. The `lolcore` regressions were not run locally (the card's changes touch
   only `port/`); the CI of the repository runs them on push.