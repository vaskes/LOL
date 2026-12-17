# C008 — the report

Status: delivered
Branch: card/C008, commit b208e333 (lolcore/Makefile); the report commit follows on the same branch
Date: 2026-12-17

## What was done

`lolcore/Makefile` now takes a platform. `PLATFORM ?= linux` (the default, the test
environment) and `PLATFORM=windows` (the x86_64 MinGW-w64 cross build, `CROSS` is the
prefix of the cross compiler). Only `lolcore/Makefile` changed; no core source needed an
`#ifdef _WIN32` fix (none was expected and none appeared — 0 source errors).

- `PLATFORM` / `CROSS` added. For `windows`: the cross compiler (`$(CROSS)g++`,
  `$(CROSS)gcc`) is used unless the user gave their own `CXX`/`CC`; `HOST_DIR :=
  host/windows`; no X11 `pkg-config` block (so `LOLCORE_HAVE_X11` is not defined);
  `TARGET := $(BINDIR)/lolcore.exe`; the link is static
  (`-static -static-libgcc -static-libstdc++`); `LDLIBS ?= -lz -lm` (the cross `g++`
  finds `libz.a` in its sysroot). The optional `-DWIN32 -D_WIN32_WINNT` was NOT added
  (the card's probe: no core file needs it).
- The host directory switch: `HOST_DIR` is `host/windows` for windows and `host/linux`
  otherwise; `HOST_SRCS := $(wildcard $(HOST_DIR)/*.cpp)`. `host/windows` has no sources
  yet (C009 brings them), so its list is empty here; `host/windows` was NOT created.
- The objects are split so the names do not depend on the host: `CORE_OBJS` (the four
  lists — `PLATFORM_SRCS`, `DATA_SRCS`, `CORE_SRCS`, `GAME_SRCS`) from `HOST_OBJS`
  (`HOST_SRCS`); `OBJS := $(CORE_OBJS) $(HOST_OBJS)` for the link. A `core` target builds
  `$(CORE_OBJS) $(LUA_OBJS)` — the core without the host. `all` stays `independence
  $(TARGET)`.
- `PLATFORM=linux` is the default and its flags are byte-for-byte as today: the dry-run
  shows the same `-I host/linux`, the same `-DLOLCORE_HAVE_X11=1`, the same object order
  and the same link line (`-lz -lm -lX11`), and the 600-frame parity run below is
  byte-identical to the kit's `build-x4`.

## The numbers

Toolchain measured on the kit: `x86_64-w64-mingw32-g++` / `-gcc` (GCC) 13-win32, GNU
objdump (Binutils) 2.45.90, GNU Make 4.4.1, `/usr/x86_64-w64-mingw32/lib/libz.a` present
(132914 bytes), wine 10.0.

| what | expected | measured |
|------|----------|----------|
| win `core` build rc | 0 | 0 |
| win `core` objects under `build-win/obj` | card: 103 (77 core + 26 lua) | **105 (79 core .cpp + 26 lua C)** — see the finding |
| core .cpp objects | card: 77 | 79 (5 platform + 23 data + 2 `CORE_SRCS` + 49 game) |
| lua C objects | 26 | 26 (32 in the tree − 6 `LUA_SKIP`) |
| object file format | pe-x86-64 | pe-x86-64 for all 105 (objdump -f; 0 non-PE) |
| source errors | 0 | 0 (the one `error` grep hit is the function name `ReadSaveHeaderError` in a compiler context note) |
| `#ifdef _WIN32` fixes | none expected | none needed |
| second `core` run | up to date | `make: Nothing to be done for 'core'.`, 0 compile commands |
| linux `all` rc | 0 | 0 |
| linux compiles | — | 112 (86 .cpp + 26 C); fresh binary 28416304 bytes |
| independence gate on `all` | runs, passes | runs, passes: "no framework include, no framework namespace" |
| 60-frame headless smoke rc | 0 | 0 |
| 600-frame menu screenshot sha256 (fresh vs kit `build-x4`) | equal | equal: `ac879725451fe4ec717e920f8881dd5fcf8af67db393c3d69b3ff6c660439de2` (both 192054 bytes) |
| `git diff --stat` vs origin/main | `lolcore/Makefile` only | `lolcore/Makefile` only (+58 / −15) |
| branch push | GitHub | **gitea** — GitHub push is blocked in the sandbox (no GitHub credential); see the finding |

## The commands that reproduce

    cd /workspace/wt-C008
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C008/src && mkdir -p /tmp/pl/C008/src && tar xzf - -C /tmp/pl/C008/src'
    ssh llmhost1 'cd /tmp/pl/C008/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 core 2>&1 | tail -6'
    ssh llmhost1 'cd /tmp/pl/C008/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 core 2>&1 | tail -3'
    ssh llmhost1 'cd /tmp/pl/C008/src && make -f lolcore/Makefile BUILD=build-lin -j8 all 2>&1 | tail -4'
    ssh llmhost1 'cd /tmp/pl/C008/src && find build-win/obj -name "*.o" | wc -l'
    ssh llmhost1 'cd /tmp/pl/C008/src && x86_64-w64-mingw32-objdump -f $(find build-win/obj -name "lol_png*.o" | head -1) | head -3'
    # Linux smoke (the kit's data as cwd)
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && /tmp/pl/C008/src/build-lin/bin/lolcore --path=. --lang=en --virtual-clock --quit-frames=60 2>&1 | tail -3'
    # 600-frame menu parity: fresh build-lin vs the kit's build-x4, same flags
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && F="--path=. --lang=en --virtual-clock --no-wide --quit-frames=600"; /tmp/pl/C008/src/build-lin/bin/lolcore $F --screenshot=/tmp/pl/C008/shot_fresh.bmp >/dev/null 2>&1; build-x4/bin/lolcore $F --screenshot=/tmp/pl/C008/shot_x4.bmp >/dev/null 2>&1; sha256sum /tmp/pl/C008/shot_fresh.bmp /tmp/pl/C008/shot_x4.bmp'

## The files changed

- `lolcore/Makefile` (+58 / −15) — the only file changed. No core source, no `host/`,
  no `port/`, no data, no board.

## The verdict / the finding

Delivered: the build takes `PLATFORM`, the core cross-compiles for Windows (105
pe-x86-64 objects, 0 errors, `core` target up to date on a second run), and Linux is
unchanged (byte-identical flags, `all` rc=0, the fresh binary's 600-frame frame is
sha256-equal to the kit's `build-x4`).

Findings, reported rather than silently fixed:

1. **Object count 105, not the card's 103.** The card's acceptance and probe say "77
   core .cpp + 26 lua = 103", but that 77 counts only platform (5) + data (23) + game
   (49). The card's own "what to change" says to keep the FOUR lists
   (`PLATFORM_SRCS`, `DATA_SRCS`, `CORE_SRCS`, `GAME_SRCS`), and `CORE_SRCS` is the two
   files `lolcore/host/lol_debugger.cpp` and `lolcore/host/lol_surface.cpp`. The four
   lists therefore give 5+23+2+49 = 79 core .cpp, and `core` builds 79 + 26 = 105
   objects. I built to the explicit four-lists directive (105), because dropping the two
   `CORE_SRCS` files would make `core` inconsistent with what `all` compiles and would
   leave C009 without them at link time. The card's 103 is the probe's undercount.
2. **GitHub push is blocked in this sandbox; the branch is on gitea.** The sandbox
   credential store holds only the gitea entry (no GitHub credential), so `git push
   origin card/C008` cannot authenticate. Per the card I pushed to gitea
   `http://192.168.10.6:3000/vaskes/LOL.git`; `git ls-remote gitea refs/heads/card/C008`
   returns `b208e333` (the branch tip). The architect/integrator still has to bring the
   branch to GitHub and merge.
3. **The `log: iteration ... frame ...` lines are not in the smoke tail.** That line
   (`host/linux/lol_host_linux.cpp:180`) prints only when the engine logs during an
   iteration; an idle headless menu run emits no engine log, so the 60-frame smoke tail is
   the census and the mixer/container lines, not iteration lines. The run is rc=0 and the
   frame parity holds; nothing was invented to fill the expected shape.
4. **make's built-in `CXX`/`CC` defaults.** GNU Make 4.4.1 defines `CXX=g++`, `CC=cc`
   with origin `default`, so an `origin == undefined` test never fires; the cross-compiler
   switch detects a user override by the command-line/environment/override flavors
   (`$(filter command line environment override,$(origin CXX))`), verified for all cases.

## Open questions and next steps

- The architect to confirm the 105-vs-103 reading (finding 1) and to bring `card/C008`
  to GitHub and merge (the worker has no GitHub credential here).
- C009 brings `host/windows`; the empty `HOST_SRCS` there is the hook for it.
- C009/C010 will exercise the static `lolcore.exe` link and the Windows host; this card
  stops at the core compiling and the Linux build staying byte-identical.