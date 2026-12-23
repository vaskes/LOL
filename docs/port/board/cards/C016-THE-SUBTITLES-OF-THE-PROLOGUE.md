# C016 — The subtitles of the prologue: not shown, and the letters are clipped

Lane: work (code: `lolcore/`; branch `card/C016`)
Area: D/C (the text of the cinematic)
Status: backlog (the operator's report of 17.12)
Card date: 2026-12-17, base: main 7a11585

## The report

The operator (17.12.2026): "Minor bug: subtitles in prologue are not shown,
and where they do appear — letters are clipped". The prologue is the TIM
`LOLINTRO.TIM` / `LoLEngine::showIntro` (the storybook, the camp of the tent
`TENT.WSA`, `PIGGY.WSA`; the frame of the cinematic W42.75) and the title
of `processPrologue`.

## The facts (main 7a11585)

- the text of the cinematic: `TIMInterpreter::displayText(uint16 textId,
  int16 flags)` at `lolcore/game/script/script_tim.cpp:~466`; the line
  printing at `script_tim.cpp:556..561` (`printText(str, (320 - width) >> 1,
  160 + heightAdd, 0xF0, 0x00)` for flags >= 0, `printText(str, (320 - width)
  >> 1, 188, 0xF0, 0x00)` for flags < 0), `setTextAsArt(true)` and
  `setCinematicPage(_drawPage2)` at lines 534/535 and 632/633, the restore
  of the text area via `copyTrueColour(3, _drawPage2, 0, 160, 0, 160, 320,
  40, false)` at ~`script_tim.cpp:478-489`;
- `Screen::drawCharArt` at `lolcore/game/graphics/screen.cpp:6532..6595`:
  the glyph goes into `_tcMask`/`_tcIndex` of the pages {`_curPage`,
  `_cinematicPage`}; the bounds `cx >= SCREEN_W || cy >= _screenHeight`
  cut the glyph; the trace `LOL_TRACE_TEXT` prints "TEXT: the glyph ... is
  a picture of the factor of 4 (page %d, the page of the cinematics %d)";
  the call at `screen.cpp:6511` needs `_trueColour && _contentScale > 1 &&
  _textAsArt && !useOverlay && !_isSegaCD && _fontIsPack[_currentFont]`;
- the frame of the cinematic (W42.75): the field of the game in the middle
  of the 416x234 frame (columns 48..367, rows 17..216), black padding of 48
  and 17 cells; `composeFrame()` paints the whole frame black,
  `presentTrueColour()` composes the field at `frameLeft()`/`frameTop()`;
  `docs/port/notes/W42.75-THE-FRAME-OF-THE-CINEMATIC.md`;
- the dirty rect of the character in `screen.cpp` (`addDirtyRect(x, y,
  charWidth, charHeight)`) is called only when `_curPage == 0 ||
  _curPage == 1`.
- the test scenarios of the kit: `host/linux/tests` and the scripted runs
  of the intro/prologue (the recipe of `10-KIT-RECIPES.md`).

## What to do

1. Reproduce on the kit (Linux `build-x4`, `--content-scale=4` and the
   frame of the field): run the intro/prologue to the storybook page with
   the subtitles; take the screenshots at the moments the TIM shows the
   text (`LOL_TRACE_TEXT=1` gives the glyph trace). Compare the screen
   with the text layer (`copyTrueColour`) and without.
2. Find why the text does not appear (the mask/index of the page not
   copied by `checkedPageUpdate`, the dirty rect not set for the page of
   the cinematics, the block of 320x40 restored over it, `_fontIsPack` or
   `_contentScale` condition false, the flags < 0 path at the row 188,
   the coordinates in the field vs the frame) and why the glyphs that do
   appear are clipped (the bounds of `drawCharArt`, the row of the block,
   the height `charHeight` vs `cellHeight`, the page copy region).
3. Fix in `lolcore/`; the levels text path (`_textAsArt == false`) must not
   move; the intro frames without text must stay byte-identical.

## Acceptance (numbers)

- on the kit the prologue subtitles are shown fully: the screenshots of
  the storybook pages (at least the pages with the text), the glyph count
  in the `LOL_TRACE_TEXT` trace vs the glyphs drawn in the screen (a
  census: the pixels of the text colour in the frame);
- the intro frames without text equal to main (sha256 of the screenshots);
- the levels text (a save with a dialogue) unchanged;
- the report `docs/port/board/reports/C016-REPORT.md`: the cause, the
  numbers, the files changed.

## What not to touch

`docs/port/board/BOARD.md`; `host/`, `tools/`, `port/`; the game data;
saves read-only; no game images/screenshots in the repository (numbers
only); never push main, never merge.
