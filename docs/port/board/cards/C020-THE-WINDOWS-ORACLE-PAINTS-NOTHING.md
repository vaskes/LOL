# C020 — The Windows oracle paints nothing: the frame limit is spent before the intro loop

Lane: work (code: `port/`; branch `card/C020` on top of `card/C014` c92381e8)
Area: D host / F acceptance
Status: in work — the follow-up of C014 (W42.82)
Card date: 2026-12-17, base: card/C014 at c92381e8 (= card/C013 0614999 + the Makefile fix d6f79c51)

## Goal

C013 brought the ScummVM oracle `port/` (`lolport`) to Windows x64; C014 fixed
the committed Makefile so the Windows oracle links again (`d6f79c51`, rc=0) and
localised the parity failure. The parity is NOT fixed: the Windows oracle still
writes `295b821d…` at every limit. This card finds the remaining cause and
fixes it so the Windows oracle gives the Linux frames.

## The facts measured by C014 (kit, wine64)

- the fixed Makefile: Linux build rc=0, N=600 `071055dd…` (192 054 B), N=1200
  `295b821d…` (the baseline reproduced); the Windows build rc=0, links
  `-lz -lwinmm`, `windows.o` compiled;
- the frame limit fires on BOTH platforms: `frameLimit reached: frames=600 ->
  _quit`, `EVENT_QUIT delivered at frame 600`, `shouldQuit()=true
  (eventQuit=1 returnToLauncher=0 quitRequested=0)`, `dumpBmp …
  screenshotTaken=1`, `runGame returned code=0 frames=602` — so the engine does
  NOT leave `runGame()` early; C013's "early return" reading was wrong;
- the real defect: `PortScreen::copyRectToScreen` is called **0 times** on
  Windows (Linux: 22 calls, 1 329 114 bytes, fbsum `7119d3bf4a1709cc`), the
  320x200 CLUT8 surface stays zeroed → the flat `295b821d…` at every limit;
- the intro: `LoLEngine::processPrologue` → `showIntro()`
  (`lolcore/game/script/sequences_lol.cpp:~233`) runs `LOLINTRO.TIM` in
  `while (!_tim->finished() && !shouldQuit() && !skipFlag())` (`:261`): on
  Linux the loop runs ~600 iterations (`WESTWOOD.WSA`/`SUNRISE.WSA` exist/opened,
  page 8 changes, 22 copies reach the framebuffer); on Windows the loop is
  entered with `shouldQuit()` already true — `[C014] showIntro loop-enter
  finished=0 shouldQuit=1 skipFlag=0` — and does 0 iterations (no intro WSA is
  opened);
- so the 600 frames are already spent and `EVENT_QUIT` is latched (the shim
  sets `_quit` at `frames >= frameLimit`) BEFORE `showIntro` runs: the wine64
  trace order (`frames=600`, `EVENT_QUIT`) precedes `processPrologue`'s
  save-scan print. The exact caller of those presents/`framePresented()` calls
  on Windows is NOT yet pinned (wine64 reorders stderr even with
  `setvbuf(_IONBF)` — use a log FILE written by the instrumented build);
- `virtualMillis` at N=600: 10 416 (Windows) vs 14 960 (Linux) — a symptom.

## Leads

1. In the shim `port/src/port/{system.h,system.cpp,main.cpp,screen.h,screen.cpp}`:
   who advances the frame counter / `framePresented()` / `_quit` 600 times
   before `processPrologue`/`showIntro` on Windows and not on Linux? Log the
   first 600 callers of `framePresented()` (a counter per caller, or a log file
   with the counters), the order of `main.cpp`'s `engine->run()`, the
   `--virtual-clock` tick path (`advanceVirtualTime`), `pollEvent`,
   `PortScreen::updateScreen`, and the QPC clock (`getMillis`, `_startTime`
   init order, the frequency re-queried on each call).
2. Check every `_WIN32` branch of the shim and of the build flags (`-DWIN32`)
   for a path that runs the frame limit before the first present; the
   `engines/kyra/**` has no WIN32 branch (R013, verified).
3. Also fold in the minor R013 notes of the shim while here: cache the QPC
   frequency once (not per `getMillis` call), `GetModuleFileNameA` → the wide
   form (the root fallback of a non-ASCII path), and move `struct tm lt = {}`
   inside the `#ifdef _WIN32` (the Linux path "byte-for-byte unchanged" claim).

## Scope

- `port/` only: the shim (`port/src/port/*`), `port/Makefile` if needed; docs:
  `docs/port/FRAME-GATE.md` (the Windows oracle line),
  `docs/port/context/30-STATE-2026-12-17.md` (the measured block),
  `docs/port/context/10-KIT-RECIPES.md` section 10 if a command changes;
  the report `docs/port/board/reports/C020-REPORT.md` from TEMPLATE-REPORT.md.

## Acceptance (numbers)

- the Windows oracle under wine64: N=600 → 192 054 B, sha256 `071055dd…` (two
  runs equal); N=1200 → `295b821d…`; N=3000 → `295b821d…`;
- the Windows oracle no longer quits before the limit: N=1000000 under
  `timeout 20` → rc=124; at N=600 the frame-limit dump fires on both; the
  framebuffer census on Windows: `copyRectToScreen` calls/bytes/fbsum equal to
  the Linux run of the same N;
- the Linux oracle of the branch unchanged: `make -C port -j32` rc=0, N=600
  `071055dd…` (192 054 B), N=1200 `295b821d…`;
- the PE checks stay: PE32+ x86-64, `pei-x86-64`, static, DLL imports
  KERNEL32.dll/msvcrt.dll/WINMM.dll only; `--list-containers` (210 lines) and
  `--check-index` (210/2375/2344/31/0, rc=1) equal to Linux;
- the cause named with the call site (file:line) and the numbers; the fix
  explained in one paragraph.

## Recipe

    # tree: the branch card/C014 of your worktree, copied to the kit
    rm -rf /tmp/pl/C020/src && mkdir -p /tmp/pl/C020/src
    tar czf - port README.md docs | ssh llmhost1 'tar xzf - -C /tmp/pl/C020/src'
    ssh llmhost1 'cd /tmp/pl/C020/src/port && make -j32'
    ssh llmhost1 'cd /tmp/pl/C020/src/port && make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && /tmp/pl/C020/src/port/build/bin/lolport --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C020/lin600.bmp'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C020/src/port/build-win/bin/lolport.exe --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C020/win600.bmp'
    ssh llmhost1 'sha256sum /tmp/pl/C020/lin600.bmp /tmp/pl/C020/win600.bmp'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all timeout 20 wine64 /tmp/pl/C020/src/port/build-win/bin/lolport.exe --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=1000000 --virtual-clock --screenshot=/tmp/pl/C020/winH.bmp; echo rc=$?'

## What not to touch

`docs/port/board/BOARD.md`; `lolcore/`, `host/`, `tools/`, `docs/port/scripts/`,
`port/data/`, the game data; the kit tree's `lolcore/`, `host/`, `build-x4/`,
`port/src` (work in `/tmp/pl/C020/`); saves read-only; no game
images/screenshots/saves in the repository (numbers only); never push main,
never merge.

## Deliverable

- the branch `card/C020` based on `card/C014` (`origin/card/C014` = c92381e8), pushed
  to origin (if the GitHub push is refused in the sandbox, push to the gitea
  `http://192.168.10.6:3000/vaskes/LOL.git` and say so in the report);
- `docs/port/board/reports/C020-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
