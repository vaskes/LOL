# C014 — The frame parity of the Windows oracle: why the engine leaves runGame() early

Lane: work (code: `port/`; the branch `card/C014` carries the fix commits)
Area: D host / F acceptance
Status: in work — the follow-up of C013 (the W42.82)
Card date: 2026-12-17, base: the branch `card/C013` at 0614999 (in GitHub and Gitea; the
diff against main c85eaa26 is C013)

## Goal

C013 brought the ScummVM oracle `port/` (`lolport`) to Windows x64: `lolport.exe` is a
static PE32+ built by the MinGW-w64 cross from `port/Makefile PLATFORM=windows`, runs
headless under `wine64` on the kit data, and agrees with the Linux oracle on
`--list-containers` (210 lines) and `--check-index` (210 containers, 2375 members, 2344
present, 31 missing, 0 size mismatches, rc=1 on both). The card's acceptance — the frame
parity — failed and is the open finding:

- the Linux oracle (the same sources, kit `/tmp/pl/C013/src`): N=600 -> 192 054 B, sha256
  `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376` (two runs equal);
  N=1200 -> `295b821d897c3c0e70554d347fbc29f7fbd498fb163287c9fe6e1e2ee5dedde3`;
  N=3000 -> the same `295b821d…` (the Linux frame is frozen there, the engine keeps
  looping); N=1000000 under `timeout 20` -> rc=124, 100% CPU (the Linux engine never
  exits by itself);
- the Windows oracle under `wine64`: `295b821d…` at EVERY `--quit-frames` (100, 300,
  600, 1200, 1000000), rc=0, no `engine exited:` line — so the engine leaves `runGame()`
  with `kNoError` on its own after it reaches the same frozen frame, and the screenshot
  is the dump taken after `run()` returned (the frame-limit dump never fires).

This card finds the cause and fixes it, so that the Windows oracle runs to its limit and
gives the Linux frames: N=600 `071055dd…`, N=1200 `295b821d…`.

## The facts measured (C013, kit)

- The tree: `port/src` = the ScummVM 2026.4.0 subset (684 .cpp) + the shim
  `port/src/port/` (11 files); the Windows source set excludes the POSIX-only backends
  (`fs/posix`, `audiocd/{linux,macosx,sdl,win32}`, the platform MIDI drivers but
  `backends/midi/windows.cpp`, `timer/{psp,emscripten,sdl}`,
  `mutex/{pthread,3ds,wii,sdl}`, the other-platform `plugins/`, the whole
  `backends/networking`), and the files with an unconditional third-party include
  (`audio/alsa_opl.cpp`, `mt32/srchelper/SamplerateAdapter.cpp`,
  `image/codecs/mpeg.cpp`, `image/gif.cpp`, `video/bink_decoder.cpp`);
  `-DWIN32` (the x86_64-w64-mingw32 compiler defines `_WIN32` but not `WIN32`), no
  `-DPOSIX -DUNIX`, `USE_*` off (zlib only), `-static -static-libgcc -static-libstdc++`,
  `-lz -lwinmm`.
- Two upstream ScummVM 2026.4.0 files added Windows-only: `port/src/backends/fs/windows/
  windows-fs.{h,cpp}` + `windows-fs-factory.{h,cpp}` and
  `port/src/backends/platform/sdl/win32/win32_wrapper.{h,cpp}` (the last pair under a
  `#if defined(WIN32)` guard); the kit's full source is
  `/home/vaskes/loltest/LOL/scummvm-2026.4.0` and `/opt/lol/scummvm-2026.4.0`.
- The shim portability (`port/src/port/`, all `#ifdef _WIN32`): the monotonic clock
  (QueryPerformanceCounter), sleep (`Sleep`), localtime, the executable path
  (`GetModuleFileNameA`), `WindowsFilesystemFactory`, the saves dir
  `%TEMP%\lolport-saves`, the default screenshot path relative (`last_screen.bmp`).
- wine64 10.0, `WINEPREFIX=/tmp/pl/wineprefix`, `WINEDEBUG=-all`; the kit root
  `/home/vaskes/loltest/LOL` holds `extracted/` and `port/data/`; the oracle is
  HEADLESS (null graphics, offline mixer, `DefaultTimerManager`,
  `PortEventSource`, `--virtual-clock`).

## Ruled out by C013 (do not redo)

- MIDI: `detectDevice("auto")` selects the AUTO/null plugin
  (`audio/null.cpp`, id `auto`) on both platforms; the Windows plugin stays registered
  but is not selected; the Linux ALSA plugin is not selected either.
- File access: `--list-containers` (the `DecomposedArchive`/`StdioStream` path) is
  byte-equal after the CRLF normalisation; the engine-data log lines are equal
  (`extrapath set to '/home/vaskes/loltest/LOL/port/data'`).
- Platform-conditional code in the engine: no `_WIN32`/`WIN32` branch in
  `engines/kyra/**`; outside the backends the report names the keymap's extra `A+F4`
  mapping (no keys are pressed), `common/path.cpp` separator handling and the Lua/JSON
  config branches.
- The virtual clock: `--virtual-clock` takes the same code path on both platforms
  (`PortEventSource::advanceVirtualTime`, no wall clock involved).

## Start here (the untried lead list of C013)

0. Reproduce both oracles from your worktree copy in `/tmp/pl/C014/src`
   (`make -C port -j32`, `make -C port PLATFORM=windows
   CROSS=x86_64-w64-mingw32- BUILD=build-win -j32`), confirm the baseline pair above.
1. Count the frames: temporary instrumentation in the kit copy ONLY (never committed) —
   print at exit how many times the frame hook ran (`advanceVirtualTime` / the
   `--quit-frames` counter), the parsed `--quit-frames` value, and whether the
   frame-limit dump fired. This decides the reading: (a) the engine really runs >= 1200
   frames to the frozen state and then leaves `runGame()` by itself, or (b) the limit
   logic does not work on Windows and the exit is something else.
2. Where does `run()` return: temporary prints (again in the kit copy only) in the shim
   `main.cpp` around `engine->run()`, in the Kyra engine's quit path
   (`shouldQuit()`, `_quit`/`quitGame()`, the `EVENT_QUIT` dispatch), in the event
   source (`PortEventSource::pollEvent`), and in `OSystem::quit()`; print the event /
   call that stopped the loop. The final fix lives in `port/` (the shim or the Makefile),
   or — if the cause is an upstream ScummVM file — a minimal documented guard in
   `port/src/`; the temporary prints are not committed.
3. Build WITHOUT `src/backends/midi/windows.cpp` (`WINDOWS_EXCLUDE_FILES`): the plugin
   registration + its static initializers are the one thing the Windows tree carries that
   the Linux tree does not run. Rerun N=600.
4. Compare the `--dump-member` streams of the two oracles (one member of `kyra.dat` and
   one of an archive) — the byte-level read path.
5. Grep the compiled Windows source set for `_WIN32`/`WIN32`/`__MINGW32__` outside
   `engines/kyra` (complete the C013 list for the compiled set): `common/*`,
   `graphics/*`, `audio/*`, `gui/*`, `backends/platform/null/*`,
   `backends/events/*`, `backends/timer/*`, `backends/saves/*` — any branch that can
   reach the quit path (`quit()`, `EVENT_QUIT`, `shouldQuit`, `exit(`, `_quit`,
   `abort()`).
6. The clock and the waits: on Windows the shim's `getMillis()` is QueryPerformanceCounter
   and `delayMillis()` is `Sleep`; check whether any engine/graphics path reads the wall
   clock on a Windows-only branch, whether a wait loop that polls events interacts with
   `Sleep` differently than with `nanosleep`, and what QPC returns under wine64 (the
   frequency, the first call, a zero/negative delta).
7. If the cause is an upstream bug that the Windows build exposes, say it with the
   file:line and fix it minimally (prefer `port/src/port`; never `lolcore/`, `host/`).

## Scope

- `port/` only: the Makefile, the shim `port/src/port/*`, the Windows source set, and —
  if strictly needed — a minimal guard in an upstream `port/src/` file with the reason
  in the report. The Linux build and its frames must not move.
- Docs: `docs/port/context/30-STATE-2026-12-17.md` (the measured block),
  `docs/port/FRAME-GATE.md` (the Windows oracle line, if it changes),
  `docs/port/context/10-KIT-RECIPES.md` section 10 if the recipe changes,
  `docs/port/context/00-PORT-MAP.md` only if the map changes; `README.md` only if a
  command in the two-platforms section changes.
- The report `docs/port/board/reports/C014-REPORT.md` from TEMPLATE-REPORT.md.

## Acceptance (numbers)

- the Windows oracle under wine64: N=600 -> 192 054 B, sha256 `071055dd…` (the Linux
  frame), two runs equal; N=1200 -> `295b821d…`; N=3000 -> `295b821d…`;
- the Windows oracle NO LONGER exits by itself: N=1000000 under `timeout 20` -> rc=124
  (like Linux), and at N=600 the dump is taken by the frame limit;
- the Linux oracle of the branch: `make -C port -j32` green, N=600 `071055dd…`
  (192 054 B), N=1200 `295b821d…` — unchanged;
- the PE checks of C013 stay: PE32+ x86-64, `pei-x86-64`, static, DLL imports
  KERNEL32.dll/msvcrt.dll/WINMM.dll only; `--list-containers` 210 lines and
  `--check-index` (210/2375/2344/31/0, rc=1) equal to Linux;
- the cause is named with the evidence (the call site file:line, the frame count, the
  number), and the fix is explained in one paragraph;
- no change outside `port/` and the named docs; no game images/screenshots/saves in the
  repository.

## Recipe

    # the tree: the branch card/C013 of your worktree, copied to the kit
    rm -rf /tmp/pl/C014/src && mkdir -p /tmp/pl/C014/src
    tar czf - port README.md docs | ssh llmhost1 'tar xzf - -C /tmp/pl/C014/src'
    ssh llmhost1 'cd /tmp/pl/C014/src/port && make -j32'
    ssh llmhost1 'cd /tmp/pl/C014/src/port &&       make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL &&       /tmp/pl/C014/src/port/build/bin/lolport --path=/home/vaskes/loltest/LOL         --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C014/lin600.bmp'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix       WINEDEBUG=-all wine64 /tmp/pl/C014/src/port/build-win/bin/lolport.exe         --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock         --screenshot=/tmp/pl/C014/win600.bmp'
    ssh llmhost1 'sha256sum /tmp/pl/C014/lin600.bmp /tmp/pl/C014/win600.bmp'
    # the never-exit check
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix       WINEDEBUG=-all timeout 20 wine64 /tmp/pl/C014/src/port/build-win/bin/lolport.exe         --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=1000000         --virtual-clock --screenshot=/tmp/pl/C014/winH.bmp; echo rc=$?'

## What not to touch

- `docs/port/board/BOARD.md`; `lolcore/`, `host/`, `tools/`, `docs/port/scripts/`,
  `port/data/`, the game data; the kit tree's `lolcore/`, `host/`, `build-x4/`,
  `port/src` (work in `/tmp/pl/C014/`);
- saves read-only; no game images/screenshots/saves/extracted files in the repository
  (numbers only); never push main, never merge.

## Deliverable

- the branch `card/C014` based on `card/C013` (`origin/card/C013` = 0614999), pushed to
  origin (if the GitHub push is refused in the sandbox, push to the gitea
  `http://192.168.10.6:3000/vaskes/LOL.git` and say so in the report);
- `docs/port/board/reports/C014-REPORT.md` from TEMPLATE-REPORT.md: the cause, the
  numbers, the files changed, the verdict;
- final message: 10 lines pointing to the report.
