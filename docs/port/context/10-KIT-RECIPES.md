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
