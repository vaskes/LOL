# C012 — The Windows tree: the build script, the release tree dist-win and the docs

Lane: work
Area: E build / D docs
Status: backlog (after C009; C010/C011 not required)
Card date: 2026-12-17, base commit: 6d77438e (main after R007)

## Goal

One command on Linux builds the Windows tree and puts a runnable folder together:
`tools/build_windows.sh` → `build-win/bin/lolcore.exe` and `dist-win/` (the exe,
the launcher, the short README-WINDOWS), and the documents say how (README.md platform
section, 10-KIT-RECIPES cross recipe, 00-PORT-MAP host/windows, 30-STATE).

## Read first (only this)

- docs/port/board/README.md, docs/port/context/00-PORT-MAP.md, 10-KIT-RECIPES.md, 30-STATE-2026-12-17.md
- docs/port/notes/W42.80-THE-WINDOWS-BUILD.md (the story)
- docs/port/board/cards/C008-THE-TWO-PLATFORMS-BUILD.md, C009-THE-WINDOWS-HOST-HEADLESS.md
- README.md (sections WHAT WE WERE STRIVING FOR / WHAT IS HERE / HOW TO MAKE THE ASSETS — the platform statements)
- `tools/build_from_iso.sh` (how the kit tree keeps `game/`, `port/data/`, `docs/port/scripts/`)

## What to change (branch card/C012)

- `tools/build_windows.sh` (bash; options `--root DIR` the tree to build, `--tree DIR` the
  data tree, `--build DIR` (default `build-win`), `--dist DIR` (default `dist-win`),
  `--jobs N`, `--no-dist`):
  * checks the cross toolchain (`x86_64-w64-mingw32-g++`, wine64 only for the smoke);
    prints what is missing and exits 1;
  * builds `make -f lolcore/Makefile PLATFORM=windows CROSS=x86_64-w64-mingw32-
    BUILD=build-win -j"$JOBS" all` (the C008/C009 rules);
  * assembles `dist-win/`: `lolcore.exe`, `run-lol.bat` (sets
    `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv` and runs
    `lolcore.exe --path=. --lang=en --interactive --window=1280x800 --content-scale=4 --no-wide`
    — check the window flags of the Linux interactive run of the notes), `README-WINDOWS.txt`
    (3-10 lines: put your data tree (game/, port/data/, docs/port/scripts/) next to the exe,
    double click run-lol.bat; no data inside this folder by default);
  * does NOT copy the game data into the repository; the script can copy a data tree into a
    folder given with `--dist` only when `--with-data` is passed, and says so;
  * a smoke: if `wine64` is there and `--tree` is given, run the exe under wine headless
    (`--quit-iterations=600`), print rc and the last log lines.
- `README.md`: the platform paragraph: the target platform is Linux (the test
  environment) and Windows x64 (MinGW-w64: cross from Linux with `tools/build_windows.sh`
  or the same Makefile in MSYS2/MinGW; `host/windows` is the Win32 host); the table
  WHAT IS HERE gets `host/windows/`; the requirements list gets the Windows line
  (what a builder needs: MinGW-w64 g++, zlib for MinGW — on Debian/Ubuntu the packages
  `g++-mingw-w64-x86-64 libz-mingw-w64-dev`).
- `docs/port/context/10-KIT-RECIPES.md`: a new section "The cross build of the Windows
  host" with the checked commands (the toolchain on the kit, the private `/tmp/pl/<ID>/src`
  copy, the `make` line, the wine64 prefix, a headless run and the sha256 compare);
- `docs/port/context/00-PORT-MAP.md`: the layout line `host/windows/@ (the Win32 host);
  `docs/port/context/30-STATE-2026-12-17.md`: a short "Windows" block (the state after
  the story cards are in; write the numbers you measured, not guesses).
- Do NOT change the Makefile rules of C008, the host sources, the core.

## Recipe (the kit: a copy of the worktree and of the kit tree is NOT made — build in /tmp, dist in /tmp)

    cd <worktree root>
    tar czf - tools lolcore host README.md docs | ssh llmhost1 'rm -rf /tmp/pl/C012/src && mkdir -p /tmp/pl/C012/src && tar xzf - -C /tmp/pl/C012/src'
    ssh llmhost1 'cd /tmp/pl/C012/src && bash tools/build_windows.sh --root /tmp/pl/C012/src --build /tmp/pl/C012/build-win --dist /tmp/pl/C012/dist-win --no-dist 2>&1 | tail -8'
    ssh llmhost1 'ls -la /tmp/pl/C012/dist-win 2>&1 | head; file /tmp/pl/C012/build-win/bin/lolcore.exe'
    # the smoke from dist-win with the kit data (the exe copied next to nothing: --path=. from the kit tree)
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C012/build-win/bin/lolcore.exe --path=. --lang=en --virtual-clock --quit-iterations=600 2>&1 | tail -3'

## Acceptance (numbers)

- the script rc=0 on the kit from the clean `build-win`/`dist-win`: the exe built
  (`PE32+ ... x86-64`), `dist-win/` holds `lolcore.exe`, `run-lol.bat`,
  `README-WINDOWS.txt` (list the three files and sizes); no game data in `dist-win`;
- the smoke under wine64: rc=0 and the last `log:` line (give it);
- the docs: `git diff --stat` (README.md, the three context files, tools/build_windows.sh,
  cards/report); the README platform text says Linux and Windows;
- the script checks the toolchain: without `CROSS` in PATH the script exits 1 with a
  message (show it, run with `PATH=/usr/bin:/bin`).

## Do not touch

- host/linux, the core, the Makefile rules, tools/build_from_iso.sh, the game data; the kit
  tree's `lolcore/`/`host/`/`build-x4/`; saves read only;
- the board; no game images/screenshots/saves in the repository (numbers only); never push
  main, never merge.

## Deliverable

- branch `card/C012` pushed to origin (gitea if GitHub is refused in the sandbox);
- `docs/port/board/reports/C012-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
