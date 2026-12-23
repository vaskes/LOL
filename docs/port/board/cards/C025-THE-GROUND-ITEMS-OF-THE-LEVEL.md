# C025 — The ground items of the level vanish after the leave and the save (Mine key 2 missing in the niche)

Lane: work (the architect's fix, merged directly into main)
Area: A (engine / items) / D (the savegame of the port)
Status: shipped — the architect's fix 7927ac2 (2026-12-17)
Card date: 2026-12-17, base: main 55dab1e

## The report

The operator (17.12.2026, ~17:07 UTC): «After leaving the level, items on
the ground on levels disappear (this is important, you can leave an item on the button to
enable teleport) and then they come back and the item is no longer there and the button is not pressed.
also POSSIBLY items lying on the ground by the plot that must be
picked up disappear if the level was left before they were picked up. blocker testing
stopped. in the niche there should be mining key #2, it is absent there, it is not in
the inventory. either spawn it into my inventory or I need to
replay the whole Urbish mine savegame - key missing.»

## The cause

1. `LoLEngine::resetItems` (`lolcore/game/engine/scene_lol.cpp:761`): walks
   the chain of a block, skips the monsters (0x8000) and stamps only the FIRST
   item after them (`level = _currentLevel`, `block = i`). The items deeper in
   the chain keep `level = -1`; `addLevelItems` (`scene_lol.cpp:124`) on the
   return asks for `level == _currentLevel` — they are never attached again
   (ghosts `level = -1` with a stale `block`).
2. `LoLEngine::saveGameStateJson` (`lolcore/game/gui/saveload_lol_json.cpp:445`):
   wrote the attached items as they are in memory (`level = -1`). The
   original engine calls `resetItems(0)` before the write and
   `addLevelItems()` after it (`port/src/engines/kyra/gui/saveload_lol.cpp:420-431`);
   the JSON writer did not, so a load (`loadLevel -> addLevelItems`) leaves
   every ground item of the current level unattached — they vanish after a
   load. `doSaveGameStateRoundtrip` did not see it (the loss is a fixed point
   of the round trip).
3. The rebuild trap: `addLevelItems -> assignBlockItem` walks the saved
   `nextAssignedObject` links; the pile of one block (29 -> 27 -> 23) closed on
   itself in `assignBlockItem` (`scene_lol.cpp:156`) — infinite loop on the
   first repaired load (gdb: `assignBlockItem item=29`, 100 % CPU).

## The evidence in the operator's saves

`saves/lol.100..136` (copies in `/tmp/pl/key`, `/tmp/pl/key2`), the Mine key
2 = item property 174, nameStringId 16718 (0x4000 | 334 = «Mine key 2»):

- lol.112 (the first visit of level 13): block 246 — the pile h=23 Humanoid
  bone, h=27 Mine key 2, h=29 Emerald blade, all `level = -1`; the second
  Mine key 2 = h=36 at block 378;
- lol.113 (level 14, the leave 13->14): h=29 and h=36 got `level = 13`,
  h=27 stayed `-1` (the middle of the pile);
- lol.113..lol.136: h=27 `level = -1`, `block = 246`, never in the
  inventory: the key was never picked up, it was lost by the leave;
- the same twist left h=40 Humanoid bone (level 14, block 497 -> dropped at
  411) and h=78 Pick (block 35) as ghosts of level 14.

## The fix (7927ac2)

- `saveload_lol_json.cpp`, the writer: the attached item is written with the
  number of the current level (`itemLevel = (level == -1 && block) ?
  _currentLevel : level`), the memory is not changed;
- `saveload_lol_json.cpp`, the reader: the repair of the old documents — an
  item with `!(flg & 0x8000) && level == -1 && block` gets
  `level = _currentLevel`;
- `scene_lol.cpp`, `resetItems`: the whole chain of the block is walked
  (guard 64), every item is stamped, the monsters are passed over;
- `scene_lol.cpp`, `addLevelItems`: the links of the items of the level are
  cleared before the rebuild.

## Acceptance (kit, scratch build /tmp/pl/items/build/bin/lolcore)

The C023 sources + the two patched files + the scratch hook in
`LoLEngine::update` (not in the repository; `LOL_TEST_ITEMS=1
LOL_TEST_ITEMS_N=300`), save `lol.136` (level 13) copied to
`/tmp/pl/items/saves/lol.000`, `--content-scale=1 --no-wide --virtual-clock`,
input `/tmp/pl/C023/hot/in.txt`:

| state | chain items | monsters |
|-------|-------------|----------|
| base main 55dab1e, load lol.136 | 0 | 30 |
| fixed, load lol.136 | 35 | 30 |
| fixed, after 13 -> 14 -> 13 | 35 | 30 |
| fixed, after saveGameStateIntern(990) + loadGameState(990) | 35 | 30 |

- Mine key 2 h=27 at block 246 and h=36 at block 378 attached again; the 35 =
  33 items of level 13 + 2 strays of level 14 (h=40, h=78; see W42.85);
- the saved document 990 keeps `level = 13` for the items of level 13;
- the gates of 3000 frames: scale 1
  `ffc1cfd8c20c5fec824c791052b10793`, scale 4
  `89aa3d426e201f8a29f529f149022761` — identical to the base C023 build;
- the kit and `build-x4` untouched.
