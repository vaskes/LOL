# The board

Areas: **A** engine / mechanics, **B** scripts (EMC/Lua/TIM), **C** true-colour
renderer (pack, plot, WSA), **D** GUI / host, **E** data / pipelines, **F** acceptance,
**G** triage (operator report -> reproducible scene -> card).

| ID | Title | Lane | Area | Status | Card | Branch | Report | Wave |
|----|-------|------|------|--------|------|--------|--------|------|
| C001 | The cast of the Fireball: run the W42.76 fix and measure it | work | C/A | shipped | [cards/C001-FIREBALL-CAST.md](cards/C001-FIREBALL-CAST.md) | card/C001 | [reports/C001-REPORT.md](reports/C001-REPORT.md) | W42.78 |
| C002 | The gates on a clean clone of the kit | work (worktree /workspace/wt-C002) | F | shipped | [cards/C002-THE-GATES-ON-A-CLEAN-CLONE.md](cards/C002-THE-GATES-ON-A-CLEAN-CLONE.md) | card/C002 | [reports/C002-REPORT.md](reports/C002-REPORT.md) | W42.78 |
| C003 | DARK.WSA: the offscreen decode of the page member on the level 28 scene | work | C | backlog | [cards/C003-DARK-WSA.md](cards/C003-DARK-WSA.md) | | | |
| C004 | The plot 3 draws in the census of the portal run | read | C | backlog | [cards/C004-THE-PLOT-3-CENSUS.md](cards/C004-THE-PLOT-3-CENSUS.md) | | | |
| C005 | The flying Fireball: the plot 20 in knownPlot and the blend | work | C/A | verified (merged b19fbb6: the plot 20 in knownPlot and the transparency blend of the pack geometry; R005 passed false on the census — 0 refusals, 19 draws, field pixels 0 at 49001/49010/49020; the operator's run of 17.12 on the kit build-x4 (the tree carries the fix): the three fireballs of the spell fly as they should — the visual acceptance) | [cards/C005-THE-FLYING-FIREBALL-PLOT-20.md](cards/C005-THE-FLYING-FIREBALL-PLOT-20.md) | card/C005 | [reports/C005-REPORT.md](reports/C005-REPORT.md) | W42.82 |
| R005 | The review of C005 (the other Qwen, the other host; read only) | read (review) | F | done — passed false (2026-12-17; census verified, the field pixels 0; the follow-up is the architect's) | [cards/R005-THE-REVIEW-OF-C005.md](cards/R005-THE-REVIEW-OF-C005.md) | | | |
| C006 | The UI integrity: the nearest x4 of AUTOBUT.SHP and GAMESHP.SHP | work (worktree /workspace/wt-C006) | E/C | verified (merged d7b46c7; R006 passed true) | [cards/C006-THE-NEAREST-X4-OF-AUTOBUT-AND-GAMESHP.md](cards/C006-THE-NEAREST-X4-OF-AUTOBUT-AND-GAMESHP.md) | card/C006 | [reports/C006-REPORT.md](reports/C006-REPORT.md) | W42.79 |
| R006 | The review of C006 (the other Qwen, the other host; read only) | read (review) | F | done — passed true (2026-12-17; no finding) | [cards/R006-THE-REVIEW-OF-C006.md](cards/R006-THE-REVIEW-OF-C006.md) | | | |
| C007 | The UI integrity: the baked controls of PLAYFLD.CPS and PARCH.CPS redrawn from the nearest GAMESHP frames | work (worktree /workspace/wt-C007) | C/D | verified (merged 796f5c6, corrected d806448: the PARCH map-page buttons are AUTOBUT.SHP frames 0/1 overlays; R007 passed true: 10/10 + 2/2 exact, idempotent 0 px, dry-run 136/0/0; F1 stale docstrings, F2 one gold px (261,192) uncovered) | [cards/C007-THE-BAKED-CONTROLS-OF-PLAYFLD-AND-PARCH.md](cards/C007-THE-BAKED-CONTROLS-OF-PLAYFLD-AND-PARCH.md) | card/C007 | [reports/C007-REPORT.md](reports/C007-REPORT.md) | W42.79 |
| R007 | The review of C007 (the other Qwen, the other host; read only) | read (review) | F | done — passed true (2026-12-17; 10/10 PLAYFLD + 2/2 PARCH overlays exact, 5088 px inside/0 outside, idempotent 0 px, dry-run 136/0/0, manifest 23262/0, map page 13120/13120; findings F1 the stale docstrings of x4_pipeline.py, F2 one uncovered gold px (261,192)) | [cards/R007-THE-REVIEW-OF-C007.md](cards/R007-THE-REVIEW-OF-C007.md) | | | |
| C008 | The two platforms: PLATFORM=windows, the core compiles for Windows (the story W42.80) | work (worktree /workspace/wt-C008) | D/E | verified (merged 05e6cd2: 105 objects = 79 cpp + 26 lua, pe-x86-64, 0 errors, 0 source fixes; Linux all rc=0, 600-frame sha ac879725 equal to build-x4; report finding: the card's 103 was the probe undercount — the two CORE_SRCS) | [cards/C008-THE-TWO-PLATFORMS-BUILD.md](cards/C008-THE-TWO-PLATFORMS-BUILD.md) | | | W42.80 |
| C009 | The Windows host, headless: CLI, clock, files, saves, script, progress, mixer timeline (host/windows) | work (worktree /workspace/wt-C009) | D | verified (merged 53ee72d: 9 files, 2666 lines; wine64 vs Linux of the same sources: A menu 43f0ff1d, B map page dce95158, palette ef115a0e — all equal; exe PE32+ static, KERNEL32/msvcrt only; --interactive → C010 message rc=2; findings: winsock s_host macro, wine CRLF logs, log interleave, mixer lines) | [cards/C009-THE-WINDOWS-HOST-HEADLESS.md](cards/C009-THE-WINDOWS-HOST-HEADLESS.md) | | | W42.80 |
| C010 | The Windows window: --interactive on Win32 (frame, keyboard, mouse) | work (worktree /workspace/wt-C010) | D | verified (merged 3cdd7c3: 6 files, 936/29; interactive under xvfb-run wine64 == headless == Linux A 43f0ff1d, 2 runs rc=0, window shown 451/1012; exe PE32+ GDI32/KERNEL32/msvcrt/USER32; Makefile -lgdi32 windows only) | [cards/C010-THE-WINDOWS-WINDOW.md](cards/C010-THE-WINDOWS-WINDOW.md) | | | W42.80 |
| C011 | The Windows sound: the mixer device and --dump-audio under wine | work (worktree /workspace/wt-C011) | D | verified (merged abe6216: mixer 603 lines + -lwinmm wall-clock waveOut; dump e569ed67 win==lin==kit build-x4, 600 s-cap parity 3935cdba 52920044 B 4203473 nonzero samples; scenario A 43f0ff1d unchanged; the mixer lines in the log; finding: wall smoke 600 it no mixer lines (startup/intro state) | [cards/C011-THE-WINDOWS-SOUND.md](cards/C011-THE-WINDOWS-SOUND.md) | | | W42.80 |
| C012 | The Windows tree: tools/build_windows.sh, dist-win, the docs | work (worktree /workspace/wt-C012) | E/D | verified (merged 84cd76a: build_windows.sh rc=0, toolchain check exit 1, dist-win lolcore.exe 41599695 PE32+ + run-lol.bat + README-WINDOWS.txt no data, parity 43f0ff1d, 112 objects; docs README/10-KIT-RECIPES 9/00-PORT-MAP/30-STATE) | [cards/C012-THE-WINDOWS-TREE-AND-THE-DOCS.md](cards/C012-THE-WINDOWS-TREE-AND-THE-DOCS.md) | | | W42.80 |
| R008 | The review of the Windows story (the other Qwen, the other host; read only) | read (review) | F | done — passed true (2026-12-17; every acceptance number re-reproduced on the kit: A 43f0ff1d, B dce95158, palette ef115a0e, dumps e569ed67 three-way + 3935cdba 600 s-cap, interactive ×2 rc=0, script rc=0 + dist-win 3 files, toolchain check rc=1; findings R1 shared wine prefix, R2 two stale docs lines fixed, R3 window-show count timing) | [cards/R008-THE-REVIEW-OF-THE-WINDOWS-STORY.md](cards/R008-THE-REVIEW-OF-THE-WINDOWS-STORY.md) | | | W42.80 |
| C013 | The ScummVM oracle (port/) on Windows (the W42.82) | work (worktree /workspace/wt-C013) | D/F | delivered + reviewed: R013 passed false (the committed tree did not link — g_WINDOWS_type from the excluded midi/windows.cpp and the curl refs of the kept http files; the report's Windows numbers were an uncommitted kit variant; the Linux side and the finding reproduce) — fixed in C014 d6f79c51 | [cards/C013-THE-SCUMMVM-ORACLE-ON-WINDOWS.md](cards/C013-THE-SCUMMVM-ORACLE-ON-WINDOWS.md) | card/C013 | [reports/C013-REPORT.md](reports/C013-REPORT.md) | W42.82 |
| C014 | The frame parity of the Windows oracle: why the engine leaves runGame() early (the follow-up of C013) | work (worktree /workspace/wt-C014) | D/F | delivered (handover 2026-12-17; branch card/C014 c92381e8, d6f79c51: the Makefile restored — the Windows oracle links rc=0; the cause localised: the Windows framebuffer is never painted — copyRectToScreen 0 calls, showIntro loop entered with shouldQuit=1, 0 iterations, the 600 frames spent before the intro loop; the parity NOT fixed; the follow-up C020) | [cards/C014-THE-FRAME-PARITY-ON-WINDOWS.md](cards/C014-THE-FRAME-PARITY-ON-WINDOWS.md) | card/C014 | [reports/C014-REPORT.md](reports/C014-REPORT.md) | W42.82 |
| R013 | The review of C013 (the other Qwen, the other host; read only) | read (review) | F | done — passed false (2026-12-17; F1 the committed tree does not link (647 objects compile, rc=2; midi windows.cpp excluded, curl refs), F2 the report's Windows numbers are an uncommitted variant, F3 the docs repeat the claim, F4 the Linux side reproduces exactly (071055dd, 295b821d, 686 objects), F5 the finding real on the variant, F6 the shim notes (QPC freq per call, GetModuleFileNameA, struct tm lt), F7 the upstream files clean, F8 the ruled-out list, F9 hygiene) | [cards/R013-THE-REVIEW-OF-C013.md](cards/R013-THE-REVIEW-OF-C013.md) | card/R013 | [reports/R013-REVIEW.md](reports/R013-REVIEW.md) | W42.82 |
| C020 | The Windows oracle paints nothing: the frame limit is spent before the intro loop (the follow-up of C014) | work (worktree /workspace/wt-C020) | D/F | in work (2026-12-17) | [cards/C020-THE-WINDOWS-ORACLE-PAINTS-NOTHING.md](cards/C020-THE-WINDOWS-ORACLE-PAINTS-NOTHING.md) | card/C020 | | W42.82 |
| C015 | HIST27.CPS: the sepia is broken again | work | C/E | backlog (the operator's report of 17.12) | [cards/C015-THE-SEPIA-OF-HIST27-AGAIN.md](cards/C015-THE-SEPIA-OF-HIST27-AGAIN.md) | | | |
| C016 | The subtitles of the prologue: not shown, the letters clipped | work | D/C | backlog (the operator's report of 17.12) | [cards/C016-THE-SUBTITLES-OF-THE-PROLOGUE.md](cards/C016-THE-SUBTITLES-OF-THE-PROLOGUE.md) | | | |
| C017 | PARCH.CPS: the arrows are a couple of pixels too high | work | C | backlog (the operator's report of 17.12) | [cards/C017-THE-PARCH-ARROWS-A-COUPLE-OF-PIXELS-DOWN.md](cards/C017-THE-PARCH-ARROWS-A-COUPLE-OF-PIXELS-DOWN.md) | | | |
| C018 | The dynamic portal is on the atlas page and not on the minimap | work | A/C | backlog (the operator's report of 17.12) | [cards/C018-THE-PORTAL-ON-THE-MINIMAP.md](cards/C018-THE-PORTAL-ON-THE-MINIMAP.md) | | | |
| C019 | The lag in the game field: the regression of 17.12 (Linux build-x4 on the kit; the field, the map, the inventory) | work | A/D | backlog (the operator's report of 17.12; the regression) | [cards/C019-THE-LAG-IN-THE-FIELD.md](cards/C019-THE-LAG-IN-THE-FIELD.md) | | | |

Lane rule: one work card owns `/workspace/lol`; a parallel work card runs in its own
git worktree (the card names it); read cards may run in parallel. The BOARD.md rows are
maintained by the architect; a worker writes only its report. See README.md.

Workers: Qwen4@llmhost1 (192.168.10.6:8082, qwen4-35b-a3b MXFP8, the fast one, the
preferred seat) and Qwen4@workstation (192.168.10.4:8083, the slow one).

## Shipped waves (last)

- W42.74 — the two pits of the swamp; the button of the backpack over the atlas
- W42.75 — the frame of the cinematic (the black padding of 48x17 cells)
- W42.76 — the scroll and the portrait of the dialogue; DWIGHT2-4.WSA; the fireball
  (the fix is in, the cast run was not made — card C001)
- W42.77 — PUMP1.WSA (the flag 0x08); the portal (the plot 48); the ice blue of the
  freeze of the swamp (the numeric tint)
- W42.78 — the first two deliveries of the board: C001 (the Fireball is spell id 3 and
  draws with the plot 20, the W42.76 plot-16 fix does not apply) and C002 (both gates
  green on a clean clone of the kit); the review policy and the triage
- W42.79 — the UI integrity of the factor 4: C006 (AUTOBUT.SHP and GAMESHP.SHP are
  always the nearest neighbour x4; the rule NEAREST_MEMBERS of x4_pipeline.py, the state
  of the two members stale under seedvr2; 333 of 333 exact) and C007 (the two CPS
  PLAYFLD.CPS and PARCH.CPS keep the neural background; the 12 baked controls — 10 of
  PLAYFLD, 2 arrows of PARCH — are redrawn from the nearest x4 of the GAMESHP 74..84
  sprites by tools/graphics/edit_ui_cps.py, 71040 px, the hook apply_ui_cps_edits after
  the CPS block so a re-bake cannot undo it; the game shows the crisp buttons)

- W42.80 — the Windows story: the port builds and runs on Windows x64 (MinGW-w64
  cross from the Linux kit): C008 PLATFORM=windows (105 core+lua objects, 112 with
  the host, PE32+), C009 host/windows headless (wine == Linux: A 43f0ff1d, B dce95158,
  palette ef115a0e), C010 the Win32 window (interactive == headless under xvfb),
  C011 the winmm sound (dump e569ed67 three-way, 600 s-cap 3935cdba), C012 the release
  tree (tools/build_windows.sh, dist-win, the docs); the merged exe 41849857 bytes,
  DLL GDI32/KERNEL32/msvcrt/USER32/WINMM; R008 passed true (R1 the shared wine prefix,
  R2 stale docs fixed, R3 timing note); the Linux kit unchanged (build-x4 untouched)

- W42.81 — the README of the two platforms, the GitHub metadata and the CI:
  the README (title, THE GOAL, THE TWO PLATFORMS, the two front ends, step 0,
  step 2 "The build on Linux" / "The build for Windows x64" with
  tools/build_windows.sh and dist-win, step 7 "Linux" / "Windows x64" with
  run-lol.bat and wine64, THE CONTINUOUS CHECKS) shows two paths — Linux and
  Windows; the GitHub description and topics name both platforms (14 topics:
  + cross-platform, mingw-w64, win32, windows); .github/workflows/ci.yml runs
  two jobs on push/PR: linux (make all + independence 0 violations,
  json-reader-check ALL PASSED, progress-check, surface-rgba-check PROBLEMS 0,
  the no-argument smoke rc=2) and windows (tools/build_windows.sh, PE32+
  pei-x86-64, DLL whitelist gdi32/kernel32/msvcrt/user32/winmm, dist-win 3
  files, the wine64 smoke rc=2); the first run 50075074887 on main 9ce0443b
  success, both jobs success; the gates that need the CD stay on the kit
