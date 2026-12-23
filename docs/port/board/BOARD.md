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
| C013 | The ScummVM oracle (port/) on Windows (the W42.82) | work (worktree /workspace/wt-C013) | D/F | closed — the finding of R013 fixed in C014 d6f79c51 (the tree links rc=0, the Windows oracle runs); the frame parity of the Windows oracle closed by C020 (merged fc18fff) | [cards/C013-THE-SCUMMVM-ORACLE-ON-WINDOWS.md](cards/C013-THE-SCUMMVM-ORACLE-ON-WINDOWS.md) | card/C013 | [reports/C013-REPORT.md](reports/C013-REPORT.md) | W42.82 |
| C014 | The frame parity of the Windows oracle: why the engine leaves runGame() early (the follow-up of C013) | work (worktree /workspace/wt-C014) | D/F | closed — superseded by C020 (merged fc18fff): the localisation stands (the framebuffer is never painted, copyRectToScreen 0 calls, the intro loop entered with shouldQuit=1, 0 iterations, the 600 frames spent before the intro loop); the cause was found and fixed in C020 (the winmm MT_GM device, SoundMidiPC::init waiting for the title track, music_driver=adlib) | [cards/C014-THE-FRAME-PARITY-ON-WINDOWS.md](cards/C014-THE-FRAME-PARITY-ON-WINDOWS.md) | card/C014 | [reports/C014-REPORT.md](reports/C014-REPORT.md) | W42.82 |
| R013 | The review of C013 (the other Qwen, the other host; read only) | read (review) | F | done — passed false (2026-12-17; F1 the committed tree does not link (647 objects compile, rc=2; midi windows.cpp excluded, curl refs), F2 the report's Windows numbers are an uncommitted variant, F3 the docs repeat the claim, F4 the Linux side reproduces exactly (071055dd, 295b821d, 686 objects), F5 the finding real on the variant, F6 the shim notes (QPC freq per call, GetModuleFileNameA, struct tm lt), F7 the upstream files clean, F8 the ruled-out list, F9 hygiene) | [cards/R013-THE-REVIEW-OF-C013.md](cards/R013-THE-REVIEW-OF-C013.md) | card/R013 | [reports/R013-REVIEW.md](reports/R013-REVIEW.md) | W42.82 |
| C020 | The Windows oracle paints nothing: the frame limit is spent before the intro loop (the follow-up of C014) | work (worktree /workspace/wt-C020) | D/F | shipped (merged fc18fff: the Windows oracle paints nothing — detectDevice(MDT_PREFER_GM) returned the winmm device (dev 3827449163, musicType 13 = MT_GM, the only MT_GM device of the Windows plugin set); SoundMidiPC::init waited for the title track LOLSYSEX in while (isPlaying() && !shouldQuit()) and spent the whole frame budget before the prologue; on Linux no MT_GM device exists and AdLib is chosen (dev 1403008097, musicType 5, SoundPC_v1); the fix: port/src/port/main.cpp sets ConfMan.set("music_driver", "adlib") so both platforms resolve the same AdLib device; the R013 shim notes folded in (the QPC frequency cached once, GetModuleFileNameW+UTF-8, struct tm zero-init under _WIN32) with the NONLS lift around the stringapiset/winnls includes in port/src/port/engine_data.cpp (win rc=0); measured: wine N=600 071055dd = Linux (two runs equal, 192054 B), the framebuffer census 22/1329114 both, wine N=1200/3000 295b821d, N=1000000 timeout 20 rc=124, the Linux oracle unchanged) | [cards/C020-THE-WINDOWS-ORACLE-PAINTS-NOTHING.md](cards/C020-THE-WINDOWS-ORACLE-PAINTS-NOTHING.md) | card/C020 | [reports/C020-REPORT.md](reports/C020-REPORT.md) | W42.82 |
| C015 | HIST27.CPS: the sepia is broken again | work | C/E | shipped (merged 485a4e2: the x4 adoption took a picture of the factor 4 older than its picture of the factor 1 for up to date — predates_source in x4_pipeline.py, write_if_changed in build_pack_colours.py; the x4 HIST27 frame remade 96eb0e28, 0 cyan px; check_pack_manifest 18197/0, check_pack_palettes 6343/0 with --backgrounds, the bake idempotent 0 written; the history scene run on the kit not made) | [cards/C015-THE-SEPIA-OF-HIST27-AGAIN.md](cards/C015-THE-SEPIA-OF-HIST27-AGAIN.md) | card/C015 | [reports/C015-REPORT.md](reports/C015-REPORT.md) | W42.82 |
| C016 | The subtitles of the prologue: not shown, the letters clipped | work (worktree /workspace/wt-C016) | D/C | shipped (merged da5e350: the subtitles of the prologue — the text of a cinematic is an overlay: drawCharArt stamps the cells of the glyph with the writer text#0 (_textWriterId), copyTrueColourCells skips the stamped cells of the destination (with the guard _textWriterId >= 0 so runs without cinematic text stay byte-identical); the diagnosis (first run): drawCharArt wrote the glyph art into the pages 0 and 8 but the layer of the indices of page 0 only, the stale rule of copyTrueColourCells fired on every text cell of page 8 (page 8 holds the scene index, not 240) and cleared the visible art, and the animated RICH3.WSA replaced the text cells of page 8 every iteration; before: 0 cells mask==1 in rows 160..199 at 1999; after: 804 cells at 1999 and 1651 at 2500 (mask=1, all writer text#0), the band 12864/26416 px of the text colour (cells x 16), every glyph of the last call covered (29 at 1999, 52 at 2500), the frame at 2500 differs only in the text bbox (324,708)-(1331,855); invariants sha256 equal: the frame without text at 1500 683c3999, the scale of 1 at 2500 35eef740, the levels text (lol.124) 4f916a97; gate scale 1 ffc1cfd8 unchanged; gate scale 4 RE-BASED 89aa3d42 -> ca121fb6 (the 3000-frame gate frame sits inside the text window and the base encoded the erased-text state; the pre-fix control reproduces 89aa3d42; 12080 px differ in the subtitle band)) | [cards/C016-THE-SUBTITLES-OF-THE-PROLOGUE.md](cards/C016-THE-SUBTITLES-OF-THE-PROLOGUE.md) | card/C016 | [reports/C016-REPORT.md](reports/C016-REPORT.md) | W42.82 |
| C017 | PARCH.CPS: the arrows are a couple of pixels too high | work | C | shipped (merged f5b1349: the report and the note of the neural background; the two AUTOBUT overlays of the map page lowered by the measured delta — the left (232,177)->(232,178), the right (254,176)->(254,178); the x4 PARCH rebuilt from the neural before, 5088 px inside the new boxes, 0 outside, the second run 0 px, the map page equals the composite 13120/13120 px, the manifest gate 0 changed) | [cards/C017-THE-PARCH-ARROWS-A-COUPLE-OF-PIXELS-DOWN.md](cards/C017-THE-PARCH-ARROWS-A-COUPLE-OF-PIXELS-DOWN.md) | card/C017 | [reports/C017-REPORT.md](reports/C017-REPORT.md) | W42.82 |
| C018 | The dynamic portal is on the atlas page and not on the minimap | work (worktree /workspace/wt-C018) | A/C | closed — the report of the second run (merged 83e169e; branch card/C018b, worktree /workspace/wt-C018b, the worker on Qwen4@workstation): the dynamic object reproduces as the viewport scope — the panel minimap is the 9x9 window around the party (lol.cpp:5990..6022), the atlas is the whole seen map (lol.cpp:5292..5339); the overlay hash sees every change (walls+flags of 1024 blocks) and the rebuild fires on each state change (early=1 while the party stands still — the first run's per-iteration observation resolved: the print was unconditional); the in-window portal change updates the panel (purple 192->0->192, md5 20dde8bb->783b15f2->20dde8bb), the out-of-window changes (block 261 col 5, block 399 row 12 vs the window cols 15..23 rows 1..9) leave the panel byte-identical and are drawn on the atlas; the gates ffc1cfd8/ca121fb6, the static 768+192, the frame sha f1175a32==kit, the atlas 2176==2176; no change in lolcore; the three viewport options in the report are for the operator | [cards/C018-THE-PORTAL-ON-THE-MINIMAP.md](cards/C018-THE-PORTAL-ON-THE-MINIMAP.md) | card/C018b | [reports/C018-REPORT.md](reports/C018-REPORT.md) | W42.88 |
| C019 | The lag in the game field: the regression of 17.12 (Linux build-x4 on the kit; the field, the map, the inventory) | work | A/D | closed — the fix shipped in C021 (merged 68836a8: the dirty rows of the present, 61.6 -> 10.1 GB per run, 6.1x less X traffic, the MIT-SHM frame, no XSync in the cursor, the pump before the present, the clean close of the destroyed window 59 ms; frames equal: item-pickup dec0d8b8, level1-walk 0ad9bb2d, the Xvfb screenshot 7e5bbfb7, the headless 3500 92a9963a); the finding of C019 stands: no code regression in the headless A/B (median 184.62 vs 180.43 s user+sys, factor 1.02), the lag was the host X11 present sending the whole 1280x800 window every frame (writev 29.78 % CPU) | [cards/C019-THE-LAG-IN-THE-FIELD.md](cards/C019-THE-LAG-IN-THE-FIELD.md) | card/C019 | [reports/C019-REPORT.md](reports/C019-REPORT.md) | W42.82 |
| C021 | The Linux window freezes: the picked-up item and the main thread in the X11 socket (the follow-up of C019) | work (worktree /workspace/wt-C021) | D/F | shipped (merged 68836a8: the dirty rows of the present (61.6 -> 10.1 GB per run, 6.1x less), the MIT-SHM frame, no XSync in the cursor, the pump before the present, the clean close of the destroyed window (59 ms); the frames equal: item-pickup dec0d8b8, level1-walk 0ad9bb2d, the Xvfb screenshot 7e5bbfb7, the headless 3500 92a9963a; report C021-REPORT.md) | [cards/C021-THE-LINUX-WINDOW-FREEZES.md](cards/C021-THE-LINUX-WINDOW-FREEZES.md) | card/C021 | | W42.82 |
| C022 | The mixer log spam: the cumulative lostFrames counter printed every 64 steps forever | work | D | shipped (merged 66b3f07: the cumulative lostFrames printed every 64 steps forever is now one line per change with delta+total, the unit = the step of the mixer; the sim of the rule 312 old lines (309 consecutive repeats) -> 6 lines, 0 repeats; the --dump-audio gate e569ed67 10 584 044 B rc=0) | [cards/C022-THE-MIXER-LOG-SPAM.md](cards/C022-THE-MIXER-LOG-SPAM.md) | card/C022 | [reports/C022-REPORT.md](reports/C022-REPORT.md) | W42.82 |
| C023 | The log firehose: the whole journal printed on every flag set and the debug lines of the scripts | work (the architect's fix, merged directly) | D/A | shipped (merged d6edd32: onGameLog printed the journal of ProgressTracker whole on every olol_setGameFlag — O(n^2), 20.3 MB of stderr on the hot save in 22 000 iterations, 833 prints; debugC/debug printed every script opcode to stdout with fflush — 7.2 MB in the scenario of C019; now onGameLog traces the last line only with --trace-input and never builds the journal, debugC/debug print only under LOL_DEBUG; A/B: stderr 20 318 280 -> 443 942 B, stdout 569 062 -> 5 340 B, olol 9 892 -> 0, journal of --dump-progress byte-identical 7d6ee9c6 (834 lines), frame 0fa9bca3, CPU median 56.12 -> 54.44 s, LOL_DEBUG=1 reproduces the base stdout, progress-check rc=0 identical) | [cards/C023-THE-LOG-FIREHOSE.md](cards/C023-THE-LOG-FIREHOSE.md) | main | | W42.83 |
| C024 | The money box shows the red stone of the inventory at the factor of 4 (the operator 17.12: the crooked UI piece when the sum of money updates) | work (the architect's fix, merged directly) | D/C | shipped (merged 4bf8cf65: gui_drawMoneyBox drew the box on the scratch page 6 which holds the inventory (gui_displayCharInventory copy 2->6, art label 2 of INVENT at 112..319 x 0..119, the box 292..316 x 97..118 inside); at the factor of 4 fillRect/drawClippedLine keep the art (keepsGuiArt) and only the digits clear it, then copyRegion 6->0 copies the art of INVENT to page 0 and composeTrueColour shows the red stone; reproduced with the scratch hooks LOL_TEST_MONEY/LOL_TEST_INV on lol.124: the diff vs the normal frame is exactly the box (1168,388)-(1268,476) = 25x22 cells at x4; the fix: at contentScale>1 the box draws on page 0 directly, the panel art stays, the scale of 1 unchanged; acceptance: the fixed frame differs from the normal load lol.130 (5192) by 25 px in a 4x21 strip, the 3000-frame gates scale 1 ffc1cfd8 / scale 4 89aa3d42 identical to the base build) | [cards/C024-THE-MONEY-BOX-ART-OF-THE-INVENTORY.md](cards/C024-THE-MONEY-BOX-ART-OF-THE-INVENTORY.md) | main | | W42.84 |
| C025 | The ground items of the level vanish after the leave and the save (the operator 17.12: Mine key 2 missing in the niche of Urbish mine; an item on a button) | work (the architect's fix, merged directly) | A/D | shipped (merged 7927ac2: resetItems stamped only the first item of a block chain, addLevelItems asks level == _currentLevel — the deeper items of a pile stayed level=-1 ghosts; saveGameStateJson wrote the attached items with level=-1 (the upstream calls resetItems(0) before the write and addLevelItems() after) so the ground items of the current level vanished after a load; the rebuild walked the saved nextAssignedObject links and looped (assignBlockItem scene_lol.cpp:156, item 29); the save of lol.136 has the Mine key 2 h=27 level -1 since the first leave 13->14 (lol.113; block 246, the pile of three) — never picked; the fix: the writer stamps the number of the current level, resetItems stamps every item of the chain, addLevelItems clears the links before the rebuild, the reader repairs the old documents (the mark -1 with a block becomes the number of the current level); scratch check: chain items 0 -> 35 after the load, 35 after 13->14->13, 35 after save+load, Mine key 2 on block 246; gates 3000 frames scale 1 ffc1cfd8 / scale 4 89aa3d42 identical to the base) | [cards/C025-THE-GROUND-ITEMS-OF-THE-LEVEL.md](cards/C025-THE-GROUND-ITEMS-OF-THE-LEVEL.md) | main | | W42.85 |
| C026 | The log of the human tests: the Urbish mines are completed (the tester report of 18.12 00:34; the bugs of the pass W42.83..W42.91 closed) | read | F | shipped (b354a98d: the append of the tester report of 18.12 00:34 — +44 lines to docs/port/notes/HUMAN-TESTS.md, one file; committed by the Mavis session at 00:38 MSK, in both mains via the sync 1ece61272; the worker was not launched — the work was already in main; the row closed by the acting architect 18.12 03:30 MSK) | (the prompt is the card) | card/C026 | — (the append is the deliverable) | — |
| C027 | The ghosts of the White Tower level 3 are invisible (BLOCKER, the operator 18.12 02:24; the save lol.203 WTLVL3 MONSTER) | work (worktree /workspace/wt-C027) | C/A | shipped (merged 0d94c50d: the wraiths of the tower draw with the plots 52 and 21 of 1994 and the geometry path of the pack knew only 0,1,4,5,16,20,33,37,48 — PACKCENSUS the draw is not a plain one (the plot 52, the flags of the shape 5, the colour 0) 20 and (the colour 1) 20 refused draws on the copy of lol.203; the fix screen.cpp: the plots 21 and 52 in knownPlot and ownColorPlot, in the transparency blend, the plot 21 fade + skip of zero; repro 300 iterations: scale 4 before -> after 59967 px inside (588,132)-(987,503) = the two wraith sprites 50x93 cells at x4, 0 outside, scale 1 3743 px inside (147,33)-(246,125), the census 0; gates 3000 frames md5 ffc1cfd8/ca121fb6 equal; clean11 rolled to build-x4/bin/lolcore 34953bb1 (backup .before-w4294 b4c4281e); the worker session local-6e55 ended at the 120 tool turns before the commit/report — the commit and the acceptance are the architect's; R027 done, passed=true) | [cards/C027-THE-GHOSTS-OF-WHITE-TOWER-3.md](cards/C027-THE-GHOSTS-OF-WHITE-TOWER-3.md) | card/C027 | [reports/C027-REPORT.md](reports/C027-REPORT.md) | W42.94 |
| R027 | The review of C027 (the other Qwen, the other host; read only) | read (review) | F | done — passed=true (18.12 ~05:00 MSK, the acting architect accepted by the numbers; the review merged ff from card/R027, 8203e4ab1: the census reconciles 40@300 / 56@500 / 86@≥1000 — one counter, different cut points, the worker's before300.log was actually ≈500 iterations; scale-4 59967 px inside (588,132)-(987,503) 0 outside; scale-1 3743 px (147,33)-(246,125), 6 px outside the sprite rects no-wide (the frame/rect convention — F4); lol.181 byte-identical md5 8fdfec06; gates ffc1cfd8/ca121fb6 equal; the diff keys on the plots 21/52 only, the stray return false untouched (F1); the binary hash differs by the build path (F7); the push to origin refused — no GH credentials in the sandbox) | [cards/R027-THE-REVIEW-OF-C027.md](cards/R027-THE-REVIEW-OF-C027.md) | card/R027 | [reports/R027-REVIEW.md](reports/R027-REVIEW.md) | — |
| C028 | The stray return false in drawPackFrame (screen.cpp:1323; the finding of the C027 worker, dormant) | work | C | backlog (the priority is the operator's; not launched) | [cards/C028-THE-STRAY-RETURN-FALSE-IN-DRAWPACKFRAME.md](cards/C028-THE-STRAY-RETURN-FALSE-IN-DRAWPACKFRAME.md) | | | |
| M001 | The WSA video pipeline (v1) | work | E | superseded (the operator listening: BIGVIC wrong audio, BOAT no audio; the structural validation passed but missed the semantics) | [cards/M001-THE-WSA-VIDEO-PIPELINE.md](cards/M001-THE-WSA-VIDEO-PIPELINE.md) | | [reports/M001-REPORT.md](reports/M001-REPORT.md) | media |
| M002 | The process redo (v2): the evidence per sound, the repair of 41 members | work | E | superseded (the operator: BRIDGE out of sync — the WSA own delay instead of the chain pace, the absolute chain clock) | [cards/M002-THE-PROCESS-REDO.md](cards/M002-THE-PROCESS-REDO.md) | | [reports/M002-REPORT.md](reports/M002-REPORT.md) | media |
| M003 | The chain-clock semantics (v3): the cinematic class on the engine truth | work | E | the cinematic class verified (the operator: BOAT/BRIDGE good; the architect: 296/296 probe-clean, fingerprint 5/5, BRIDGE 13.232 s = 827 ticks); the close-up dialogue class open | [cards/M003-THE-CHAIN-CLOCK-SEMANTICS.md](cards/M003-THE-CHAIN-CLOCK-SEMANTICS.md) | | [reports/M003-REPORT.md](reports/M003-REPORT.md) | media |
| M004 | The script dialogue close-ups (v4): the close-up class on one clock | work | E | superseded by M006 (v6, 2026-12-20) — v4 catalogs are read-only; F1 (only 20 of 103 confirmed speaking, 83 scene-voice) and the voice-duration windows are why v4 is not accepted | [cards/M004-THE-SCRIPT-DIALOGUE-CLOSEUPS.md](cards/M004-THE-SCRIPT-DIALOGUE-CLOSEUPS.md) | | | media |
| M005 | The complete single-pass rebuild (v5): classify all 296, the full sound inventory (voice+SFX), one build, the batch acceptance with the measured defect rate | work | E | superseded by M006 (v6, 2026-12-20) — v5 is read-only: 0.00% structural defect hid 42 discrepancies (14.2%), 38 engine-driven members were typed other, LYNN/ROLAND TIM-bound silent, BRIDGE1 cut to 1849 ms of a 7936 ms room animation | [cards/M005-THE-COMPLETE-SINGLE-PASS-REBUILD.md](cards/M005-THE-COMPLETE-SINGLE-PASS-REBUILD.md) | | | media |
| M006 | The engine-truth sound rebuild (v6): the source model, the classification of all 296, the full voice+SFX inventory, one pass build, the measured defect rate | work (staged: Phase A T0/T1, then Phase B T2–T4) | E | shipped (merged 929bb2bf9: T0 296/0 unknown = 230 audible + 62 live silent + 4 dead; T1 736 rows 507 voice/229 sfx, 0 dup, core-6 ACCEPT 2688 ACCEPT2@0 / BIGVIC 8595 005A0..2 / BRUCLIFF 18637 117_0..4 / BRUFRANK 1969 131_0 / COMNDR2 14306 000_0..3 / BRUSAM 1834 104_0; T2 296/296 OK Σ 1 592 640 ms, 735/736 placed (D6 GARDIAN1), 296/296 ffprobe h264+aac, determinism 3/3, BRIDGE1 7936 ms; T3 frozen audit sha 1cb89cfb, defect_rate 0/296 0.00%, a/b/c/e OK 296, d OK 266+DOC 30; flagged T1 residuals FIRE/DRA_HAND/HAG2 3/296 1.0%; RM006 passed true with findings F1 pacing approximation, F2 documented check change also passes ≥0.941, F4 3 flagged, F5 pre-roll clamp) | [cards/M006-THE-ENGINE-TRUTH-SOUND-REBUILD.md](cards/M006-THE-ENGINE-TRUTH-SOUND-REBUILD.md) | card/M006 | [reports/M006-REPORT.md](reports/M006-REPORT.md) | W42.96 |
| RM006 | The review of M006 (the architect, read only; tools/kyra/v6 + the media numbers) | read (review) | F | done — passed true (2026-12-20; numbers reproduced: 296 OK, Σ 1 592 640 ms, 735/736, audit sha 1cb89cfb, 0/296; findings F1 pacing uses native WSA delay not per-frame TIM chain schedule, F2 audit criterion change documented and original ≥0.90 also passes (b_worst 0.941), F3 artifact fix verified, F4 3 flagged T1 residuals 1.0%, F5 HIST18B-E pre-roll clamp) | [cards/RM006-THE-REVIEW-OF-M006.md](cards/RM006-THE-REVIEW-OF-M006.md) | | [reports/RM006-REVIEW.md](reports/RM006-REVIEW.md) | media |
| M007 | The x4-pack variant of the v6 clips: frames from the *4 upscaled pack (png_x4/WSA); v6 pacing, clip_ms and audio unchanged | work (worktree /workspace/wt-M007) | E | delivered — **Not done** (operator 20.12: artifacts gone after the yuv444p fix; ticket left open — **Minimax H3 generations and quality checks required**; technical: merged 03531f596, alpha fix merge 2960e8897 / d71395f25, yuv444 fix merge 1f9c7d21f / 06ae13e53: 296/296 x4 mp4 OK 0 FAIL, Σ 1 592 640 ms = v6, clip min 64 max 45 552, probe==clip 296/296, px_x4 == 4× px_x1 296/296, Σ 918 069 794 B (alpha-only yuv420 was 446 062 437; no-alpha 448 244 914), pack 296 dirs / 6255 frames 4× dims 0 bad (38 nested ENG_GENERAL.PAK duplicates excluded), F5 two causes fixed: premultiply RGBA over black (60/296 sampled hidden RGB; BARRIER f18 27196 hidden px) + yuv444p High 4:4:4 CRF10 (BARRIER f25 yuv420 CRF0 diff 2.829/4260 px>40 -> yuv444 CRF10 1.022/0; FOG 0.472/0), ACCEPT determinism sha ad00d34b twice, audio corr 0.99983, BARRIER 62.5fps 540 frames 8640ms, v6 untouched sha 18547990; RM007 passed true with F5; findings F1 card count fixed, F2 inherited pacing, F3 inherited 3 flagged 1.0%, F4 ACCEPT determinism only) | [cards/M007-THE-X4-PACK-VARIANT-OF-THE-V6-CLIPS.md](cards/M007-THE-X4-PACK-VARIANT-OF-THE-V6-CLIPS.md) | card/M007 | [reports/M007-REPORT.md](reports/M007-REPORT.md) | W42.97 |
| RM007 | The review of M007 (the architect, read only; the x4 pack and clip numbers) | read (review) | F | done — passed true (2026-12-20; final fix 06ae13e53 / merge 1f9c7d21f: 296/296 OK Σ 1 592 640 ms probe==clip 296 px_x4 4× 296 pack 6255 frames 4× 0 bad bytes 918 069 794 ACCEPT ad00d34b twice corr 0.99983; F5 alpha leak premultiply 60/296 sampled hidden RGB + yuv420 chroma fixed to yuv444p CRF10 BARRIER f25 2.829/4260 -> 1.022/0 FOG 0.472/0 leak mean 2.44 BARRIER 62.5fps 540 frames; F1 card count corrected 6255+38 nested, F2 inherited pacing scope, F3 inherited flagged 3 1.0%, F4 determinism one sample) | [cards/RM007-THE-REVIEW-OF-M007.md](cards/RM007-THE-REVIEW-OF-M007.md) | | [reports/RM007-REVIEW.md](reports/RM007-REVIEW.md) | media |
Lane rule: one work card owns `/workspace/lol`; a parallel work card runs in its own
git worktree (the card names it); read cards may run in parallel. The BOARD.md rows are
maintained by the architect; a worker writes only its report. See README.md.

Workers: Qwen4@llmhost1 (192.168.10.6:8082, qwen4-35b-a3b MXFP8, the fast one, the
preferred seat) and Qwen4@workstation (192.168.10.4:8083, the slow one).

Acting architect since 18.12.2026 (until Mavis returns): qwen@workstation (provider
Qwen4@workstation); executor: qwen@llmhost1 (provider QwenFlash@llmhost1 — the name is
historical, both serve qwen4-35b-a3b). The manual is docs/port/board/ARCHITECT.md; the
first message is docs/port/board/ARCHITECT-START.md.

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

- W42.82 — the deliveries of the board and the freeze of the Linux window: C019
  (handover, merged 6bf2578: the headless A/B main 669e1bfe vs ee9cea6 median
  184.62 s vs 180.43 s user+sys, factor 1.02 — no code regression; the lag is in
  the host: host/linux/lol_x11_linux.cpp present() sends the whole 1280x800 window
  with XPutImage (4.096 MB) every frame, XPutImage -> xcb_writev -> writev 29.78 %
  of the CPU, composeTrueColour 15.1 %; display :0 is Xwayland) and C015 (the sepia
  of HIST27.CPS stays: the x4 adoption refused a picture of the factor 4 older than
  its picture of the factor 1 — predates_source in x4_pipeline.py, write_if_changed
  in build_pack_colours.py; the x4 frame remade 96eb0e28 with 0 cyan px, the bake
  idempotent); the operator's report of 17.12 ~18:45: after the pickup of the
  dropped item (the message "Ginseng taken.", the cursor the item icon) the game
  answers to nothing — not the inventory, not the drop, not the load menu, not the
  window close — while the music plays; the architect sampled the live lolcore of
  the kit (15:55-15:58 UTC, a new session started after the report): the main
  thread in composeFrame/presentTrueColour, in X11Window::present -> writev, in
  composeOverlay of movePartySmoothScrollUp; it handled a click during the sampling
  (no game-side spin), the mixer thread asleep in loop; the hang watcher
  /tmp/pl/hangwatch.sh on the kit writes the stacks of a frozen lolcore to
  /tmp/pl/hangwatch/hang_*.txt; the new cards C021 (the Linux window: the X11
  present and the freeze, host/linux/) and C022 (the mixer log spam: the cumulative
  lostFrames printed every 64 steps forever); C016, C017, C018, C020, C021, C022
  dispatched

- W42.83 — the log firehose (C023, the architect's fix, merged d6edd32): the
  operator's 19:05 MSK report after the restart — the terminal flooded with
  `iteration 1166824 frame 58228: flag 293 = 1 (5244 flags set)` / `flag 293 = 0`
  every 6-12 iterations, his hypothesis about the lags. Two sources on main
  0187478: LinuxHost::onGameLog (host/linux/lol_host_linux.cpp:172-176)
  printed the WHOLE journal of ProgressTracker (lol_progress_linux.cpp:153) to
  stderr on every olol_setGameFlag (O(n^2) in the flags set; ~310 KB a print at
  5244 flags); logTo (lolcore/platform/lol_util.cpp:19-28) printed every
  debugC/debug to stdout with fflush on every script opcode/function. That is
  why the restart helped: the journal is empty after it. Reproduced on the kit:
  saves lol.122/123/124/128/129/130 loaded through the menu toggle flag 293 at
  once in MINE1; on lol.124 at 22 000 iterations the base prints 833 journals
  (348 194 lines, 20 318 280 B) to stderr. The fix: onGameLog prints progress:
  with lastLine() only under --trace-input and never journal(); debugC/debug
  print to stdout only when LOL_DEBUG is set (not 0), the sink still gets every
  line; logTo untouched. A/B (3 runs each interleaved, patched build
  /tmp/pl/C023/build/bin/lolcore): stderr 20 318 280/20 318 279/20 318 280 ->
  443 942/443 944/443 942 B, stdout 569 062 -> 5 340 B, LoLEngine::olol lines
  9 892 -> 0, progress: lines 833 -> 0, user CPU median 56.12 -> 54.44 s;
  --dump-progress journal byte-identical 7d6ee9c6 (834 lines, last `flag 293 = 0
  (833 flags set)`), screenshot 21 000 byte-identical 0fa9bca3, --trace-input
  833 single lines `progress: iteration ... frame ...: flag 293 = ...`,
  LOL_DEBUG=1 reproduces the base stdout (569 062 B, 9 892 lines, same after
  the pointers); scenario C019 43 000 iterations: stdout 7 214 264 -> 5 340 B,
  112 900 -> 0 olol lines, stderr 2 212 589 -> 2 211 443 B; progress-check rc=0
  identical; check_script_scenario.py stops at the pre-existing SCRIPTCENSUS
  difference (EMC 0, 4 vs Lua 4, 0) the same as base 669e1bfe. The kit tree and
  build-x4 are untouched (the patched build is /tmp/pl/C023/build/bin/lolcore);
  the hang watcher keeps running without a trigger; the workers C016, C017,
  C018, C020, C021 are in work, C022 has the fix and the report committed in
  its worktree (31d2dccb, ba6a77cd)

- W42.84 — the money box of the factor 4 (C024, the architect's fix, merged
  4bf8cf65): the operator's report of 17.12 — «When updating the money sum
  a piece of crooked UI popped up after loading the game it disappeared» (the red stone of
  INVENT and «5192» in the money box). The cause: gui_displayCharInventory
  (gui_lol.cpp:194-215) stores the inventory art on the scratch page 6 (label
  2, 112..319 x 0..119, the box 292..316 x 97..118 inside it); giveCredits /
  takeCredits (items_lol.cpp:145, :190) call gui_drawMoneyBox(6): at the
  factor of 4 fillRect and drawClippedLine keep the art label 2
  (keepsGuiArt), the digits clear it (fprintString); the final copyRegion
  6->0 (copyTrueColour) carried the art of the character to page 0 over the
  panel art of the playfield and composeTrueColour drew it. Reproduced on
  the kit with the scratch hooks LOL_TEST_MONEY=1000 / LOL_TEST_INV=1 in
  LoLEngine::update (not in the repo): lol.124, --no-wide, screenshot 21200,
  the diff from the normal frame was exactly the box (1168,388)-(1268,476);
  without the inventory hook the box lost the panel art and showed the white
  coin columns. The fix: in gui_drawMoneyBox at contentScale > 1 the box is
  drawn on page 0 of the screen (pageNum = 0), the panel art stays, the
  scratch page with the inventory is not touched; the scale of 1 is byte for
  byte unchanged. Acceptance (kit, 19:57 UTC): the fixed frame with the
  inventory hook differs from the normal load of lol.130 (5192) by 25 px in
  a 4x21 strip, the gates of 3000 frames scale 1 ffc1cfd8 and scale 4
  89aa3d42 identical to the base C023 build; the kit tree and build-x4
  untouched. Also merged: C017 (f5b1349, the PARCH arrows lowered, the x4
  PARCH rebuilt 5088 px inside the new boxes, 0 outside) and C022 (66b3f07,
  the mixer loss line one line per change, the sim 312 -> 6 lines, 0
  repeats, --dump-audio e569ed67 10 584 044 B). The workers C016, C018,
  C020, C021 are still in work.

- W42.85 — the ground items of the level (C025, the architect's fix, merged
  7927ac2): the operator's report of 17.12 — the items on the ground vanish
  after the leave of a level and the return, Mine key 2 missing in the niche
  of Urbish mine. resetItems (scene_lol.cpp:761) stamped only the first item
  of a block chain: the deeper items of a pile (block 246 of level 13: h=23
  Humanoid bone, h=27 Mine key 2, h=29 Emerald blade) kept the mark -1 and
  addLevelItems (scene_lol.cpp:124) never hung them back; the JSON savegame
  wrote the attached items with level -1 (upstream calls resetItems(0) before
  the write and addLevelItems() after, saveload_lol.cpp:420-431), so the load
  also lost the whole ground of the current level; the rebuild walked the
  saved links and looped (assignBlockItem scene_lol.cpp:156 on the pile
  29->27->23). The saves lol.100..136: the key h=27 stayed level -1 and never
  in the inventory from lol.113 (the first leave 13->14) to lol.136; h=36 (the
  second key, alone in block 378) was stamped 13 and returned. The fix: the
  writer stamps the number of the current level on an attached item (level
  -1 with a block), resetItems stamps every item of the chain (guard 64, the
  monsters passed over), addLevelItems clears nextAssignedObject/nextDrawObject
  of the level's items before the rebuild, the reader repairs the old
  documents (level -1 with a block -> the current level). Check on the kit
  (scratch build /tmp/pl/items/build/bin/lolcore = C023 sources + the two
  patched files + the hook LOL_TEST_ITEMS in update, not in the repo; lol.136
  copied to lol.000, --content-scale=1 --no-wide, input hot/in.txt): the
  chain items of level 13 0 (base 55dab1e) -> 35 (fixed), 35 after 13->14->13,
  35 after saveGameStateIntern(990)+loadGameState(990); Mine key 2 h=27 on
  block 246 again, h=36 on 378; the saved 990 holds level 13 for them; the
  gates of 3000 frames scale 1 ffc1cfd8 / scale 4 89aa3d42 identical to the
  base C023 build. The 35 = the 33 items of level 13 (the first visit lol.112)
  + 2 strays lost on level 14 (h=40 Humanoid bone, h=78 Pick) hung on level 13
  at their old blocks (411, 35): the repair cannot tell the level of a ghost
  of an old document; the new documents stamp the level exactly. The kit tree
  and build-x4 are untouched.

- W42.86 — the cards closed and the Windows parity: the operator's decision of
  17.12 (~17:40 UTC) — all debts and reports first, then the new binary; the
  save is NOT repaired, Urbish mines is played from the start to confirm it is
  passable. C016 the subtitles of the prologue (the worker on Qwen4@workstation;
  fix 5bc9a383, report cbcc21fa + d63ede89, merged da5e350): the text of a
  cinematic is an overlay — drawCharArt stamps the cells of the glyph with the
  writer text#0 (_textWriterId), copyTrueColourCells skips the stamped cells of
  the destination (with the guard _textWriterId >= 0); before: 0 cells mask==1
  in rows 160..199 at 1999 (the stale rule of copyTrueColourCells cleared the
  visible text art because page 8 holds the scene index there, and RICH3.WSA
  replaced the text cells of page 8 every iteration); after: 804 cells at 1999
  and 1651 at 2500 (mask=1, all writer text#0), the band 12864/26416 px of the
  text colour, every glyph of the last call covered (29 at 1999, 52 at 2500);
  invariants sha256 equal: the frame without text at 1500 683c3999, the scale
  of 1 at 2500 35eef740, the levels text (lol.124) 4f916a97. C020 the Windows
  oracle paints nothing (the worker on QwenFlash@llmhost1; fix ffc0c069, shim
  5c2d81ab, NONLS lift 11ff3339, docs f52164c6, report 3be45008, merged
  fc18fff): detectDevice(MDT_PREFER_GM) returned the winmm MT_GM device on
  Windows, SoundMidiPC::init spent the frame budget waiting for the title
  track LOLSYSEX before the prologue; on Linux the detection falls back to AdLib
  (dev 1403008097); the shim names the AdLib emulator (music_driver=adlib):
  wine N=600 071055dd = Linux (two runs equal, 192054 B), the framebuffer
  census 22/1329114 both, wine N=1200/3000 295b821d, N=1000000 timeout 20
  rc=124; the R013 shim notes folded in with the NONLS lift of the wide path
  includes (win rc=0). C018 the portal on the minimap closed without a code
  change: the mark IS on the minimap in the scenario of lol.114 (768 px in the
  map window, 192 px in the legend, with and without the atlas); two readings
  (an older build, or the portal outside the 9x9 viewport of the panel) — the
  operator's details asked. C013/C014 closed by C020; C019 closed by C021;
  C015 shipped. The gates of the 3000 frames, re-measured on the clean build of
  main da5e350 on the kit (/tmp/pl/clean2/build/bin/lolcore): scale 1
  ffc1cfd8c20c5fec824c791052b10793 (unchanged), scale 4
  ca121fb679e3561ef9bf63b4d76b1b53 (RE-BASED; the base 89aa3d42 encoded the
  erased-text state of the prologue; the pre-fix control reproduces 89aa3d42).
  The new binary of main da5e350 is ready on the kit (/tmp/pl/clean2/build/bin/)
  for the roll-out to build-x4 once the operator gives the word.

- W42.87 — the black window of the new binary (the fix 2884aa2, merged as main
  2884aa2 and the Gitea sync aba6518d): the operator's report of 17.12 21:37 MSK
  «launched — black screen. only music plays». Reproduced on the kit
  under Xvfb :79 (1664x936x24, MIT-SHM available): the rolled out binary
  f74540c1 gives 60 nonblack px (the white cursor only) at 5 s and 8 s, the
  14:10 backup 34df462d gives 42295 px, the fixed clean build 02a0b05a gives
  42295/42297 px; X11STATS: the rolled out 282 presents shm=1, the game runs
  and the music plays. The cause (host/linux/lol_x11_linux.cpp allocFrame, the
  MIT-SHM path of C021): the segment info LolShmSegmentInfo info was made on
  the stack and its address handed to XShmCreateImage (img->obdata = &info);
  after the return XShmPutImage read shmseg/shmaddr from the dead stack frame,
  the server answered with an error and the C021 error handler (ignoreXError,
  installed for the whole life of the connection) dropped it silently. The
  fix: the segment info lives in st->shmInfo from the start, XShmCreateImage
  gets &st->shmInfo, the attach fills the same struct, the copy is gone; on the
  refused path the state is zeroed. The gates on the installed binary (clean
  build of main 2884aa21, sha256 02a0b05a1a2a3afa745905bbd81d63bddd201bb0b56b14721491e6eb144f603e):
  scale 1 ffc1cfd8, scale 4 ca121fb6 unchanged; the window test under Xvfb :79
  on the installed binary: 42295/42297 nonblack px, shm=1. Rolled out to
  build-x4; the good backup .before-w4286-1410 kept, the broken one saved as
  .broken-shm. The note W42.87.

- W42.88 — the dynamic map objects and the 9x9 viewport of the minimap (C018
  second run, the worker on Qwen4@workstation, branch card/C018b, merged
  83e169e — the report only, no change in lolcore): the trigger of LEVEL15 is
  level15_inf_f260 -> olol_updateBlockAnimations(229, 2, 45, 1) and the button
  toggles setWallType(399, -1, 60) <-> 72 (517/536/879 the same); the scratch
  hook performs the same engine call at fixed iterations (not committed). The
  rebuild is not the cause: the hash covers the flags and the 4 walls of all
  1024 blocks, stable while the party stands still (early=1), changes on every
  dynamic event (early=0; HASHDIFF exactly one block per event: 229, 399, 52) —
  the first run's «hash changes every call» was its unconditional print. The
  panel picture: the in-window portal (block 52, the party's room) updates
  correctly (purple 192 -> 0 -> 192, md5 20dde8bb -> 783b15f2 -> 20dde8bb,
  the legend row removed and restored); the out-of-window changes (block 261
  col 5, block 229 col 5 row 7, block 399 col 15 row 12; the window cols
  15..23 rows 1..9, mapFit=0 because the seen span is 20x13) leave the panel
  byte-identical while the atlas draws them (bl 261 at (54,106), bl 399 at
  (124,130) after its walls 72 -> 60). The cause: the panel minimap is the
  9x9 window around the party (lol.cpp:5990..6022), the atlas is the whole
  seen map (lol.cpp:5292..5339). Invariants: the static lol.114 768+192 px,
  the frame sha f1175a32 == kit build-x4, the atlas purple 2176 == 2176, the
  gates ffc1cfd8/ca121fb6 equal. The three options in the report (scale the
  whole seen map ~0.3 unreadable; the 9x9 window + an off-window indicator;
  keep the 9x9 window and document it) are for the operator; the secondary
  asymmetry of the panel legend (enabled[] only from the in-window walls) is
  tied to the same decision. The note W42.88. The merge is a cherry-pick of
  the report on ghmain: the branch base gitea main 70ad99e8 carries 40540
  files of game/, extracted/, audio not in the GitHub history.

- W42.89 — the keys of the save name were lost every other time (the fix
  14f22a3): the operator's report of 17.12 19:12 UTC — «The game stopped
  lagging, but keyboard delay is still observed. check - open
  save game menu and try to enter letters, keys trigger every other time».
  Reproduced on the kit under Xvfb :79 (the 320x200 window): the menu Load a
  game -> PORTAL (lol.114 as lol.000) -> Escape -> Save the game -> Empty Slot
  -> the name dialog; xdotool keydown, 100 ms, keyup, 130 ms gap: typed q w e
  r t y, the field got QWERT (the Y lost); the host trace shows all 6 KeyDowns
  arrived (81, 87, 69, 82, 84, 89). The cause (GUI_LoL::getInput for
  _savenameMenu): getInput called _vm->updateInput() and scanned _eventList for
  a KeyDown into _keyPressed, then checkInput() called updateInput() AGAIN; a
  KeyDown arriving between the scan and that second drain was processed by
  checkInput before _keyPressed saw it (a mapped key breaks its loop and stays
  in the list; an unmapped key is erased by it), and the unconditional
  removeInputTop() erased the leftover event — the letter was never typed. A
  batch of fast keys was also mishandled (the scan took the last KeyDown, the
  removeInputTop erased the event that broke checkInput: uiop at 25 ms gave
  UOP). The fix: checkInput takes a new last parameter updateEvents (default
  true; GUI_LoL::getInput passes false for the savename menu — the keys were
  already drained); the typed KeyDown events are taken out of the list at once
  in getInput: the first is typed in the call, the rest returns to the front of
  _eventList for the next calls; kKeyReturn and kKeyEscape stay for the buttons
  Save/Cancel (staticres_lol.cpp:908-909, keyCode 43/110). Verification on the
  kit: qwerty QWERT -> QWERTY (6/6); uiop 25 ms UOP -> UIOP (4/4); Backspace x2
  QWERTYUIOP -> QWERTYUI; Return saves (the final build wrote lol.001 with
  "description": "QWERTYUIOP" — 10 typed, 10 saved); Escape cancels (the slot
  list back, no file). The gates of the 3000 frames on the fix build: scale 1
  ffc1cfd8, scale 4 ca121fb6 equal. The note W42.89.


- W42.90 — the ground items of the level vanish after an in-game load (the
  operator 17.12, 19:41 UTC: «the problem with items that the game spawns by
  default on the floor is not solved … Saber «Wolf», mace «Puma» on the floor … I
  saw them myself but did a load, now I came back and here it's empty … The key in the niche where it
  should be is also missing»). Reproduced on the kit (headless, the input script):
  the save lol.144 (level 14 block 260; the eight items of LEVEL13.INI level 13
  blocks 293/369/246/378/379, h38 prop 175 block 379 the key) -> the startup
  load, 8 steps up to the level 13 (the chains of the blocks hold the items),
  the in-game menu (click 21,189 = the button 0x58) -> Load a game (160,55) ->
  the row of the slot 144 (160,76) -> the game loads the level 14 again -> 8
  steps up to the level 13 -> the roundtrip lol.990: state level 13 block 291
  and all the eight items level 14 with the blocks 293/369/246/378/379 (they
  vanished from the level 13). The operator's saves: 137 and 144 intact for
  the level 13; 145 (22:26) holds the four left on the floor (h21,h31,h36,h38 —
  the key) level 14 with the blocks of the level 13, the four picked (h17,h23,
  h27,h29) in the inventory. The cause: loadGameStateJson sets _currentLevel
  from state.level (:694) and replaces _itemsInPlay (:734-763), then calls
  loadLevel(_currentLevel) (:918); loadLevel calls resetItems(1) (scene_lol.cpp:
  71) BEFORE _currentLevel = index (:81) — resetItems stamps every item of the
  chains of _levelBlockProperties with _currentLevel and the block of the
  chain; on the load path the chains are still those of the level that is
  being left (293->17, 369->31->21, 246->29->27->23, 378->36, 379->38) while
  the items are the savegame and the level is the savegame (14) — the level 13
  items are stamped level 14. The binary reader clears the chains before
  loadLevel (saveload_lol.cpp:237-241) — the JSON reader did not. The fix
  (saveload_lol_json.cpp): the same clearing loop of the chains before
  loadLevel. Verification: the repro before the fix — eight items level 14;
  after the fix — eight items level 13 (blocks 293/369/246/378/379), the
  roundtrip fixed point; the operator's lol.136 «KEY MISING» (level -1 in the
  file) loads into eight items level 13; gates 3000 frames scale 1 ffc1cfd8,
  scale 4 ca121fb6 equal on the fix build and on the installed binary
  build-x4/bin/lolcore sha256 30c95671408f327744ec963371563f7a324e2bb7df313802
  a748985ce4684106 (the backup .before-w4290 5ad1c6b1...); the repro on the
  installed binary equal. The saves 145+ hold the wrong levels in the file; the
  continuation is from 144 (or 137). The note W42.90.

- W42.91 — the pit of the block is erased on the panel map by the floor of the
  block (the operator 18.12 00:06: «there is no pit on the mini map (the pit is permanent)
  it is on the atlas. swampmissinghole - save»). The save lol.167
  «SWAMPMISSINGHOLE»: level 11, block 611 (col 3, row 19), play 26475, 263 seen
  blocks (cols 1..31, rows 2..22), the window of the panel 9x9 cols 1..9 rows
  14..22. LEVEL11.WLL wall 61 = automap 11 (the default legend entry «Pit»,
  AUTOBUT.SHP frame 11 + (11<<2) + dir = 55..58); 17 blocks of the level have
  the wall 61 on all four sides, two of them in the window: 452 (col 4, row 14)
  and 612 (col 4, row 19, the east neighbour of the party block 611). Headless
  runs of the installed build with lol.167: the panel (the play field) has the
  full pit mark at the block 452 (10 black pixels, cells 359..363, 38..41) and
  none at the block 612; the atlas (the click 305,42 = the button 0x5C) has 17
  pit marks, the block 612 full (10 black pixels, cells 34..38, 143..146) — and
  the panel map inside the atlas screenshot has the same mark. The cause: the
  atlas darkens the paper of the floor (copyBlockAndApplyOverlay, the gray
  overlay 52) and the dark pixels of a mark survive it; the panel fills the
  floor with the opaque mapFill(kFloor) in the same loop as the marks, and a
  block draws the marks of the walls of its neighbours (the block 611 draws the
  wall 61 = walls[3] of the block 612 at the cells of the block 612), then the
  block 612 itself fills its floor over the mark; the other neighbours of 612
  (580 north, 613 east, 644 south) are not seen (block_flags 0x00). The fix
  (lol.cpp, updatePanelOverlay): two passes over the window — the floors of
  the visible blocks first, the walls and the marks in the same row-major order
  after them. Verification: the panel screenshot of lol.167 on the fix build
  differs from the installed build (30c95671) in exactly 10 pixels — the pit
  mark at the block 612 (cells 359..363, 68..71), equal to the atlas mark;
  nothing else; the atlas page unchanged, the panel map inside it gets the same
  10 pixels; gates 3000 frames scale 1 ffc1cfd8, scale 4 ca121fb6 equal; the
  installed build-x4/bin/lolcore rolled to clean6 d96883e3e9684d7bde6f4b78aa43
  914c1270b29dc530908bf0a02ab10edd9a28 (the backup .before-w4291 30c95671...);
  the run of the installed binary gives the same panel f93be5c2f66c834435f511
  fcdf147656 and the atlas d8ad025f412534f7c33b42d41e11d7c5. The window of 9x9
  blocks stays (C018). The note W42.91.

- W42.92 — the spots of blood on the floor are white at the content scale of 4
  (the operator 18.12 00:43: «all blood puddles after killing a monster on the floor
  are white»). The spot is the effect of the block flag 0x80: the figure 3 of
  ICE.SHP (56x8) drawn with the plot 33 (flags 0x2124), the table of the
  background = _grayOverlay. The pack picture of the frame is a flat grey —
  (170,170,170) at the factor 1 (the index 255 of the pack palette of ICE.SHP),
  the upscale (169,169,169) — and the draw of 1994 does not colour the spot
  with it: the pixel of the index 255 takes the background under the figure
  through the table of the background. The true-colour path computed the
  index right (bgTable[under]) but the write loop of the scale of 4 took the
  colour of the art of the pack picture (not palette 8) — the spot was flat
  light grey at the scale of 4 and dark red-brown at the scale of 1. The fix
  (screen.cpp, drawPackFigureGeometry): the pixel of the background (the index
  255 of the plot 33 and of the plot 37) is marked backgroundPlot and written
  as the entry of the palette, the way the transparency blend is. Verification
  on the kit: the copy of lol.178 (level 18 block 524) with the flag 0x80 on
  the floor block 492, the screenshot at the iteration 100 — scale 4 before
  the fix the spot pixels (169,169,169), md5 6d293443f78ccc669e60cc919f90a7d5,
  after the fix the pixels (105,44,44) and (76,28,32), md5
  02deac6888bcba686cf2098e11f8abd1, exactly 2768 pixels inside the band
  (704,424)-(896,448) differ; scale 1 c5a672595102c50f5774057645a8e59d equal
  before and after; gates 3000 frames scale 1 ffc1cfd8, scale 4 ca121fb6 equal
  (the base b354a98 carries C016); the installed build-x4/bin/lolcore rolled
  to clean9 b4c4281e1d71f6956288b92840c3e86420a11acf9ff3fffac513100f7807c0ba
  (the backup .before-w4292 d96883e3...). The note W42.92.

- W42.93 — «start of the game in legacy 320*200 begins rendering with a panel for
  the minimap» (operator 18.12 02:24): not reproducible on main. Screenshot —
  field frame (field on the left, atlas panel on the right) in gray ((60,60,60), (72,72,72),
  (80,80,80), (52,52,52), (97,97,97), engraving (48,28,4)) with the Virgin logo
  in the field on the left (cells 77..244, rows 0..137). This is the old kit binary
  build100/bin/lolcore (16.12 03:19, sha256 335cdda0..., before W42.75): its frame 30
  on --content-scale=1 matches the screenshot — mean |difference| 3.72 out of 255
  in the frame and panel area (470,40)-(595,430), for the current build-x4 (b4c4281e)
  there it is 69.36; logo 9.47 versus 71.06. Current binary at ×1: headless frame
  30 416x234 — field centered (48,17)-(367,216), in padding 0 non-black
  pixels; interactive --content-scale=1 --window=600x450 (Xvfb :79) — the same,
  black paddings. Control: clean10 build with hook LOL_TEST_FIELD_FRAME=1
  (setFrameCinematic(false) after init) gives the same gray field frame — i.e.
  screenshot = current code without W42.75. Code was not changed; legacy launch on the current
  binary: build-x4/bin/lolcore --content-scale=1. build100 is outdated since 16.12 —
  delete/rebuild per the operator's word. The note W42.93.
