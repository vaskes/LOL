# C014 — the report

Status: handover (the frame parity is NOT closed — the cause is localised, the fix is not in)
Branch: card/C014, on top of card/C013 `0614999`; one commit `d6f79c51` (push target below)
Date: 2026-12-17

## What was done

The card asked for the cause of the failed frame parity between the Linux and
the wine64 Windows oracle, and a fix in `port/`. Two things were measured and
one of them fixed; the second is localised but not yet fixed (budget).

1. **The committed `port/Makefile` at `0614999` cannot link the Windows
   oracle at all.** `make PLATFORM=windows CROSS=x86_64-w64-mingw32-`
   fails at the link step:

       x86_64-w64-mingw32-ld.bfd: build-win/obj/base/plugins.o:plugins.cpp:
       (.rdata$.refptr.g_WINDOWS_type[.refptr.g_WINDOWS_type]+0x0):
       undefined reference to `g_WINDOWS_type'
       collect2: error: ld returned 1 exit status
       make: *** [Makefile:144: build-win/bin/lolport.exe] Error 1   (rc=2)

   Cause: `port/src/base/plugins.cpp:114-116` does `#if defined(WIN32)
   LINK_PLUGIN(WINDOWS) #endif`, which references `g_WINDOWS_type` /
   `g_WINDOWS_getObject`. Those are defined only by `backends/midi/windows.cpp`
   — the only Windows MIDI driver. The committed Makefile drops the whole
   `src/backends/midi` directory (`WINDOWS_EXCLUDE_DIRS`), so `windows.cpp` is
   never compiled and the symbol is undefined. The committed Makefile also
   links `-lz` only (no `-lwinmm`), while C013's report and the kit's working
   `/tmp/pl/C013/src/port/Makefile` carry `-lz -lwinmm` and exclude the MIDI
   drivers **per file** (alsa, camd, coreaudio, coremidi, dmedia, riscos, seq,
   sndio, stmidi, timidity, webmidi) keeping `windows.cpp`. So the committed
   Makefile had drifted from the configuration that actually built C013's
   `lolport.exe` (the kit artefact imports KERNEL32/msvcrt/WINMM and has
   `build-win/obj/backends/midi/windows.o`).

   **Fix (commit `d6f79c51`):** `port/Makefile` restored to the working C013
   Windows configuration — the MIDI drivers excluded per file, `windows.cpp`
   kept, `backends/networking` excluded as a directory, `LDLIBS ?= -lz -lwinmm`.
   Verified on the kit: the Windows build now links, **rc=0**, `windows.cpp`
   compiles to `windows.o`, the link line carries `-lz -lwinmm`.

2. **With the fixed Makefile the Windows oracle runs, and C013's stated cause
   of the parity failure is wrong.** C013's report says the Windows engine
   "leaves `runGame()` with `kNoError` on its own … the frame-limit dump never
   fired". Measured under wine64 with temporary `[C014]` stderr instrumentation
   (kit copy `/tmp/pl/C014/src` only, never committed): the frame limit fires
   **identically on both platforms** at N=600 — `frameLimit reached:
   frames=600 -> _quit`, `EVENT_QUIT delivered at frame 600`,
   `shouldQuit()=true (eventQuit=1 returnToLauncher=0 quitRequested=0)`,
   `dumpBmp … screenshotTaken=1`, `runGame returned code=0 frames=602`. The
   dump DOES fire; the engine does not self-exit early.

3. **The real defect: the Windows framebuffer is never painted.** At N=600 the
   instrumented `PortScreen::dumpBmp` reports:

       LINUX   N=600: fbsum=7119d3bf4a1709cc copyCalls=22 copyBytes=1329114  -> 071055dd…
       WINDOWS N=600: fbsum=0000000000000000 copyCalls=0  copyBytes=0        -> 295b821d…

   `PortScreen::copyRectToScreen` is called 0 times on Windows, so the 320×200
   CLUT8 `_active` surface stays zeroed and the BMP is a flat frame. The engine
   path that should paint it is the prologue intro: `LoLEngine::processPrologue`
   (`sequences_lol.cpp:35`) → `showIntro()` (`:233`) runs the `LOLINTRO.TIM`
   script in a `while (!_tim->finished() && !shouldQuit() && !skipFlag())` loop
   (`:261`) whose body does `_tim->exec` + `checkedPageUpdate(8,4)` +
   `updateScreen`. The intro paints through WSA movies (`cmd_initWSA` →
   `initAnimStruct` → `WSAMovie_v2::open`) into page 8.

   Instrumented measurement on Windows: `LOLINTRO.TIM` loads (non-null), but
   the loop is **entered with `shouldQuit()` already true** —
   `[C014] showIntro loop-enter finished=0 shouldQuit=1 skipFlag=0` — and
   executes **zero iterations** (no loop-body print ever appears; no
   `initAnimStruct` print ever appears, i.e. no intro WSA is even looked for).
   On Linux the same loop runs (~600 iterations): `WESTWOOD.WSA`/`SUNRISE.WSA`
   `exists=1 opened=1`, page 8 changes every 100 iterations, 22 copies reach
   the framebuffer. So on Windows the intro is skipped entirely and nothing is
   ever copied to the screen — hence the blank `295b821d…` at every limit.

   `shouldQuit()` is true at that point solely because `eventQuit=1`
   (`DefaultEventManager` already processed an `EVENT_QUIT`), which
   `PortEventSource` delivers once `_quit` is set — and `_quit` is set by
   `framePresented()` at `frames >= frameLimit` (600). So on Windows the 600
   frames are already spent (and the quit already latched) by the time the
   intro loop is entered; on Linux they are spent INSIDE the intro loop, which
   is what paints the frames. The frame-limit trace order under wine64 places
   `frameLimit reached frames=600` / `EVENT_QUIT` before `processPrologue`'s
   save-scan print, i.e. the 600 presents happen before the intro loop runs —
   but wine64 reorders stderr even with `setvbuf(_IONBF)`, so the exact caller
   of those early `framePresented()` calls is NOT yet pinned (see next steps).

## The numbers

| what | expected | measured |
|------|----------|----------|
| committed Makefile `0614999`, Windows build | links | **rc=2, `undefined reference to g_WINDOWS_type`** |
| fixed Makefile, Windows build (`PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32`) | rc=0 | **rc=0**, `windows.o` compiled, link `-lz -lwinmm` |
| fixed Makefile, Linux build (`make -j32`) | rc=0 | rc=0 (Linux sources/flags untouched by the fix) |
| Linux N=600 sha256 | `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376` | equal (baseline reproduced) |
| Windows N=600 sha256 | `071055dd…` (= Linux) | **`295b821d…` — NOT equal** |
| Windows N=100 / 600 sha256 | frame per limit | `295b821d…` at both (the same blank frame) |
| Windows N=1200 sha256 | `295b821d…` (= Linux N=1200) | `295b821d…` equal (both blank/frozen there) |
| Linux N=600 framebuffer | painted | `copyCalls=22 copyBytes=1329114 fbsum=7119d3bf4a1709cc` |
| Windows N=600 framebuffer | painted | **`copyCalls=0 copyBytes=0 fbsum=0000000000000000`** |
| Windows `showIntro` TIM loop | runs ~600 iters, paints | **0 iterations** (`loop-enter finished=0 shouldQuit=1 skipFlag=0`) |
| Linux `showIntro` TIM loop | runs, paints | runs; `WESTWOOD.WSA`/`SUNRISE.WSA` `exists=1 opened=1`; page8 changes |
| Windows frame-limit path at N=600 | fires like Linux | fires: `frames=600 -> _quit`, `EVENT_QUIT`, `dumpBmp screenshotTaken=1`, `runGame code=0 frames=602` |
| Windows virtualMillis at N=600 | = Linux | `10416` vs Linux `14960` (different engine path, a symptom not the cause) |

## The commands that reproduce

    # tree: copy of the worktree on the kit (instrumented shim/engine kept in /tmp/instr, NOT in the repo)
    rm -rf /tmp/pl/C014/src && mkdir -p /tmp/pl/C014/src
    tar czf - port README.md docs | ssh llmhost1 'tar xzf - -C /tmp/pl/C014/src'
    # the two builds
    ssh llmhost1 'cd /tmp/pl/C014/src/port && make -j32'                                   # Linux  rc=0
    ssh llmhost1 'cd /tmp/pl/C014/src/port && make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32'   # Windows rc=0 (with the fix)
    # the runs (kit data, read-only)
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && /tmp/pl/C014/src/port/build/bin/lolport \
      --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C014/lin600.bmp'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all \
      wine64 /tmp/pl/C014/src/port/build-win/bin/lolport.exe \
      --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C014/win600.bmp'
    sha256sum /tmp/pl/C014/lin600.bmp /tmp/pl/C014/win600.bmp   # 071055dd… vs 295b821d…

## The files changed

- `port/Makefile` — the Windows source set restored to the configuration that
  links (per-file MIDI excludes, `windows.cpp` kept, `-lz -lwinmm`). This is
  the only repository file changed on the branch (commit `d6f79c51`).
- No `port/src` file is changed on the branch. The `[C014]` instrumentation
  (`main.cpp`, `system.h/.cpp`, `engine.cpp`, `lol.cpp`, `script_tim.cpp`,
  `sequences_lol.cpp`) lives only in the sandbox `/tmp/instr` and the kit
  `/tmp/pl/C014/src`; it is diagnostic, not delivered.

## The verdict / the finding

The committed Makefile could not build the Windows oracle at all; that is fixed
and verified (rc=0, links, runs under wine64). With it building, the frame
parity still fails, and the card's stated cause is disproved: the Windows
engine does NOT leave `runGame()` early and the frame-limit dump DOES fire on
both platforms. The parity fails because **the Windows engine paints nothing**
(`copyRectToScreen=0`, framebuffer sum 0): the prologue intro loop
(`showIntro`, `sequences_lol.cpp:261`) is entered with `shouldQuit()` already
true and runs zero iterations, so the `LOLINTRO.TIM`/WSA intro is never
rendered and the screen stays blank (`295b821d…` at every limit). On Linux the
same loop runs and paints (`071055dd…` at N=600).

So the open finding is narrowed from "the engine exits early" to "**the frame
limit is reached before the intro loop gets to run on Windows**": the 600
presents are already spent (and `EVENT_QUIT`/`shouldQuit` latched) when
`showIntro`'s loop is entered. The exact caller that spends those 600 frames
before `processPrologue` on Windows is not yet identified.

## Open questions and next steps

1. **Why are the 600 frames already presented when `showIntro`'s loop is
   entered on Windows?** Next step: instrument `PortEventSource::framePresented`
   (or `PortScreen::updateScreen`) to print a backtrace/counter of its callers
   before `processPrologue`, and compare the first-600-frame call site between
   the Linux and the wine64 run. Suspects: an engine-init / virtual-clock
   startup path that presents frames on Windows but not on Linux, or the
   `PortEventSource` virtual-tick init under `_WIN32` (QueryPerformanceCounter)
   letting `_frames` run away before the first real present.
2. The fix, once (1) is known, belongs in `port/` (the shim), per the card's
   scope. The Linux frames must not move (N=600 `071055dd…`, N=1200
   `295b821d…`) — the Linux baseline is reproduced by the current branch.
3. The push: the GitHub push from the sandbox is refused (no key); the branch
   is pushed to the gitea `http://192.168.10.6:3000/vaskes/LOL.git` — said here
   per the card.
4. wine64 reorders stderr even with `setvbuf(_IONBF)`; a reliable trace needs a
   log file written by the instrumented build, not stderr.