# C013 — The ScummVM oracle (port/) on Windows

Lane: work (code: `port/`; the branch `card/C013` carries the fix commits)
Area: D host / F acceptance
Status: in work — the last card of the Windows story W42.80 (activated on the operator's word, 2026-12-17)
Card date: 2026-12-17, base commit: c41a9102 (main after W42.81)

## Goal

Build the ScummVM oracle `lolport` for Windows x64 and prove it is the same
oracle: a `PLATFORM=windows` path of `port/Makefile` (MinGW-w64 cross, static
PE32+ `lolport.exe`) that runs headless under `wine64` on the kit data and
gives the same frames as the Linux oracle built from the same sources.
`lolport` is the oracle of the frame gate (`docs/port/FRAME-GATE.md`); the
player `lolcore.exe` is done (W42.80) and is not touched by this card.

## Facts measured by the architect on the kit (2026-12-17)

- The tree: `port/src` = the ScummVM 2026.4.0 subset, 684 .cpp (29 M), plus
  the shim `port/src/port/` (11 files, 1930 lines): `main.cpp` (CLI: `--path`,
  `--lang`, `--quit-frames`, `--key`, `--screenshot`, `--virtual-clock`,
  `--check-index`, `--lookup`, `--check-archive`, `--dump-member`,
  `--list-containers`), `system.cpp` (PortOSystem), `screen.cpp` (PortScreen,
  CLUT8 framebuffer, BMP dump), `sound.cpp` (offline mixer),
  `container_index.cpp`, `decomposed_archive.cpp`, `engine_data.cpp`,
  `filesystem.cpp`. The oracle is HEADLESS: null graphics (`PortScreen` only),
  offline mixer (`mixCallback` into a buffer, no device),
  `DefaultTimerManager`, `NullMutexInternal`, `PortSaveFileManager`.
- `port/Makefile` (plain make) compiles every `src/**/*.cpp` except
  `src/backends/saves/recorder/recorder-saves.cpp`; CXXFLAGS:
  `-DPOSIX -DUNIX -DUSE_ALSA=1 -DUSE_NULL_DRIVER=1 ... -DUSE_MAD -DUSE_VORBIS
  -DUSE_FLAC -DUSE_GIF -DUSE_PNG -DUSE_JPEG -DUSE_BINK -DUSE_INDEO3
  -DUSE_FREETYPE2 -DUSE_CURL -DUSE_TRANSLATION -DUSE_RGB_COLOR`; LDLIBS:
  `-lz -lpthread -lsamplerate -lasound -lmad -lvorbisfile -lFLAC -ljpeg -lpng
  -lmpeg2 -lgif -lfreetype -lcurl`.
- POSIX in the shim (the lines to port): `system.cpp:111,163`
  `clock_gettime(CLOCK_MONOTONIC)`; `delayMillis` `nanosleep`; `getTimeAndDate`
  `localtime_r`; `#include <sys/stat.h>` and `::stat/::remove`;
  `POSIXFilesystemFactory` (`system.cpp:130`); the saves dir
  `"/tmp/lolport-saves"` (`system.cpp:132`); `engine_data.cpp:16`
  `#include <unistd.h>` and `readlink("/proc/self/exe")` (portFindRoot);
  `main.cpp` default screenshot `/workspace/lol/port/build/last_screen.bmp`.
- POSIX backend sources that the all-src compile pulls in and that cannot
  compile for MinGW: `src/backends/fs/posix/*`, `src/backends/audiocd/linux/*`,
  `src/backends/audiocd/macosx/*`,
  `src/backends/midi/{alsa,seq,dmedia,sndio,timidity,camd,coreaudio,coremidi,riscos,webmidi}.cpp`,
  `src/backends/timer/{psp,emscripten}/*`,
  `src/backends/mutex/{pthread,3ds,wii}/*`, `src/backends/plugins/*` for other
  platforms. `src/backends/midi/windows.cpp` and
  `src/backends/plugins/win32/*` exist in the tree; the graphics backends in
  the tree are `null` only (no SDL/Win32 window) — the oracle does not need
  one. The full ScummVM 2026.4.0 source is on the kit:
  `/home/vaskes/loltest/LOL/scummvm-2026.4.0` and
  `/opt/lol/scummvm-2026.4.0` (if Win32/SDL/plugin sources are wanted).
- The kit toolchain: `x86_64-w64-mingw32-g++` 13-win32, `libz-mingw-w64-dev`
  1.3.1 (zlib is the ONLY third-party MinGW library: no MinGW samplerate,
  mad, vorbis, FLAC, jpeg, png, gif, freetype, curl, mpeg2, alsa); `wine64`
  10.0. The Linux dev libraries are installed on the kit now
  (`libasound2-dev libsamplerate0-dev libmad0-dev libvorbis-dev libflac-dev
  libjpeg-dev libpng-dev libmpeg2-4-dev libgif-dev libfreetype-dev
  libcurl4-openssl-dev`) — the Linux oracle builds.
- The kit data: `/home/vaskes/loltest/LOL` holds `extracted/` (82 M, the
  decomposed tree the oracle reads), `port/data/` (6 M, engine data, `kyra.dat`)
  and the source tree with `port/src/gui/themes`.
- The architect's baseline of the Linux oracle from main c41a910 on the kit
  (built with `make -C port -j32`, binary 63 443 568 B, run from
  `/home/vaskes/loltest/LOL`): `--path=/home/vaskes/loltest/LOL --lang=en
  --quit-frames=600 --virtual-clock --screenshot=...` -> 192 054 B (320x200
  24-bit BMP), sha256
  `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376`, two runs
  equal, ~0.04 s per run; N=1200 and N=3000 ->
  `295b821d897c3c0e70554d347fbc29f7fbd498fb163287c9fe6e1e2ee5dedde3`.
  (The old `FRAME-GATE.md` sha at N=600 `23199d29...` is stale: the frame gate
  numbers have moved with the engine fixes; the baseline of this card is the
  measured pair above, and the acceptance is: Linux oracle of the branch ==
  Windows oracle of the branch, and the Linux oracle of the branch == the
  unmodified main baseline.)

## Scope

1. `port/Makefile`:
   - add `PLATFORM ?= linux`, `CROSS ?=`, `BUILD ?= build` (the same names
     the `lolcore/Makefile` uses); the default Linux build keeps the same
     source set, flags and libs as today (`make -C port -j32` green).
   - `PLATFORM=windows CROSS=x86_64-w64-mingw32-`: the cross compiler, the
     target `$(BUILD)/bin/lolport.exe`, `-static -static-libgcc
     -static-libstdc++`, no `-DPOSIX -DUNIX`; choose a Windows source set
     that compiles with the tools on the kit: exclude the POSIX-only backends
     (fs/posix, audiocd/linux+macosx, midi alsa/seq/dmedia/sndio/timidity/
     camd/coreaudio/coremidi/riscos/webmidi, timer psp/emscripten, mutex
     pthread/3ds/wii, other-platform plugins) and disable the `USE_*` of the
     libraries not available for MinGW (`USE_ALSA`, `USE_MAD`, `USE_VORBIS`,
     `USE_FLAC`, `USE_FREETYPE2`, `USE_CURL`, `USE_PNG/JPEG/GIF` if their
     decoders are excluded — keep `USE_ZLIB` and what the engine/data needs).
     The headless oracle needs no SDL/Win32 window; if a source needs a
     Win32/SDL backend from ScummVM 2026.4.0, it can be added from the kit's
     scummvm source, but the first aim is the minimal headless set.
2. The shim portability (`port/src/port/`): `#ifdef _WIN32` paths or a Windows
   shim file added to the Windows-only source list: the monotonic clock
   (QueryPerformanceCounter / GetTickCount64) and sleep (Sleep), localtime,
   the executable path (`GetModuleFileNameW` / `_pgmptr` instead of
   `/proc/self/exe`), the filesystem factory (a Windows implementation of
   `FilesystemFactory`/`AbstractFSNode`, or make `POSIXFilesystemFactory`
   compile with MinGW if it does), the saves dir (e.g. `%TEMP%\lolport-saves`
   or a relative dir), `stat`/`remove`/`mkdir`, the default screenshot path.
   The Linux behavior must not change (the Linux oracle frames stay the
   baseline).
3. Docs: `README.md` (THE TWO PLATFORMS / the two front ends: `lolport` now
   Linux + Windows x64; the build command of the oracle), `00-PORT-MAP.md`,
   `10-KIT-RECIPES.md` (a new section: the Windows oracle build + the parity
   run), `30-STATE-2026-12-17.md` (the measured block of your branch).
   `docs/port/FRAME-GATE.md`: a short note of the Windows oracle if useful.
   BOARD.md is the architect's.

## Acceptance (numbers)

- the Linux oracle of your branch on the kit: `make -C port -j32` green from
  `/tmp/pl/C013/src` (the copy of your worktree), and `lolport
  --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock
  --screenshot=lin600.bmp` -> 192 054 B, sha256
  `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376` (the same
  as the unmodified main baseline; if a legit shim change moves it, report the
  exact diff and why — the target is unchanged frames), two runs equal; the
  same at N=1200 ->
  `295b821d897c3c0e70554d347fbc29f7fbd498fb163287c9fe6e1e2ee5dedde3`;
- the Windows oracle: `make -C port PLATFORM=windows
  CROSS=x86_64-w64-mingw32- BUILD=build-win -j32` green ->
  `port/build-win/bin/lolport.exe`; `file` = `PE32+ executable ... x86-64`;
  `x86_64-w64-mingw32-objdump -f` = `pei-x86-64`; `-p` DLL imports only
  Windows system DLLs (KERNEL32/msvcrt + the Windows APIs used; NO
  libgcc/libstdc++/libwinpthread DLL); size recorded;
- the parity under wine64: `WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all
  wine64 port/build-win/bin/lolport.exe --path=/home/vaskes/loltest/LOL
  --lang=en --quit-frames=600 --virtual-clock --screenshot=win600.bmp` ->
  192 054 B and sha256 equal to the Linux oracle at N=600 (and N=1200); the
  wine CRLF only touches the text log, not the BMP;
- a sanity run of the Windows oracle with `--list-containers` (or
  `--check-index`) on the kit data gives the same output as the Linux oracle;
- no regression of the rest: the Linux `lolcore` (`make -f lolcore/Makefile
  BUILD=build-lin -j8 all`) and the Windows `lolcore` (`tools/build_windows.sh
  --no-dist`) still build (the CI of the repository runs them on push);
- the report `docs/port/board/reports/C013-REPORT.md` from the template: the
  commands, the numbers, the DLL list, the file list, the findings.

## Recipe (checked by the architect on the kit, 2026-12-17)

    # the tree: a copy of your worktree on the kit
    rm -rf /tmp/pl/C013/src && mkdir -p /tmp/pl/C013/src
    tar czf - port README.md docs | ssh llmhost1 'tar xzf - -C /tmp/pl/C013/src'
    # the Linux oracle (the dev libs are installed)
    ssh llmhost1 'cd /tmp/pl/C013/src/port && make -j32'
    # the run of the oracle on the kit data (the root holds extracted/ and port/data/)
    cd /home/vaskes/loltest/LOL
    /tmp/pl/C013/src/port/build/bin/lolport --path=/home/vaskes/loltest/LOL \
      --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C013/lin600.bmp
    sha256sum /tmp/pl/C013/lin600.bmp
    # the Windows oracle
    cd /tmp/pl/C013/src/port && make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32
    cd /home/vaskes/loltest/LOL
    WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C013/src/port/build-win/bin/lolport.exe \
      --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C013/win600.bmp
    sha256sum /tmp/pl/C013/lin600.bmp /tmp/pl/C013/win600.bmp

## What not to touch

- `docs/port/board/BOARD.md`; `lolcore/`, `host/`, `tools/`,
  `docs/port/scripts/`, `port/data/`, the game data; the kit tree's `lolcore/`,
  `host/`, `build-x4/` and its `port/src` (work in `/tmp/pl/C013/src` and in
  your worktree);
- saves read-only; no game images/screenshots/saves/extracted files in the
  repository (numbers only);
- never push main, never merge.

## Deliverable

- branch `card/C013` pushed to origin (if the GitHub push is blocked, push to
  the gitea `http://192.168.10.6:3000/vaskes/LOL.git` and say so);
- `docs/port/board/reports/C013-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
