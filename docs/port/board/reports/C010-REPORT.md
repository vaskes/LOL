# C010 — the report

Status: delivered
Branch: card/C010, commit 1ae66b48 (code) + the report commit
Date: 2026-12-17
Base: origin/main 5e557838 (the main after C009)

## What was done

The Win32 window of the Windows host: `--interactive` opens a window that
shows the frame of the game, and the keyboard and the mouse of the window
become the events of the game, exactly as the X11 window of `host/linux`
does. The interactive run writes the same screenshot as the headless run
of the same scenario.

- `host/windows/lol_win32_windows.h` + `.cpp` (new): `Win32Window`, the
  port of `host/linux/lol_x11_linux.cpp`, rule for rule:
  * the window: `RegisterClassExW` + `CreateWindowExW` (an overlapped
    window, the title `Lands of Lore`, the client area of `--window=WxH`,
    default 320x200 — the frame of the window is added around the client
    area with `AdjustWindowRectEx`); `WM_PAINT` restores the picture with
    `StretchDIBits` from a 32bpp BGRA DIB (`BI_RGB`, top-down) built from
    the surface: the true-colour path packs RGBA into 0xAARRGGBB, the
    8-bit path resolves through the palette; the nearest-neighbour scale
    is the X11 rule of `present()` copied (the int64 rectangle of every
    game pixel); `WM_SIZE` rescales and presents with force (the
    `ConfigureNotify` of X11).
  * the input: `WM_KEYDOWN`/`WM_KEYUP` (`lVKey`, the repeat flag is not
    told apart — the X11 window does not tell the auto-repeat apart
    either), the modifiers from `GetKeyState` (Shift/Ctrl/Alt/Win), the
    ASCII of the printable keys (`code < 128 ? code : 0`, the X11 rule),
    and the key table of `mapXKey` key by key in `mapWinKey` (the
    letters and the digits carry the code of their character — there is
    no `VK_0` in Win32: `'0'..'9'` and `'A'..'Z'` are the VK codes;
    `VK_OEM_*` for the punctuation with the shift forms `>` `<` `:`;
    `VK_NUMPAD0..9`, `VK_ADD`, `VK_SUBTRACT`, `VK_DECIMAL`,
    `VK_SEPARATOR` for the pad; `VK_PRIOR`/`VK_NEXT` for PageUp/PageDown;
    F1..F12). `WM_MOUSEMOVE`, `WM_LBUTTONDOWN/UP`, `WM_RBUTTONDOWN/UP`,
    `WM_MBUTTONDOWN/UP`, `WM_MOUSEWHEEL` → `kEventMouseMove/MouseDown/
    MouseUp/RightMouseDown/RightMouseUp/Middle.../WheelUp/WheelDown`
    (the wheel has no X11 counterpart: the game knows the events). The
    coordinates are the X11 rule: the client point scaled by the frame,
    divided by the content scale, minus the origin of the field
    (`gameOriginY`/`gameOriginX`), then `warpMouse` + `pushEvent`.
  * the cursor: `setCursor` keeps the shape, `applyCursor` makes it at
    the scale of the frame times the content scale (the X11 rule) — a
    colour icon (`CreateIconIndirect`: a 32bpp DIB for the colour with
    the palette colours, a 1bpp mask for the transparent key colour),
    shown through `WM_SETCURSOR`; the pointer captures nothing.
    `showMouse` stores the flag and calls `ShowCursor` when the window
    is open.
  * `WM_CLOSE` → `kEventQuit` + `quitGame()` (the `WM_DELETE_WINDOW` of
    X11), then `DestroyWindow`.
  * the pump: `PeekMessage`/`TranslateMessage`/`DispatchMessage` in
    `Win32Window::pump`, called from the `pollEvent` of the host (and
    from `delayMillis` during a wall-clock wait, as Linux does).
- `host/windows/lol_host_windows.h` + `.cpp`: `WindowsHost` gains the
  window: `openWindow`/`windowOpen`/`presentToWindow`/`paletteChanged`
  (the mirror of `LinuxHost`), the present throttle `kPresentIntervalMs
  = 16` (the window is shown once in 16 ms at most, force on uncover and
  resize), the present in `updateScreen`/`pollEvent`/`initGraphics`, the
  pump in `pollEvent` (queue empty) and in `delayMillis`, `replaceCursor`
  forwarded to the window, the destructor closes the window and prints
  the same line as Linux (`the window was shown N times for M frames`).
- `host/windows/lol_main.cpp`: the C009 `--interactive: not built yet`
  branch is replaced by the Linux wiring — `host.openWindow(windowWidth,
  windowHeight, "Lands of Lore", error)`, rc 2 when the window cannot be
  opened; `--window=WxH` (default 320x200) was already parsed.
- `lolcore/Makefile`: `LDLIBS += -luser32 -lgdi32` inside the
  `PLATFORM=windows` block, nothing else. The measured reason: the MinGW
  spec links `-ladvapi32 -lshell32 -luser32 -lkernel32` by default
  (`-dumpspecs`, `*lib`), so user32 was already there, but **gdi32 is
  not** (it comes in with `-mwindows` only): `StretchDIBits` and
  `CreateDIBSection` need it and the link asked for it. The Linux build
  is untouched (`ifneq ($(PLATFORM),windows)` guards the X11 block; the
  added line is inside the windows block only).

## The numbers

All measured on the kit (llmhost1) in `/tmp/pl/C010/`, 2026-12-17; the
data is the kit tree `/home/vaskes/loltest/LOL` as cwd,
`LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`; the save is the
copy `/tmp/pl/C010/sv/lol.000` of `saves/lol.101`. Scenario A: the menu,
1500 iterations, screenshot at 1200, `--virtual-clock --no-wide
--content-scale=4`.

| what | expected | measured |
|------|----------|----------|
| win build `all` | rc=0 | rc=0 (after 3 compile fixes, see findings); `build-win/bin/lolcore.exe` 41599695 bytes (C009: 41384472) |
| `file lolcore.exe` | PE32+ x86-64 | `PE32+ executable for MS Windows 5.02 (console), x86-64, 18 sections` |
| DLL imports | system DLLs only | `GDI32.dll`, `KERNEL32.dll`, `msvcrt.dll`, `USER32.dll` — no `libstdc++-6.dll`, no `libgcc_s_*.dll` (GDI32/USER32 are new with the window; C009 had KERNEL32 + msvcrt) |
| lin build `all` | rc=0 | rc=0; `build-lin/bin/lolcore` 28416304 bytes (same as C009) |
| A headless wine (the C009 regression) | sha `43f0ff1d…`, 3072054 bytes | rc=0; `43f0ff1d6de7ed5cae0e9fd7c1c19ff440166b3cf742163fa3308b9bf4a760dc`, 3072054 bytes — reconfirmed |
| A linux, the same sources | sha `43f0ff1d…` | rc=0; the same sha, 3072054 bytes |
| A interactive wine under `xvfb-run -a`, run 1 | rc=0, the sha equal | rc=0 in 18 s; `A_int.bmp` `43f0ff1d…`, 3072054 bytes |
| A interactive, run 2 (no hang) | rc=0 | rc=0 in 17 s; `A_int2.bmp` the same sha |
| the window shown | — | `lolcore: the window was shown 451 times for 1012 frames` (the 16 ms throttle) |
| `--interactive` | the window, not rc 2 | the window opens; the C009 message is gone |
| `git diff --stat` vs origin/main | the card's files only | 6 files, 936 insertions, 29 deletions: `host/windows/lol_win32_windows.{h,cpp}` (new, 79 + 690), `lol_host_windows.{h,cpp}` (57 + 112), `lol_main.cpp` (22), `lolcore/Makefile` (5) |

The push to GitHub was refused in the sandbox (no github.com entry in the
credentials file, as in C009): the branch is pushed to
`http://192.168.10.6:3000/vaskes/LOL.git` (`card/C010`, new branch).

## The commands that reproduce

    cd <worktree root>                                # the card/C010 worktree
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C010/src && mkdir -p /tmp/pl/C010/src && tar xzf - -C /tmp/pl/C010/src'
    ssh llmhost1 'cd /tmp/pl/C010/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 all'
    ssh llmhost1 'cd /tmp/pl/C010/src && make -f lolcore/Makefile BUILD=build-lin -j8 all'
    ssh llmhost1 'mkdir -p /tmp/pl/C010/sv && cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C010/sv/lol.000'
    # scenario A (the menu), headless wine and linux, from the kit tree as cwd:
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C010/src/build-win/bin/lolcore.exe \
      --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --saves=/tmp/pl/C010/sv \
      --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/C010/A_win_headless.bmp; echo $?'
    # the same with build-lin/bin/lolcore -> A_lin.bmp
    # scenario A interactive, twice in a row, under Xvfb:
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all xvfb-run -a wine64 /tmp/pl/C010/src/build-win/bin/lolcore.exe \
      --interactive --window=1280x800 \
      --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --saves=/tmp/pl/C010/sv \
      --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/C010/A_int.bmp; echo $?'
    ssh llmhost1 'sha256sum /tmp/pl/C010/A_int.bmp /tmp/pl/C010/A_int2.bmp /tmp/pl/C010/A_win_headless.bmp /tmp/pl/C010/A_lin.bmp'
    ssh llmhost1 'file /tmp/pl/C010/src/build-win/bin/lolcore.exe && x86_64-w64-mingw32-objdump -p /tmp/pl/C010/src/build-win/bin/lolcore.exe | grep "DLL Name"'

## The files changed

    host/windows/lol_win32_windows.h       (new,   79 lines)
    host/windows/lol_win32_windows.cpp     (new,  690)
    host/windows/lol_host_windows.h        (  +57/-…)
    host/windows/lol_host_windows.cpp      ( +112/-…)
    host/windows/lol_main.cpp              (  +22/-…)
    lolcore/Makefile                       (   +5: LDLIBS += -luser32 -lgdi32, windows block only)

Nothing else: `host/linux`, the core, the mixer (`lol_mixer_windows.cpp`
is C011's), `tools/`, `port/`, the data, the board — untouched.

## The verdict / the finding

The card passes: the interactive run under `xvfb-run wine64` exits rc=0
twice in a row (18 s, 17 s), the window shows and closes cleanly (the
451 presents of 1012 frames are the 16 ms throttle), and the screenshot
of the interactive run is byte-identical (`43f0ff1d…`, 3072054 bytes) to
the headless wine run, to the linux build of the same sources, and to the
C009 scenario A. The headless runs are unregressed (the same sha as
C009). The exe is a static PE32+ with system DLL imports only.

Findings (all of them compile-level, none changes a frame):

1. **There is no `VK_0`..`VK_9` and no `VK_A`..`VK_Z` in Win32**: the VK
   codes of the digit and letter keys are the ASCII literals `'0'..'9'`
   and `'A'..'Z'` (0x30..0x39, 0x41..0x5A). The key table uses them.
2. **`IDC_ARROW` is `LPSTR` in the non-UNICODE build** of the MinGW
   headers: `LoadCursorW` needs the `(LPCWSTR)` cast (the documented
   form: a resource id is the same bits in both widths).
3. **`BITMAPINFOHEADER*` does not convert to `BITMAPINFO*` in C++**
   (it does in C): the explicit cast is in `blit()` and in the two
   `CreateDIBSection` calls.
4. **The numeric pad in the navigation mode cannot be told apart from
   the arrow keys** on Win32: with Num Lock off the pad sends the very
   VK/scan codes of the arrows (X11 has separate keysyms `XK_KP_Left`
   etc., which is why the X11 code translates them). The game knows both
   forms (`kKeyKp4`, `kKeyKp8`, …), so with Num Lock on the pad sends
   `VK_NUMPADn` → `kKeyKp*` and with Num Lock off the pad acts as the
   arrows; no key of the game is lost, but the pad-as-arrows and the
   arrows-as-pad are the same event here.
5. **The cursor keeps its colours** (a colour icon from the palette of
   the game, the key colour transparent); X11 on the kit display can
   show only the two-colour silhouette, so the X11 code drops the
   colours. The hot spot grows with the scale, as in X11.
6. The `PAL: the window shows` trace of the window prints the packed
   0xAARRGGBB pixels with `%08X`; the X11 trace prints the same values
   with `%02X` (which prints all the hex digits anyway). Cosmetic.
7. The wine log ends with `X connection to :99 broken (explicit kill or
   server shutdown)` — the shutdown of `xvfb-run`, not a failure. The
   CRLF of the wine console (finding 2 of C009) still applies.

## Open questions and next steps

- C011: the device (WASAPI or winmm), the mixing thread and
  `--dump-audio` — `lol_mixer_windows.cpp` was not touched here.
- The keyboard and the mouse of the window are implemented per the X11
  rule but were not exercised by a scenario (scenario A takes no input);
  a click scenario under Xvfb (xte or the like) would be the next check.
- The branch sits on gitea (`card/C010`); the GitHub push needs
  credentials the sandbox does not hold (as in C009). The architect
  mirrors it or the stand pushes the bundle.