# The map of the port

Lands of Lore: The Throne of Chaos (1994). The port is the engine of the game
(a derivative of the ScummVM KYRA / LoL code) plus a true-colour RGBA path fed by
the PNG pack of the extracted CD.

## Three copies of the truth

- **Repository** (truth of the code): GitHub `vaskes/LOL` (public), branch `main`.
  The worker tree is `/workspace/lol` in the sandbox (origin GitHub).
- **Kit** (truth of the game data, the test bench): `ssh llmhost1`,
  `/home/vaskes/loltest/LOL`. It is a working copy of an OLDER tree (its git HEAD is
  a wave of December 15; the architect copies the changed files) with the untracked
  data: `game/` (the extracted CD, `game/_iso/DATA`), `saves/lol.100..119`,
  `port/data/` (the generated JSON), `docs/port/scripts/` (the Lua translation),
  `build-x4/` (the build).
- **The pack**: `game/graphics/png/` (x1) and `AssetsImproved/` at the root of the
  port (the factor 4 art, stored in Gitea LFS) + `manifest_x4.tsv`, generated
  by `tools/graphics/build_pack_colours.py` and friends.

## Build and run

    make -f lolcore/Makefile BUILD=build-x4 -j16          # -> build-x4/bin/lolcore
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv ./build-x4/bin/lolcore \
      --path=. --lang=en --virtual-clock --content-scale=4 --no-wide \
      --saves=<dir> --input=<in.txt> --quit-iterations=N --screenshot-iteration=M \
      --screenshot=<file.bmp>

The ScummVM oracle of the frame gate builds the same way on both platforms
(card C013):

    make -C port                                          # -> port/build/bin/lolport
    make -C port PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32
                                                          # -> port/build-win/bin/lolport.exe
    # the wine64 run of the oracle and its parity state: 10-KIT-RECIPES.md section 10

See 10-KIT-RECIPES.md for the checked form of it and for the grammar of in.txt.

## The code (lolcore/game)

| Where | What |
|-------|------|
| engine/lol.cpp | the game: the spells (`processMagicFireball` 3529, `processMagicIce` 3368, `playSpellAnimation` 4275), the panel, the load of the level, the resources of the shapes |
| engine/scene_lol.cpp | the level: `loadLevelWallData`, `loadBlockProperties`, `loadLevel` (the tint of the freeze 628-646), `drawBlockEffects` 1822 |
| engine/sprites_lol.cpp | the sprites of the world: `drawItemOrMonster` 1035, `calcSpriteRelPosition` 929 |
| engine/items_lol.cpp | the items and the fireball tables |
| engine/timer_lol.cpp | the timers of the effects (event 7 -> `restoreSwampPalette`, event 8) |
| graphics/screen.cpp, .h | the frame: `presentTrueColour` 3055, `composeTrueColour` 3348, `drawShape` 6696 (`knownPlot` 7059), `drawShapePlotType16` 7475, `drawShapePlotType48` 7529, `drawPackFigureGeometry` 1988 (the blend 2405), `fillRect` 5918, `fillSolidRect` 5984, `setFreezeTint` 3320 |
| graphics/wsamovie.cpp | `WSAMovie_v2`: the WSA of the pack (the page mode 593-684, the flag 0x08) |
| script/script_tim.cpp | the TIM interpreter (`initAnimStruct` 1217, `displayFrame`) |
| script/script_lol.cpp, script_lua.cpp | the EMC scripts: the interpreter and the Lua translation |
| gui/gui_lol.cpp | the UI of the game: the portraits 401, the scroll 149, the bars 519, the magic submenu (`gui_initMagicSubmenu`), `clickedMagicButton` 1120, `clickedMagicSubmenu` 1138 |
| gui/saveload_lol_json.cpp | the JSON save (`selected_spell` 402/680, `spells_available` 437/698) |
| host/linux/lol_main.cpp, lol_host_linux.cpp | the headless host: `--input`, `--screenshot`, the log `log: iteration %u frame %u`, `input: t=%ums ...` |
| host/windows/ | the Windows host (Win32): the headless run and the window of `--interactive` (the cross build `PLATFORM=windows CROSS=x86_64-w64-mingw32-`, the script `tools/build_windows.sh`) |
| resource/staticres_lol.cpp | the tables of the static resources (the callbacks of the buttons) |

(The line numbers are of main e0392b3a, 2026-12-17; grep the name, not the number.)

## The data (generated on the kit, NOT in the repository)

- `port/data/blocks.json`, `walls.json` — the geometry of the 29 levels (the gate
  compares them to the CD byte for byte).
- `port/data/graphics-index.json` — the graphics of the pack (the flag 0x08 of the
  animations = a page member with its own first frame, W42.77).
- `tim.json`, `text.json`, `filedata.json`, `pack-palettes.json`,
  `static-data-v2.json`, `transparency.json` ...
- `docs/port/scripts/*.lua` — the translation of the `.INF` scripts
  (`tools/script_lua.py`).
- The generators: `tools/build_port_*.py`, `tools/graphics/*` (build_port_data.py,
  build_pack_colours.py, wsa_composite.py ...). The kit `tools/` is OLD: run a
  generator from a fresh clone of the repository on the kit, never from the kit tree.

## The gates (docs/port/acceptance)

`check_*.py` read the repository root (tools/, port/data/, docs/port/scripts/,
game/_iso/DATA) and print numbers; exit 0/1. The main ones: `check_level_data.py`
(29 levels, 29696 blocks, 118784 wall types; 60 scripts, 25 wall animations, 140
frames), `check_script_lua.py` (60/60), `check_pack_manifest.py` (18197 pictures byte
for byte), `check_pack_palettes.py`, `check_wsa_page.py`, `check_monster_sprites.py`,
`check_playthrough.py`. How to run the two data gates on the kit: card C002 /
10-KIT-RECIPES.md.

## The history

`docs/port/notes/W42.XX-*.md` — the note of every wave: the numbers, the causes,
the decisions. Read the note of your area before touching it. W42.74 — the two pits
and the atlas; W42.75 — the frame of the cinematic; W42.76 — the scroll, the
portrait, the fireball; W42.77 — PUMP1, the portal (plot 48), the ice blue.
