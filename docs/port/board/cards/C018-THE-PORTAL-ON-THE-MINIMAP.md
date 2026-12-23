# C018 — The dynamic portal is on the atlas page and not on the minimap

Lane: work (code: `lolcore/`; branch `card/C018`)
Area: A/C (the map)
Status: backlog (the operator's report of 17.12)
Card date: 2026-12-17, base: main 7a11585

## The report

The operator (17.12.2026): "The dynamic portal is not shown on the
minimap. in the atlas it is there when you press the buttons so that it appears" +
the screenshot (Mines Level 1): the atlas page on the left shows the
teleporter mark (the purple star) on the map and in the legend, the
minimap in the panel on the right (the frame overlay) has no such mark.

## The facts (main 7a11585)

- the portal is the block effect with the flag 0x20 (W42.77 section 2): the
  level 15 (MINE1), the block 52, the walls 44 of `LEVEL15.WLL` carry
  automap 17, the save lol.114 ("PORTAL", the party in the block 53);
  `docs/port/notes/W42.77-THE-RGBA-OF-THE-PACK-THE-PLOT-48-AND-THE-ICE-BLUE.md`;
- the atlas page `LoLEngine::drawMapPage(int pageNum)` at
  `lolcore/game/engine/lol.cpp:5270..`: the legend entries come from
  `_tempBuffer5120` (`l[0..5]`), the mark is
  `_screen->drawShape(2, _automapShapes[l[5] << 2], ...)` (lines 5375, 5376)
  and the default legend `_defaultLegendData[ii].shapeIndex` (line 5386);
  `_automapShapes[i] = _screen->getPtrToShape(shp, i + 11)` (line 5099,
  the 109 shapes of the automap, the GAMESHP shapes); the legend data of
  the level comes from `panelLegendData()` (`lol.cpp:5809`, the file
  `level%d.xxx`, 6 uint16 per entry: l[3], l[4] = the block, l[5] = the
  shape index, l[0], l[1] = the block of the entry, l[2] = the string id);
- the minimap: the frame overlay `Screen::setFrameOverlay` (the panel of
  the atlas, the columns 320..415 of the 416x234 frame), built in
  `LoLEngine::updatePanelOverlay()` (`lol.cpp:~5836..`) and its map
  builder (`lol.cpp:~6000..6320`): the marks of the legend are drawn from
  `panelLegendData(legend)` (`lol.cpp:6138..6175`): `e.frame = (l[5] ==
  0xFFFF || l[5] > 27) ? -1 : (11 + (l[5] << 2))`, and the picture
  `panelPicture("AUTOBUT.SHP", e.frame)`; the cursor of the party is
  `panelPicture("AUTOBUT.SHP", 59 + _currentDirection)`;
- the overlay cache: the hash of `updatePanelOverlay` includes the flags
  and the walls of the 1024 blocks (so a change of the block flags does
  redraw the overlay), `_panelHashValid`.

## The lead

The atlas draws the legend marks from `_automapShapes[l[5] << 2]` (the
shapes of the automap, loaded once from the GAMESHP shapes at `i + 11`),
the minimap draws them from the pack picture `AUTOBUT.SHP` frame
`11 + (l[5] << 2)` and skips `l[5] > 27`. The portal legend entry of the
level 15 is the one to compare: its `l[5]`, the shape that the atlas
draws for it, and the AUTOBUT frame the minimap asks for (is the frame
there in the pack? is it the same picture? is `l[5] > 27`?). Also the
"dynamic": the operator says the mark appears in the atlas when the page
is rebuilt — check whether the legend entry of the portal is really in
`level15.xxx`, or the atlas draws it by another path (the automap
buttons, `automapProcessButtons`, the page switching), and the minimap
loop misses the same source.

## What to do

1. Reproduce on the kit with the save lol.114 (the level 15, MINE1; if
   the portal is not in the view of that save, the scenario of W42.77
   section 2): the atlas page and the panel of the minimap in the same
   block; the census of the legend entries: l[0..5] of the level 15, the
   shape index l[5] of the portal, the AUTOBUT frame that the overlay
   asks for and whether the pack holds it.
2. Fix the minimap so the portal mark appears as on the atlas page (the
   same source of the shapes: the automap shapes or the right AUTOBUT
   frames; the `l[5] > 27` limit if it is the cause; the legend entries
   that the atlas shows and the minimap skips).
3. Verify: the minimap screenshot with the portal; the atlas page equals
   main; the other marks of the legend unchanged (the pixel census of the
   panel before/after); the rest of the level map unchanged.

## Acceptance (numbers)

- the census: the level 15 legend entries and the portal's l[5]; the
  AUTOBUT frame(s) the pack holds; before: the portal mark absent on the
  panel, after: present at the block of the atlas (the pixel counts);
- the atlas page, the minimap without the portal, and the rest of the
  screen unchanged (sha256/screenshots);
- the report `docs/port/board/reports/C018-REPORT.md`: the cause, the
  numbers, the files changed.

## What not to touch

`docs/port/board/BOARD.md`; `host/`, `tools/`, `port/`; the game data;
saves read-only; no game images/screenshots in the repository (numbers
only); never push main, never merge.
