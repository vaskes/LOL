# The board

Areas: **A** engine / mechanics, **B** scripts (EMC/Lua/TIM), **C** true-colour
renderer (pack, plot, WSA), **D** GUI / host, **E** data / pipelines, **F** acceptance,
**G** triage (operator report -> reproducible scene -> card).

| ID | Title | Lane | Area | Status | Card | Branch | Report | Wave |
|----|-------|------|------|--------|------|--------|--------|------|
| C001 | The cast of the Fireball: run the W42.76 fix and measure it | work | C/A | delivered 2026-12-17 | [cards/C001-FIREBALL-CAST.md](cards/C001-FIREBALL-CAST.md) | card/C001 | [reports/C001-REPORT.md](reports/C001-REPORT.md) | |
| C002 | The gates on a clean clone of the kit | work | F | backlog | [cards/C002-THE-GATES-ON-A-CLEAN-CLONE.md](cards/C002-THE-GATES-ON-A-CLEAN-CLONE.md) | | | |
| C003 | DARK.WSA: the offscreen decode of the page member on the level 28 scene | work | C | backlog | [cards/C003-DARK-WSA.md](cards/C003-DARK-WSA.md) | | | |
| C004 | The plot 3 draws in the census of the portal run | read | C | backlog | [cards/C004-THE-PLOT-3-CENSUS.md](cards/C004-THE-PLOT-3-CENSUS.md) | | | |

Lane rule: one `work` card in_progress at a time (the worker tree is shared); `read`
cards may run in parallel. See README.md.

## Shipped waves (last)

- W42.74 — the two pits of the swamp; the button of the backpack over the atlas
- W42.75 — the frame of the cinematic (the black padding of 48x17 cells)
- W42.76 — the scroll and the portrait of the dialogue; DWIGHT2-4.WSA; the fireball
  (the fix is in, the cast run was not made — card C001)
- W42.77 — PUMP1.WSA (the flag 0x08); the portal (the plot 48); the ice blue of the
  freeze of the swamp (the numeric tint)
