# C012 — the report

Status: delivered
Branch: card/C012, commits 5514ff2a, 8400bbca, 55429d63, feeb950c (the work) + the report commit
Date: 2026-12-17
Base: origin/main b544d24a (the main after C010)

## What was done

`tools/build_windows.sh` (new, bash): one command on Linux builds the
Windows tree and puts the release folder together.

- options: `--root DIR` (the tree to build, default the tree of the script),
  `--tree DIR` (the data tree, for the smoke), `--build DIR` (default
  `build-win`), `--dist DIR` (default `dist-win`), `--jobs N` (default nproc),
  `--no-dist`, `--with-data`; `--help`.
- the toolchain check: without `x86_64-w64-mingw32-g++` / `x86_64-w64-mingw32-gcc`
  on the PATH the script names what is missing, gives the Debian/Ubuntu
  packages (`g++-mingw-w64-x86-64`, `libz-mingw-w64-dev`) and exits 1.
- the build: `make -f lolcore/Makefile PLATFORM=windows
  CROSS=x86_64-w64-mingw32- BUILD=<build> -jN all` (the C008/C009/C010
  rules; the Makefile is not touched).
- the release folder `dist-win/`: `lolcore.exe`, `run-lol.bat` (CRLF; it
  cds to its own folder, sets
  `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv` and runs
  `lolcore.exe --path=. --lang=en --interactive --window=1280x800
  --content-scale=4 --no-wide` — the window flags of the C010 interactive
  run), `README-WINDOWS.txt` (the data tree goes next to the exe; the
  folder holds no game data by default).
- no game data in the release folder unless `--with-data` (then it copies
  `game/`, `port/data/`, `docs/port/scripts/` of `--tree` into it, keeping
  the nested layout, and says so); `--with-data` without `--tree` exits 1.
- the smoke: when `--tree` is given and `wine64` is there, the exe runs
  under wine64 headless (`--path=.` from the data tree's cwd,
  `--virtual-clock --quit-iterations=600`, `WINEDEBUG=-all`, the wine
  prefix of the environment), the script prints the rc and the last log
  lines and fails when the run fails. Without `--tree` or without wine64
  it says the smoke is skipped.

The docs: `README.md` (the platform paragraph — Linux the test environment,
Windows x64 via MinGW-w64 cross or MSYS2 native; the `host/windows/` row of
the table; the Windows line of the requirements), `10-KIT-RECIPES.md`
(section 9, the cross build of the Windows host: the checked commands, the
private `/tmp/pl/<ID>/src`, the make line, the wine64 prefix, the headless
run and the sha256 compare), `00-PORT-MAP.md` (the `host/windows/` layout
line), `30-STATE-2026-12-17.md` (the Windows block; the sound is pending
C011).

Nothing else: `lolcore/Makefile`, `host/*`, `tools/build_from_iso.sh`, the
core, `port/`, the board — untouched.

The push to GitHub was refused in the sandbox (no github.com entry in the
credentials file, as in C009/C010): the branch is pushed to
`http://192.168.10.6:3000/vaskes/LOL.git` (`git push gitea card/C012`, new
branch, ref `5fe73c03` = the report commit of the first push).

## The numbers

All measured on the kit (llmhost1) in `/tmp/pl/C012/` on 2026-12-17 from a
tar of this branch (`tools lolcore host README.md docs` → `/tmp/pl/C012/src`);
the data is the kit tree `/home/vaskes/loltest/LOL`; the wine prefix
`/tmp/pl/wineprefix`; the toolchain: GCC 13-win32, libz-mingw-w64-dev
1.3.1+dfsg-2, wine 10.0, 32 cores.

| what | expected | measured |
|------|----------|----------|
| the script from a clean `build-win` (`--no-dist`) | rc=0 | rc=0; the exe 41599695 bytes; 112 objects in `build-win/obj`; the independence gate 213 files / 0 violations |
| the script full (`--dist` + `--tree` smoke) | rc=0 | rc=0 (run twice, also after the two fixes below) |
| `file lolcore.exe` | PE32+ x86-64 | `PE32+ executable for MS Windows 5.02 (console), x86-64, 18 sections`, 41599695 bytes |
| DLL imports | system DLLs only | `GDI32.dll`, `KERNEL32.dll`, `msvcrt.dll`, `USER32.dll` — no `libstdc++-6.dll`, no `libgcc_s_*.dll` |
| `dist-win/` | the three files | `lolcore.exe` 41599695, `run-lol.bat` 356 (CRLF), `README-WINDOWS.txt` 616 — no game data |
| the wine smoke (the script, 600 it, kit data as cwd) | rc=0 | rc=0; the log 397 lines; 0 `log: iteration ...` lines (an idle menu run prints none, the C009/C010 finding); the tail: `PACKCENSUS: drawn out of the pack 1`, `PACKGEOM: ... 0`, `FONTCENSUS: ... 46` |
| the smoke, the launch prompt's command verbatim (no manifest) | rc=0 | rc=0 |
| the parity scenario A (1500 it, shot @1200, `--content-scale=4 --no-wide`), wine | rc=0, the sha of C009 | rc=0; `43f0ff1d6de7ed5cae0e9fd7c1c19ff440166b3cf742163fa3308b9bf4a760dc`, 3072054 bytes |
| the same on the kit's `build-x4/bin/lolcore` | the sha equal | rc=0; the same sha, 3072054 bytes — wine == Linux on this branch |
| the toolchain check, the sandbox `PATH=/usr/bin:/bin` | exit 1 + a message | exit 1: `build_windows.sh: the Windows cross toolchain is not on this machine: x86_64-w64-mingw32-g++ x86_64-w64-mingw32-gcc` + the packages line |
| the toolchain check on the kit, an empty PATH | exit 1 + a message | exit 1, the same message (clean, after the fix below) |
| `--with-data` (a fake data tree with markers) | the three folders copied nested | `game/marker`, `port/data/marker.json`, `docs/port/scripts/marker.lua` land in the right places; the script says `the folder holds game data now` |
| `--with-data` without `--tree` | exit 1 + a message | exit 1: `--with-data needs the data tree: give it with --tree DIR` |
| `git diff --stat` vs origin/main | the card's files only | 5 files, 247 insertions, 1 deletion: `tools/build_windows.sh` (new, 170), `README.md` (11), `docs/port/context/10-KIT-RECIPES.md` (43), `docs/port/context/30-STATE-2026-12-17.md` (23), `docs/port/context/00-PORT-MAP.md` (1) — plus this report |

## The commands that reproduce

    cd /workspace/wt-C012                                # the card/C012 worktree
    tar czf - tools lolcore host README.md docs | ssh llmhost1 'rm -rf /tmp/pl/C012/src && mkdir -p /tmp/pl/C012/src && tar xzf - -C /tmp/pl/C012/src'
    # the clean build, no release folder
    ssh llmhost1 'cd /tmp/pl/C012/src && bash tools/build_windows.sh --root /tmp/pl/C012/src --build /tmp/pl/C012/build-win --no-dist'
    # the full run: the release folder and the wine smoke
    ssh llmhost1 'cd /tmp/pl/C012/src && WINEPREFIX=/tmp/pl/wineprefix bash tools/build_windows.sh --root /tmp/pl/C012/src --tree /home/vaskes/loltest/LOL --build /tmp/pl/C012/build-win --dist /tmp/pl/C012/dist-win'
    ssh llmhost1 'ls -la /tmp/pl/C012/dist-win && file /tmp/pl/C012/build-win/bin/lolcore.exe'
    # the smoke of the launch prompt, verbatim
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C012/build-win/bin/lolcore.exe --path=. --lang=en --virtual-clock --quit-iterations=600'
    # the parity pair (scenario A of C009): the wine exe and the kit's Linux build, the same flags
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C012/build-win/bin/lolcore.exe --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/C012/A_win.bmp && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/C012/A_lin.bmp && sha256sum /tmp/pl/C012/A_win.bmp /tmp/pl/C012/A_lin.bmp'
    # the toolchain check (the sandbox has no cross compiler)
    env -i PATH=/usr/bin:/bin HOME=/root bash tools/build_windows.sh --root /workspace/wt-C012

## The files changed

    tools/build_windows.sh                   (new, 170 lines)
    README.md                                (+11/-1: the platform paragraph, the host/windows row, the requirements)
    docs/port/context/00-PORT-MAP.md         (+1: the host/windows layout line)
    docs/port/context/10-KIT-RECIPES.md      (+43: section 9, the cross build of the Windows host)
    docs/port/context/30-STATE-2026-12-17.md (+23: the Windows block)

Nothing else: `lolcore/Makefile`, `host/*`, `tools/build_from_iso.sh`, the
core, `port/`, the data, the board, the kit tree's `lolcore/`/`host/`/
`build-x4/` — untouched; the saves were not read.

## The verdict / the finding

The card passes: the script builds the tree and assembles the release folder
from a clean state (rc=0), the exe is a static PE32+ with system DLL imports
only, the smoke under wine64 exits rc=0, the toolchain check exits 1 with a
message without the cross compiler, and no game data is in the repository or
in the release folder by default.

Findings:

1. **The `--with-data` copy flattened the nested paths** (self-test, before
   delivery): `cp -r "$TREE/port/data" "$DIST/"` writes `$DIST/data`, not
   `$DIST/port/data`. Fixed in feeb950c (`mkdir -p` + `cp -r src/. dst/`);
   the kit test now lands the markers in the nested folders.
2. **The toolchain check with an empty PATH was noisy**: the default `--root`
   resolution ran `dirname`/`cd` before the check, so a PATH without
   coreutils printed `dirname: command not found` first (still exit 1, still
   the right message). Fixed in 8400bbca: the default is resolved lazily,
   after the options.
3. **The wine console rewrites the text lines to CRLF** (the C009 finding 2,
   reconfirmed): the smoke log is CRLF; the binary files the program writes
   are not touched. A log comparison normalises `\r` first.
4. **The 600-iteration idle smoke prints no `log: iteration ...` line** (the
   C009/C010 finding): the engine logs nothing in an idle menu run; the tail
   of the log is the pack/font census.
5. The smoke of the script against a fake data tree fails as it should
   (rc=1, `the smoke failed (rc=1)`): the script does not pass a run that
   did not run the game.

## Open questions and next steps

- C011 (the sound, the parallel card): the Windows mixer carries the
  timeline and no device yet; `--dump-audio` and the device are pending
  C011 — the 30-STATE block says so.
- R008 (the review of the Windows story) reproduces these numbers on the kit.
- The branch sits on gitea (`card/C012`, ref `5fe73c03`); the GitHub push
  needs credentials the sandbox does not hold (as in C009/C010). The
  architect mirrors it or the stand pushes the bundle.
