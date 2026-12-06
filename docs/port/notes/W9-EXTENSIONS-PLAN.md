# The night plan: the extensions of the game, one by one

The goal of the plan: **the port reads nothing from the original game**.
Every format of the game becomes an asset of the port, and the build of the
CD produces the whole tree of the assets in one command.

The plan is written on the state of the 04.12.2026.  The trace of a run of
the level 1 (`tools/graphics/measure_pack_reads.sh`) says what the runtime
opens of the original game.  Since the wave W9-CONNECT-3 it opens no `.SHP`
and no `.WSA`; what it opens is:

    NEW8P.FNT, FONT6P.FNT   the fonts of the game
    LOLINTRO.TIM            the animation of the intro
    LOLINTRO.DIP            the dialogue of the intro
    LANDS.ENG               the voice of the language

The corpus of the game (the 2375 files of the extracted tree) is made of:

    VOC 593   WSA 529   CPS 265   SHP 236   TIM 157   INF 31
    tlk 30    GER 30    FRE 30     ENG 30    XXX 29    WLL 29
    TLC 29    INI 29    CMZ 29     C55 29    XMI 27    PCS 25
    FNT 25    ADL 25    PAL 24     ADV 24    VMP 13    VCN 13
    DAT 12    exe 11    COL 11     DIP 9     tab 6     dip 6

The order of the plan is the order of the trace: the format that the runtime
opens now comes first.  Every item is closed by a criterion that can be
measured, and **a criterion that has nothing to judge with is red** (a
criterion that cannot compare anything must fail, not pass).

## 1. `.FNT` — the fonts (25 members)

*State.*  The runtime reads the fonts of the original game (`NEW8P.FNT`,
`FONT6P.FNT`, `INTRO.FNT`): the glyphs are bitmaps of 8x8 or 6x8 with the
metrics in the header of the file.

*Target.*  The data of the port holds the glyphs of every font: a picture
(atlas) of the glyphs and a table of the metrics (the size, the offset, the
advance) in `port/data/fonts.json`.

*Tool.*  `tools/graphics/extract_fonts.py` (the reader is the reader of the
port, `lolcore/game/text/`).

*Criterion.*  The text of the game is drawn the same way in the two paths:
the acceptance of the text compares the page of the text of a scene (the
glyphs and their places) between the path of the port data and the path of
the original.  Red when the comparison has no scene to compare.

## 2. `.TIM` — the animations (157 members)

*State.*  The runtime reads the animation of the intro (`LOLINTRO.TIM`) with
the animator of the port (`lolcore/game/graphics/animator_tim.cpp`).

*Target.*  The frames of the TIM go into the pack of the PNGs, like the
frames of the WSA: the tool `tools/graphics/build_pack_colours.py` learns
the TIM, and the runtime does not open a TIM of the original game.

*Criterion.*  The picture of every frame of the pack is the same, pixel by
pixel, as the frame that the runtime decodes of the original TIM; and the
gate of the wave stays green (the intro is compared with `--no-pack`).

## 3. `.DIP` — the dialogue of the intro (9 members)

*State.*  The runtime reads `LOLINTRO.DIP`: the text of the introduction
and its timings.

*Target.*  The data of the port holds the lines and their timings
(`port/data/dialogue.json`).

*Criterion.*  The text of the intro on the screen is the same in the two
paths (the acceptance of the text of the intro).  Red when the lines of the
intro are not all there.

## 4. `.ENG`, `.FRE`, `.GER` — the voice (30 members each, 593 `.VOC`)

*State.*  The runtime opens `LANDS.ENG`: the index of the voice of the
language.  The WAVs of the voice of the intro are already in the tree of the
port (`game/audio/wav/voice/eng/introvoc.pak/`).

*Target.*  The whole voice of the three languages is extracted into the tree
of the port with an index (the member, the language, the line of the text,
the digest of the WAV).

*Tool.*  `tools/audio/extract_voice.py`.

*Criterion.*  The number of the WAVs and their digests are the ones of the
index; the criterion is red when the index is not there or when a WAV of the
index is missing.

## 5. `.INF`, `.INI` — the scripts (31 and 29 members)

*State.*  The scripts of the game are translated into Lua (the wave W10.5):
the original scripts are the source and the translation is the product.

*Target.*  The pipeline of the translation goes from the CD (the `.INF` and
the `.INI`) to the Lua of the port, with the model of the translation and
the commit of the model in the header of every file.

*Criterion.*  The four gates of the scripts: the translation (every script
is translated), the trace (the trace of the calls is the same), the runtime
(the runtime of the Lua is the same as the runtime of the EMC), the scenario
of the operator (the game goes on and reaches the same place).

## 6. `.CMZ`, `.C55`, `.XMI` — the music (29, 29 and 27 members)

*State.*  The music of the game is in the tree of the port (the GM branch
`.C55`, the sound bank of FluidR3 and the WAVs: 287 files).

*Target.*  The extraction of the music is a tool of the pipeline of the plan:
the CD gives the `.CMZ`, the tool gives the WAVs of the tree of the port.

*Criterion.*  The number of the WAVs and their digests are the ones of the
manifest of the music; red when the manifest is not there.

## 7. `.WLL`, `.VMP`, `.VCN`, `.TLC`, `.DAT`, `.FDT` — the formats that the runtime does not read today

*State.*  The trace of the level 1 does not open these members (29 `.WLL`,
13 `.VMP`, 13 `.VCN`, 29 `.TLC`, 12 `.DAT`, one `.FDT` in the ISO).
Nothing is known about them yet: **this item is red**.

*Target.*  The census of the readers of the code (`grep` of the formats in
`lolcore/`) says which of them the game reads and in what scene; every
member that the game reads becomes an asset of the port, and every member
that the game does not read is written down as such.

*Criterion.*  The census is in the repository with the list of the readers
and the list of the members that the game never reads.  Until the census
exists, the item is red: a format that nobody has looked at is not a
format that is closed.

## 8. The pipeline: the build of the CD gives the assets of the port

*Target.*  One command takes the ISO of the game and produces the whole tree
of the assets of the port: the pack of the PNGs, the data of the port (the
index of the graphics, the palettes of the pictures, the fonts, the
dialogue, the music, the voice), the scripts of Lua and the manifests with
the digests of everything.

*Criterion.*  The pipeline runs from a clean tree and the digests of the
assets are the ones of the manifests; the criterion is red when a file of
the manifest is missing or when a digest does not match.

## 9. The credit

Every asset of the pipeline carries its provenance: the table of
`tools/graphics/PROVENANCE.md` grows with every format, and the assets that
come from the work of KForestland
(`lands-of-lore-1-re`, <https://github.com/KForestland/lands-of-lore-1-re>,
MIT) keep their credit there and in `docs/port/notes/REFERENCES.md`.  The
credit is a part of the criterion of the pipeline: an asset without its
provenance is an asset that the pipeline has not closed.
