# The recipes of the kit (checked)

All commands below were checked on the kit in December 2026. The worker has ssh
access to the kit out of the box: `~/.ssh/config` has `Host llmhost1` (192.168.10.6,
root, key `/root/.ssh/id_ed25519`) — `ssh llmhost1` and `scp <file> llmhost1:<path>`
work without flags.

## 1. Access and the layout

    ssh llmhost1 'cd /home/vaskes/loltest/LOL && ls'

- kit: `/home/vaskes/loltest/LOL` — the game data (`game/`), `saves/`, `port/data/`,
  `docs/port/scripts/`, `build-x4/bin/lolcore`;
- your dirs on the kit: `/tmp/pl/<ID>/` (one per card);
- your repository: `/workspace/lol` (origin GitHub; branch `card/<ID>`);
- the sandbox command limit is 300 s per command: split long work, keep logs small.

When a command has quotes or heredocs, do not fight `ssh` quoting: write a script
locally and pipe it:

    cat > /tmp/pl/C001/s.sh <<'EOS'
    cd /home/vaskes/loltest/LOL
    ... 
    EOS
    ssh llmhost1 'bash -s' < /tmp/pl/C001/s.sh

The quoted `'EOS'` keeps `$` from expanding in your shell (on the kit the variables
must be expanded by the kit).

## 2. Build

    ssh llmhost1 'cd /home/vaskes/loltest/LOL && make -f lolcore/Makefile BUILD=build-x4 -j16'

The binary: `build-x4/bin/lolcore` (28 MB). Rebuild after a code change; if you
changed a header that a source includes, `make` handles it. A build takes a few
minutes; it fits in 300 s.

## 3. A save copy and an input script

    mkdir -p /tmp/pl/C001
    cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C001/lol.000

`--saves=<dir>` is the directory of the save slots: the file `lol.000` is slot 0.
`saves/lol.100..119` are read-only for the worker: always copy to /tmp/pl/<ID>.

The input grammar (the host reads the file at `--input`; one command per line):

    key <vk>            # a key, e.g. key 46
    mouse move <x> <y>  # the field coordinates (320x200 with --no-wide)
    mouse down
    mouse up
    wait <ms>           # the virtual clock: 1 iteration = 1 ms with --virtual-clock

Checked input of the portal run (W42.77; the main menu -> Load -> slot 0):

    key 46
    mouse move 170 31
    mouse down
    mouse up
    wait 12000
    mouse move 150 175
    mouse down
    mouse up
    wait 5000
    mouse move 160 75
    mouse down
    mouse up
    wait 30000

The clicks that cast the spell of `state.selected_spell` on the loaded save (W42.77,
lol.101 with Freeze): `mouse move 172 168` (the magic button of the active
character) then `mouse move 172 147` (the level 0 of the magic submenu; the level
is `(y - 144) >> 3`, `gui_lol.cpp:1139`). The log prints each input line with its
iteration (`input: t=%ums iteration ...`).

## 4. A run and a screenshot (checked)

    cd /home/vaskes/loltest/LOL
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    D=/tmp/pl/C001
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=$D --input=$D/in.txt \
      --quit-iterations=54000 --screenshot-iteration=53000 --screenshot=$D/shot.bmp \
      > $D/run.log 2>&1
    python3 -c "from PIL import Image; Image.open('$D/shot.bmp').convert('RGB').resize((640,400)).save('$D/small.png')"

- `--virtual-clock`: the game clock runs on the iteration count, 1 iteration = 1 ms;
  the runs are deterministic (the same input and iterations give the same frame).
- `--quit-iterations=<N>`, `--screenshot-iteration=<M>`: both in iterations.
- `--content-scale=4 --no-wide`: the true-colour path of the factor 4 with the pack;
  the frame is 320x200 cells (the field) blown up by 4.
- PIL 12.1.1 is on the kit. Screenshots are BMP; look at them locally.
- The 8-bit legacy path (for comparison): the same command with
  `--content-scale=1 --no-wide --no-pack` and WITHOUT LOL_PACK_MANIFEST.
- The log lines of the host: `log: iteration %u frame %u`; with traces add the env
  vars below before the binary.

## 5. Traces (grep `getenv("LOL_` in lolcore/game to see them all)

| env | what it prints |
|-----|----------------|
| LOL_TRACE_DRAW=1 | `SHAPE: member <m> frame <n> plot <ppc> plain <0/1> ...` (screen.cpp:7003), `WSA: member ...` (screen.cpp:4680), `WSAFRAME: ...` |
| LOL_TRACE_SCENES=1 | the scenes and the composites (script_tim.cpp:905, screen.cpp:1586) |
| LOL_CENSUS=1 | the census of the draws (screen.cpp:5584) |
| LOL_GEOM_TRACE=1 | the geometry path of the figures (screen.cpp:1949) |
| LOL_TRACE_TEXT=1 | the text draws (screen.cpp:6577) |
| LOL_LAMP_FACTOR=<n> | force the lamp factor |
| LOL_ART_FADE=<n> | force the fade of the art |
| LOL_FORCE_SCALE=<n> | force the scale |

The end of every run prints the census of the pack (always, no env needed):
`PACKCENSUS: <the reason> <count>` and `PACKGEOM: the figures drawn by the path of
the geometry: <n>` (screen.cpp:232). The census is how a wave names its numbers:
`PACKCENSUS: drawn out of the pack N` is the count of the figures served by the pack.

The kit binary also carries the diagnostic traces of W42.77 left in the kit source:
`LOL_TRACE_ICE=1` prints `ICE: processMagicIce ...` and `restoreSwampPalette ...`
(the freeze). They are diagnostics of the kit only, not of the repository.

## 6. The gates on a clean clone of the kit (checked 2026-12-17; card C002)

    rm -rf /tmp/pl/C002/gate_repo
    git clone --depth 1 https://github.com/vaskes/LOL.git /tmp/pl/C002/gate_repo
    ln -sfn /home/vaskes/loltest/LOL/game /tmp/pl/C002/gate_repo/game
    cp -r /home/vaskes/loltest/LOL/port/data/. /tmp/pl/C002/gate_repo/port/data/
    mkdir -p /tmp/pl/C002/gate_repo/docs/port/scripts
    cp -r /home/vaskes/loltest/LOL/docs/port/scripts/. /tmp/pl/C002/gate_repo/docs/port/scripts/
    cd /tmp/pl/C002/gate_repo
    python3 docs/port/acceptance/check_level_data.py .
    python3 docs/port/acceptance/check_script_lua.py .

Expected tails: `the levels: 29, the blocks: 29696, the wall types: 118784, past the
table: 0` / `the scripts: 60, the animations of the walls: 25, the frames: 140, the
calls without the frames: 0, the bad frames: 0` / `the check of the data of the
levels: ok`; `the scripts: 60, the translated: 60` / `the check of the translation: ok`.
The repository is public: the clone needs no credentials.

## 7. Rebuilding the generated data (only when the card asks)

The generators are in the repo (`tools/graphics/build_port_data.py`); the kit tools
are old. Run them from a fresh clone of the repo on the kit (the clone above), and
the output goes to /tmp until the architect says to install it. The graphics index:

    python3 tools/graphics/build_port_data.py --pak-dir game/_iso/DATA \
      --layer-dir game/_iso/DATA/ENG --tim port/data/tim.json \
      --scenes docs/port/census/scenes/backgrounds.tsv \
      --scenes-extra docs/port/census/scenes/cinematics.tsv \
      --monsters docs/port/census/monsters.tsv \
      --monster-keys docs/port/census/monster-keys.tsv \
      --out /tmp/pl/gi_new.json

The two `--scenes` flags are BOTH required (without the extra 9 scenes are lost).

## 8. Git: the branch of the card

    cd /workspace/lol
    git fetch origin && git checkout -B card/<ID> origin/main
    # ... edit, test, commit ...
    git add <files>
    git commit -m "<kind>(<scope>): ... the numbers ... (Hermes, 2026-12-17)"
    git push origin card/<ID>

The worker identity is configured (`hermes-bot`, mavis-agent@llmhost2.local); the
credentials to push GitHub are in `/root/.git-credentials`. Never push `main`, never
merge, never force-push.

## 9. The cross build of the Windows host (checked 2026-12-17; card C012)

The Windows tree is built by `tools/build_windows.sh`: it checks the cross
toolchain (without it the script says what is missing and exits 1), builds,
assembles the release folder `dist-win/` (the exe, `run-lol.bat`,
`README-WINDOWS.txt`; no game data in it by default) and runs the wine smoke
when a data tree is given. The toolchain on the kit: `x86_64-w64-mingw32-g++`
(GCC) 13-win32, `libz-mingw-w64-dev` 1.3.1, `wine64` 10.0. The build is a
private copy of the tree in `/tmp/pl/<ID>/src`; the kit tree's `lolcore/`,
`host/` and `build-x4/` are never touched.

    cd /workspace/lol                                    # or your worktree of the card
    tar czf - tools lolcore host README.md docs | ssh llmhost1 'rm -rf /tmp/pl/<ID>/src && mkdir -p /tmp/pl/<ID>/src && tar xzf - -C /tmp/pl/<ID>/src'
    ssh llmhost1 'cd /tmp/pl/<ID>/src && WINEPREFIX=/tmp/pl/wineprefix bash tools/build_windows.sh \
      --root /tmp/pl/<ID>/src --tree /home/vaskes/loltest/LOL \
      --build /tmp/pl/<ID>/build-win --dist /tmp/pl/<ID>/dist-win'

The make line behind the script (the two-platform rules of C008):

    make -f lolcore/Makefile PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32 all

The wine runs take the data of the kit tree as cwd (`--path=.`) with the
prefix `/tmp/pl/wineprefix`:

    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/<ID>/build-win/bin/lolcore.exe \
      --path=. --lang=en --virtual-clock --no-wide --content-scale=4 \
      --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/<ID>/A_win.bmp'

The sha256 compare: the same scenario with the Linux build of the kit
(`./build-x4/bin/lolcore`, the same flags, `A_lin.bmp`), then
`sha256sum /tmp/pl/<ID>/A_win.bmp /tmp/pl/<ID>/A_lin.bmp`.

Measured (C012, the tree of main b544d24a): the script rc=0; the exe
41599695 bytes, `PE32+ executable for MS Windows 5.02 (console), x86-64`,
112 objects, the independence gate 213 files / 0 violations; the two runs of
the scenario above both rc=0 and both
`43f0ff1d6de7ed5cae0e9fd7c1c19ff440166b3cf742163fa3308b9bf4a760dc`
(3072054 bytes, 1280x800) — the wine run equals the Linux run of the same
sources (the C009/C010 parity, reconfirmed). The wine console rewrites the
text lines of the log to CRLF; the binary files the program writes are not
touched (a log comparison normalises `\r` first).

## 10. The ScummVM oracle on Windows (checked 2026-12-17; card C013)

The oracle `port/` (the headless `lolport` of the frame gate) cross-builds to
a static PE32+ `lolport.exe` with the kit toolchain:

    cd /tmp/pl/<ID>/src/port
    make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32
    # -> build-win/bin/lolport.exe

    cd /home/vaskes/loltest/LOL
    WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 \
      /tmp/pl/<ID>/src/port/build-win/bin/lolport.exe \
      --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 \
      --virtual-clock --screenshot=/tmp/pl/<ID>/win600.bmp

The Linux oracle of the same tree (`make -C port -j32`) is the reference of
the parity run. The oracle is headless: no SDL/Win32 window, the null
graphics backend and the port's own offline mixer; zlib is the only
third-party library it links (the kit has `libz-mingw-w64-dev` for MinGW and
nothing else of the Linux dependency set), and the link is fully static, so
`x86_64-w64-mingw32-objdump -p` shows only KERNEL32.dll, msvcrt.dll and
WINMM.dll.

Measured (C013, the tree of main c85eaa26, on the kit): the cross build
rc=0, the exe 82098805 bytes, `PE32+ executable for MS Windows 5.02
(console), x86-64, 18 sections`, `objdump -f` = `pei-x86-64`; the Linux
oracle reproduces the architect's baseline (N=600 `071055dd…` twice,
N=1200 `295b821d…`); `--list-containers` (210 lines) and `--check-index`
are equal on the two platforms (the wine CRLF normalised). The frame parity
did NOT hold on that tree (the exe wrote `295b821d…` at every limit) — C014
disproved the "the engine leaves runGame() early" reading (the report of
C013) and localised it: the Windows framebuffer was never painted, the intro
loop was entered with `shouldQuit()` already true. **C020 closed it**
(`docs/port/board/reports/C020-REPORT.md`): the winmm MIDI device — the only
MT_GM device of the Windows plugin set — was selected by
`MidiDriver::detectDevice(…MDT_PREFER_GM)`, the engine took the SoundMidiPC
path and spent the whole `--quit-frames` budget waiting for the title track
in `SoundMidiPC::init()` before the prologue; the shim now names the AdLib
emulator as the music device on every platform (`music_driver=adlib`,
`port/src/port/main.cpp`). With it, on the kit: wine N=600 `071055dd…`
(= the Linux frame, two runs equal, the framebuffer census equal: 22 copies,
1 329 114 bytes), N=1200/3000 `295b821d…`, N=1000000 under `timeout 20`
rc=124.
