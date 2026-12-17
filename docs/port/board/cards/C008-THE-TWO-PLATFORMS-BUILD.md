# C008 — The two platforms: the build takes PLATFORM=windows and the core compiles for Windows

Lane: work
Area: D host / E build
Status: backlog
Card date: 2026-12-17, base commit: 6d77438e (main after R007)

## Goal

The build of the port takes a platform: Linux (the test environment, unchanged) and
Windows (x86_64, MinGW-w64). The core of `lolcore` (platform, data, game, lua) compiles
for Windows with the cross compiler, and a target `core` builds it without the host.

## Read first (only this)

- docs/port/board/README.md
- docs/port/context/10-KIT-RECIPES.md (the ssh to the kit, the layout)
- docs/port/context/00-PORT-MAP.md
- `lolcore/Makefile` (all of it, 227 lines)
- docs/port/notes/W42.80-THE-WINDOWS-BUILD.md (the story, the toolchain, the probe)

## Facts (measured on the kit by the architect, 2026-12-17)

- Toolchain on the kit: `x86_64-w64-mingw32-g++` (GCC) 13-win32, `x86_64-w64-mingw32-gcc`,
  `libz-mingw-w64-dev` 1.3.1 (`/usr/x86_64-w64-mingw32/include/zlib.h`,
  `/usr/x86_64-w64-mingw32/lib/libz.a`), `wine64` 10.0 (`WINEPREFIX=/tmp/pl/wineprefix`).
- Probe of the core with `x86_64-w64-mingw32-g++ -std=c++17 -O1 -w -I lolcore
  -DENABLE_KYRA=1 -DENABLE_KYRA1=1 -DENABLE_LOL=1 -c`: **77 of 77** core .cpp compile
  (5 platform + 23 data + 49 game) once `zlib.h` is there; the Lua 26 C files compile
  with `x86_64-w64-mingw32-gcc -std=c99 -O1 -w -c`: **26 of 26**.
- The 7 `lolcore/tools/*.cpp` are NOT part of the build (two of them want
  `emc_stubs.h`) — leave them out.
- The core has no POSIX header; the only POSIX libc call is `strcasecmp`
  (`lolcore/data/lol_decomposed_archive.cpp:123`,
  `lolcore/game/script/script_tim.cpp:902,904,922`), MinGW provides it.
- `lolcore/Makefile` today: `HOST_SRCS := host/linux/*.cpp` (7 files),
  `X11_CFLAGS/LIBS := $(shell pkg-config --cflags/--libs x11)`,
  `ifneq ($(X11_LIBS),) CXXFLAGS += -DLOLCORE_HAVE_X11=1 ...`, `LDLIBS ?= -lz -lm`,
  `all: independence $(TARGET)`, `TARGET := $(BINDIR)/lolcore`.
- The kit's tree `/home/vaskes/loltest/LOL` has `build-x4/bin/lolcore` (the Linux
  build of the current runtime) and the game data (`game/`, `port/data/`,
  `docs/port/scripts/`). Never overwrite the kit's `lolcore/` or `host/`: build a
  private copy in `/tmp/pl/C008/src`.

## What to change (branch card/C008)

Only `lolcore/Makefile` (plus a #ifdef _WIN32 fix in a core source ONLY if a real
MinGW error appears — expected: none; say so in the report).

- `PLATFORM ?= linux`, `CROSS ?=`. When `PLATFORM=windows`:
  * `CXX := $(CROSS)g++` and `CC := $(CROSS)gcc` (unless the user overrode CXX/CC);
  * `HOST_DIR := host/windows` (no host sources there yet — empty list with a
    comment "C009 brings host/windows"; do not create host/windows here);
  * no X11 pkg-config block (`LOLCORE_HAVE_X11` must not be defined);
  * `TARGET := $(BINDIR)/lolcore.exe`;
  * link static: `LDFLAGS += -static -static-libgcc -static-libstdc++`;
  * `LDLIBS ?= -lz -lm` (the cross g++ finds `libz.a` in its sysroot; verify);
  * an optional `-DWIN32 -D_WIN32_WINNT=0x0A00` if a core file needs it (probe: none).
- Source lists: keep the four lists (`PLATFORM_SRCS`, `DATA_SRCS`, `CORE_SRCS`,
  `GAME_SRCS`) and `LUA_OBJS`; add a target `core` that builds
  `$(OBJS) $(LUA_OBJS)` of the core without `$(HOST_SRCS)` (i.e. the objects of the
  four lists + Lua — the variable names must not depend on the host: today `OBJS`
  includes `HOST_SRCS`, so split `CORE_OBJS` from `HOST_OBJS`). `all` stays
  `independence $(TARGET)`.
- `PLATFORM=linux` is the default and its flags stay exactly as today: the Linux tree
  must build and behave as before.
- Do NOT create `host/windows` (C009), do NOT change `host/linux/*` or the core
  logic, do NOT touch `port/` or the data.

## Recipe (the kit; the worktree root as the source)

    cd <worktree root>                         # your card/C008 worktree
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C008/src && mkdir -p /tmp/pl/C008/src && tar xzf - -C /tmp/pl/C008/src'
    ssh llmhost1 'cd /tmp/pl/C008/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 core 2>&1 | tail -6'
    ssh llmhost1 'cd /tmp/pl/C008/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 core 2>&1 | tail -3'
    ssh llmhost1 'cd /tmp/pl/C008/src && make -f lolcore/Makefile BUILD=build-lin -j8 all 2>&1 | tail -4'
    ssh llmhost1 'cd /tmp/pl/C008/src && find build-win/obj -name "*.o" | wc -l'
    ssh llmhost1 'cd /tmp/pl/C008/src && x86_64-w64-mingw32-objdump -f $(find build-win/obj -name "lol_png*.o" | head -1) | head -3'
    # Linux smoke: the fresh binary, the kit's data as cwd
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && /tmp/pl/C008/src/build-lin/bin/lolcore --path=. --lang=en --virtual-clock --quit-frames=60 2>&1 | tail -3'

Keep the tree' s `host/linux` in the private copy (tar includes `host`); `host` holds
`host/linux` at the tree root, not under `lolcore/`.

## Acceptance (numbers)

- `make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 core`
  ends rc=0: 79 .o core + 26 .o lua = **105** objects under `build-win/obj`, 0 errors;
  the last lines of the log (the first text of this card said 103: the probe counted
  only platform 5 + data 23 + game 49 and missed the two platform-neutral `CORE_SRCS`
  `lolcore/host/lol_debugger.cpp`, `lol_surface.cpp` — C008 report finding 1);
- the object file format: `pe-x86-64` (objdump -f, the first lines);
- a second `core` run: 0 compiled files (up to date);
- Linux regression: `make -f lolcore/Makefile BUILD=build-lin -j8 all` rc=0; the fresh
  `build-lin/bin/lolcore` runs headless 60 frames rc=0 (the log tail: the last
  `log: iteration ... frame ...` lines); a 600-frame menu run with
  `--screenshot` gives a sha256 equal to the kit's `build-x4/bin/lolcore` for the
  same flags (same `--path=. --lang=en --virtual-clock --no-wide`); if the two frames
  differ, stop and report — do not accept a diff;
- `git diff --stat`: `lolcore/Makefile` only (or list the #ifdef fix with its reason);
  the `independence` gate still runs on `all` and passes.

## Do not touch

- host/linux, host/windows (not yet), the core logic, tools/, port/, the game data;
- `saves/lol.100..119` — read only, copies to `/tmp/pl/C008`; the kit tree's
  `lolcore/`, `host/`, `build-x4/`;
- the board (BOARD.md is the architect's); no game images/screenshots/saves in the
  repository (numbers only); never push main, never merge.

## Deliverable

- branch `card/C008` pushed to origin (if the GitHub push is blocked in the sandbox,
  push to the gitea `http://192.168.10.6:3000/vaskes/LOL.git` and say so in the report);
- `docs/port/board/reports/C008-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
