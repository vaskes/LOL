# TASK-W5 — palette in the 3D scene: find the cause and fix it

## 0. What is happening (facts, measured by the arbiter)

At frame N=4000 the port draws a real 3D room, but the colors "drift apart" (magenta/green
across the whole scene: walls, floor, furniture). **The `lolport` reference at the same N gives the same picture with the same
palette** ⇒ the cause is common to both sides: either the data or the shared palette-loading code.
This is not a "port transfer" defect — it is a shared defect of the harness.

### What the measurements rule out

1. **No data is lost.** Full audit of the original PAKs against the tree: **1163 of 1163**
   members are in place, 2 files differ in content (French `LORESFX.ADL`,
   `PORTCUL.VOC` — different languages, not corruption).
2. **This is not "SHP with multiple sprites".** The screen palette comes from separate `.PAL` files,
   the file name is set by the script: `LoLEngine::tlol_loadPalette`
   (`lolcore/game/script/script_lol.cpp:2379`) → `_screen->loadPalette(palFile, …)`.
   The `.PAL` format is 768 bytes (256 colors × 3, 6 bits per channel); `MONSTERS.PAL` is 3360 bytes
   (multiple palettes). The contents look great.
3. **There is no mixing of editions in the tree.** `extracted/` is the unpacking of the CD image (`game/_iso/`),
   and the CD carries the DOS scripts with it; `flags.isTalkie = true` is correct. The operator's decision:
   we work with the CD version, the three-language one; the DOS floppy (`game/data/`) is a reference and does not go into the work
   (`docs/port/DATA-SOURCES.md`).

### So the cause is in how the palette reaches the screen

Candidates to check in order (each with a measurement, not a guess):

1. **Who loads the `.PAL` and from where.** Trace the chain: file name from the script → file search
   (`SearchManager`, search paths) → read → `Screen::loadPalette` → screen palette.
   If the file is not found or the wrong one is read — that is the defect (path/search/format).
2. **Palette format for talkie.** In the CD release the palette may be 8-bit rather than 6-bit
   (or vice versa). Check the conversion in `Screen::loadPalette` against what is in the files
   (`.PAL` 768 bytes ⇒ 6 bits per channel).
3. **Who switches the screen palette.** `tlol_loadPalette` → `_screen->setScreenPalette(...)`
   and palette fades (`tlol_setupPaletteFadeEx`, `copyPalette`, `getFadeParams`).
4. **Whether the scene matches between the port and the reference.** If it matches but the palettes differ — look
   for the discrepancy in the palette loading code; if it does not match — the issue is in the data/path.

### A reference that can be measured

An unstripped ScummVM is built: `/workspace/build/ref-scummvm/scummvm` (68 MB). It detects the
edition from the data itself, supports `--screenshotpath=PATH`, runs under Xvfb, and the screenshot is taken with `xdotool`
or `import`. This is the reference for "how it should look".

## 1. Task

1. **Trace the palette path** (item 0, candidates 1–3) and record the facts: which file
   is requested, whether it is found, how many bytes were read, which values reached the screen
   palette. The trace goes in the report, with numbers.
2. **Compare with the reference** on the SAME tree: build the port and the reference, capture a frame in
   a 3D scene (with the current tree this is N≈4000), attach PNGs of both. If the reference's palette
   is normal — the defect is in our code; if it is the same — the defect is in the data/path.
3. **Fix the cause** — not by substitution and not by a stub: the palette must come from the correct
   file and be converted into the format the screen expects.
4. **Report**: the loading chain with numbers, before/after frames, the cause, what exactly was changed.

## 2. Gates

| | gate |
|---|---|
| G1 | the palette path is traced and shown: file → bytes → screen palette, with numbers |
| G2 | the palette in the 3D scene is normal: the frame is attached and matches the ScummVM reference on the same tree |
| G3 | the port and the reference match byte-for-byte at N = 600/1200/2000/3000 (virtual clock) |
| G4 | regression: `make -f lolcore/Makefile frame-gate FRAMES=600` is green; `git diff -- lolcore/game port/src/engines` is empty |
| G5 | `extracted/` remains the CD release, three-language (eng/fre/ger); the DOS floppy (`game/data/`) is untouched and not connected to the gates |

## 3. Prohibitions

* Do not touch game logic (`lolcore/game`) or ScummVM code (`port/src/engines`).
* Do not fix the palette by substitution or a stub — the palette must come from the correct file.
* Do not bring DOS floppies into the working tree: they are a reference (operator's decision, `docs/port/DATA-SOURCES.md`).
* Each step is a separate commit, push to origin main; rollback — by patch (`git apply -R`).
* Do not ask the operator questions; facts — as numbers and frames in the report.
