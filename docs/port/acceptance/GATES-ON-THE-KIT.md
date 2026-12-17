# The gates on a clean clone of the kit

The two gates `check_level_data.py` and `check_script_lua.py` read everything from
the root of a repository: `tools/`, `port/data/*.json`, `docs/port/scripts/*.lua`
and `game/_iso/DATA`. The repository holds `tools/`; the three other trees are not
in the repository — the data of the CD is under copyright, the generated data of
the port and the Lua translations live on the kit. The recipe assembles them next
to a clean clone and runs both gates in one block.

The repository is PUBLIC: the clone works from the kit without credentials.

## The commands (the kit, card C002, scratch /tmp/pl/C002)

    rm -rf /tmp/pl/C002/gate_repo
    git clone --depth 1 https://github.com/vaskes/LOL.git /tmp/pl/C002/gate_repo
    ln -sfn /home/vaskes/loltest/LOL/game /tmp/pl/C002/gate_repo/game
    cp -r /home/vaskes/loltest/LOL/port/data/. /tmp/pl/C002/gate_repo/port/data/
    mkdir -p /tmp/pl/C002/gate_repo/docs/port/scripts
    cp -r /home/vaskes/loltest/LOL/docs/port/scripts/. /tmp/pl/C002/gate_repo/docs/port/scripts/
    cd /tmp/pl/C002/gate_repo
    python3 docs/port/acceptance/check_level_data.py .
    python3 docs/port/acceptance/check_script_lua.py .

## What is copied and why

- `game` — a symlink to the game tree of the kit (`/home/vaskes/loltest/LOL/game`,
  116 entries under `game/_iso/DATA`). The gate of the levels rebuilds
  `blocks.json` and `walls.json` from the data of the CD and compares them byte
  for byte with the data of the port; it reads the .CMZ of the levels and the .INF
  scripts from there. The game data is under copyright: it never enters the
  repository, it is linked from the kit.
- `port/data/.` — 18 files (`blocks.json`, `walls.json`, `text.json`, ...): the
  freshness checks of both gates compare the data of the port with the CD of the
  tree. The repository holds only `port/data/kyra.dat`; the generated data is on
  the kit.
- `docs/port/scripts/.` — 63 files (60 `.lua` translations and the `.asm`
  listings): the gate of the translation checks that the committed Lua is the
  translation the tool makes for the data of the CD that is in the tree now, that
  it is valid Lua, that every function of the table ORDR has its own function,
  and that every call of the engine is in the table of the engine. The repository
  holds no scripts; the translations are on the kit.

The kit tree is read-only for this recipe: the clone gets its own copies in
`/tmp/pl/C002`, the symlinks point at the kit, nothing on the kit is written
except `/tmp/pl/C002` itself.

## The measured tails (2026-12-17, clean clone of main 223089846ad)

Gate 1, `python3 docs/port/acceptance/check_level_data.py .` — exit code 0,
the log is 35 lines, the head and the tail:

    blocks.json      the data of the port is the data of the CD (249592 bytes)
    walls.json       the data of the port is the data of the CD (31901 bytes)
    ...
    the levels: 29, the blocks: 29696, the wall types: 118784, past the table: 0
    the scripts: 60, the animations of the walls: 25, the frames: 140, the calls without the frames: 0, the bad frames: 0
    the check of the data of the levels: ok

Gate 2, `python3 docs/port/acceptance/check_script_lua.py .` — exit code 0,
the log is 63 lines, the tail:

    the scripts: 60, the translated: 60
    the check of the translation: ok

Both gates are green from a clean clone of the public repository; every number is
equal to the number the architect measured on the kit (the card C002, 2026-12-17).
The card was written on the base e0392b3a; the clone of 2026-12-17 is main
223089846ad1453266363a5bea215acdb2eb4b87 (main had moved, the board commits);
the numbers did not change.