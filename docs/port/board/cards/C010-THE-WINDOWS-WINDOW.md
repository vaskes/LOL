# C010 — The Windows window: --interactive on Win32 (the frame, the keyboard, the mouse)

Lane: work
Area: D host
Status: backlog (after C009)
Card date: 2026-12-17, base commit: 6d77438e (main after R007)

## Goal

The interactive window of the Windows host: `lolcore.exe --interactive` opens a Win32
window that shows the screen of the game, and the keyboard and the mouse of the window
become the events of the game (`Event` / `KeyCode` of `lolcore/host/lol_host.h`),
exactly as the X11 window of `host/linux` does. The interactive run writes the same
screenshot as the headless run of the same scenario.

## Read first (only this)

- docs/port/board/README.md, docs/port/context/10-KIT-RECIPES.md
- docs/port/notes/W42.80-THE-WINDOWS-BUILD.md, docs/port/board/cards/C009-THE-WINDOWS-HOST-HEADLESS.md
- `host/linux/lol_x11_linux.cpp` + `.h` (the model: X11Window, the key table, the mouse,
  the cursor, present())
- the parts of `host/linux/lol_host_linux.cpp` that call the window: presentToWindow,
  showMouse/replaceCursor/warpMouse/getMousePos, pollEvent/pump,
  setWindowSize/`--window`, content scale, `--no-wide`
- `host/windows/lol_host_windows.h` + `.cpp` and `host/windows/lol_main.cpp` (your C009 files)

## What to change (branch card/C010)

- `host/windows/lol_win32_windows.cpp` + `.h` — the port of `lol_x11_linux.cpp`:
  * the window: `RegisterClassExW` + `CreateWindowExW` (a normal overlapped window,
    title e.g. `Lands of Lore`), client area of `--window=WxH` (default 320x200),
    restored on `WM_PAINT` with `StretchDIBits` from a 32bpp BGRA DIB built from the
    surface (the true-colour path) or the 8-bit palette path; the nearest-neighbour
    content scale (`--content-scale=4` draws the 4x picture at 1:1 or scaled to the
    window: keep the X11 rule — read it in `lol_x11_linux.cpp` and copy it);
  * the input: `WM_KEYDOWN`/`WM_KEYUP` (with the `lVKey`, the repeat flag),
    `WM_CHAR` if the X11 code uses characters, the modifiers (Shift/Ctrl/Alt), the
    ASCII of the printable keys and the F1..F12/arrows/Home/End/PageUp/PageDown/Keypad
    mapping to the `KeyCode` values of `lol_host.h`; `WM_MOUSEMOVE`,
    `WM_LBUTTONDOWN/UP`, `WM_RBUTTONDOWN/UP`, `WM_MBUTTONDOWN/UP`,
    `WM_MOUSEWHEEL` → `kEventMouseMove/MouseDown/MouseUp/RightMouseDown/RightMouseUp/
    Middle.../WheelUp/WheelDown`; the coordinates into the game's 320x200 space
    (the same rule as X11: the client point scaled by the content scale, when the
    surface is the 4x picture the game space is 1280x800 with `--content-scale=4`:
    copy the X11 rule);
  * the cursor: `replaceCursor`/`showMouse` (`SetCursor`/`ShowCursor` or
    `SetCursorPos`/`warpMouse`), the pointer captured nothing;
  * `WM_CLOSE` → `kEventQuit` (and the loop ends cleanly, rc=0);
  * the pump: `PeekMessage`/`TranslateMessage`/`DispatchMessage` called from the
    host's `pollEvent` every iteration (the X11 pump is the model);
  * a timer/repaint interval as the X11 present throttle (the same
    `kPresentIntervalMs` rule: do not present on every iteration).
- Wire it: `WindowsHost` creates the window when `--interactive`; `lol_main.cpp`
  accepts `--interactive` and `--window=WxH` as Linux does; remove the C009
  "not built yet" branch.
- No new dependencies (user32/gdi32, already in the Win32 link of the cross compiler:
  check whether `-lgdi32 -luser32` must be added to LDFLAGS — the MinGW specs link
  them by default; say it in the report). Do NOT touch `host/linux/*`, the core,
  the mixer (C011).

## Recipe (the kit; the window under Xvfb)

    cd <worktree root>
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C010/src && mkdir -p /tmp/pl/C010/src && tar xzf - -C /tmp/pl/C010/src'
    ssh llmhost1 'cd /tmp/pl/C010/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 all 2>&1 | tail -4'
    ssh llmhost1 'cd /tmp/pl/C010/src && make -f lolcore/Makefile BUILD=build-lin -j8 all 2>&1 | tail -3'
    # scenario A (the menu, headless and interactive, the same flags + --interactive + --window=1280x800)
    #   under xvfb:  WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all xvfb-run -a wine64 .../lolcore.exe --interactive ...
    #   NOTE: the interactive run must quit by itself: --quit-iterations=1500 --screenshot-iteration=1200
    #   check the screenshot of the interactive run equals the headless one (sha256)
    ssh llmhost1 'sha256sum /tmp/pl/C010/*.bmp'
    # two interactive runs in a row (no hang, rc=0 each)

## Acceptance (numbers)

- the build rc=0; `lolcore.exe` `PE32+ ... x86-64`; the DLL list as in C009 (system only);
- under `xvfb-run -a wine64`: the interactive run of scenario A (menu, 1500 iterations,
  screenshot at 1200) exits rc=0 in the budget and writes the BMP; the sha256 of the
  interactive screenshot EQUALS the headless screenshot of the same scenario and the
  Linux one (1280x800, 3072054 bytes);
- a second interactive run: rc=0 again (no hang, the window closes on `WM_CLOSE`/
  `--quit-iterations`);
- the headless runs of C009 still equal the Linux ones (regression: scenario A sha);
- `git diff --stat`: `host/windows/lol_win32_windows.*`, `host/windows/lol_host_windows.*`,
  `host/windows/lol_main.cpp`, `lolcore/Makefile` only.

## Do not touch

- host/linux, the core, the mixer/audio (C011), tools/, port/, the game data, the kit
  tree's `lolcore/`/`host/`/`build-x4/`; saves read only (copies to `/tmp/pl/C010`);
- the board; no game images/screenshots/saves in the repository (numbers only); never
  push main, never merge.

## Deliverable

- branch `card/C010` pushed to origin (gitea if GitHub is refused in the sandbox);
- `docs/port/board/reports/C010-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
