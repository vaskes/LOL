# W7d — every constant of the engine gets its name, and the port lives on the names

## Why this wave

The file of the tables of the engine (the JSON of the contract, version 2) is
already read by the port, and the tables come back to their own bytes.  But a
name that says only `item` or `offset` or `coord` does not yet say *which*
item, *which* offset, *which* coordinate: the meaning of the bytes still lives
in the head of the reader, not in the file.  The port reads the file and then
parses the bytes itself, so the file and the code can drift apart.

This wave does the reverse engineering of the remaining arrays and bytes, gives
every field a name that carries its meaning, and makes the port read the
named records instead of parsing the bytes a second time.

## The measured baseline (16.11.2026, the build 05000001)

```
the tables                 77
the fields in total        126
the fields with a vague name   60   (in 55 tables)
  value/item/offset/coord/modifier/dimData/dim/block/overlay/wall/scale/
  door/description/animation/frame/slot/height/width/button/flags/index/id
the fields without a name      5   (field_41, field_a, field_c, field_16, field_18)
the raw tables                 2   (k2FontData, kLoLMapCursorOvl)
the round trip            77 of 77 tables come back to their own bytes
the port reads the JSON        1 opening, 0 openings of KYRA.DAT
the frame of the dialogue      md5 ea4007d97b1051f808885c4b4d794d6a (A/B: JSON vs archive)
```

The names that are already real are not to be touched: `shapeIndex`,
`stringId`, `fileIndex`, `fileLetter`, `trackNo`, `spellNameCode`,
`mpRequired`, `hpRequired`, `screamSfx`, `hitPointsCur`, `experiencePts`,
`lastFrame`, `frameDiv`, `sfxId`, `shapeFront`, `shapeBack`, `shapeLeft`,
`drawFlags`, `flipFlags`, `buttonflags`, `keyCode`, `keyCode2`, `screenDim`,
`skillLevels`, `skillModifiers`, `itemsMight`, `protectionAgainstItems`,
`curFaceFrame`, `tempFaceFrame`, `raceClassSex`, `damageSuffered`,
`weaponHit`, `totalMightModifier`, `totalProtectionModifier`, `might`,
`protection`, `nextAnimUpdateCountdown`, `characterUpdateEvents`,
`characterUpdateDelay`, `itemProtection`, `hitPointsMax`, `magicPointsCur`,
`magicPointsMax`, `items`, `name`.

`x` and `y` stay `x` and `y`: they are the coordinates, and the table says
which coordinate it is (the door of the dungeon scene, the scroll of the
screen, the compass).

## The subtasks

### W7d-1 — the specification of the names (Mavis)

The map of every table that still has a vague name: what the bytes are, where
the engine reads them, what they mean.  The evidence is the upstream ScummVM
(`scummvm-2026.4.0` in the tree) and the code of our port; the evidence is a
file and a line.  The result is `docs/port/notes/TABLE-NAMES.md` and the
schema of `tools/kyra/make_kyra_json.py`.

Criterion: the 60 vague names become 0, the 5 fields without a name become 0
or carry a note with the proof that the upstream has no name either, the two
raw tables become 0 or carry a note with the place where the engine reads
them, and the round trip stays 77 of 77.

### W7d-2 — the reverse engineering of the arrays (the executor)

Read the upstream and the port and tell what every remaining array is:
`kLoLCharInvIndex`, `kLoLCharInvDefs`, `kLoLCharDefs*`, `kLoLDsc*`,
`kLoLMonster*`, `kLoLButtonList1..8`, `kLoLSpellbookCoords`,
`kLoLSpellbookAnim`, `kLoLHealShapeFrames`, `kLoLFireballCoords`,
`kRpgCommonDsc*`, `k2FontData`, `kLoLMapCursorOvl`.

For every field: the name, the meaning in one sentence, the place where the
engine reads it (`file:line`), and the order of the bytes.  The draft goes to
`docs/port/notes/TABLE-NAMES.md`.

A field whose meaning is not established keeps a note that says so and points
at the place where the bytes are read: **a wrong name is worse than a missing
one.**

Criterion: the specification covers **every table of the file of the tables
(77)** - a line for each of them - and every line carries a proof (a file and
a line).

This replaces the earlier criterion of this section ("the 55 tables of the
baseline and the two raw tables"): it contradicted the criterion (k) of the
acceptance below, and the file of the tables holds 77 tables.  The 55 tables
of the baseline and the two raw tables are the part that has to be *renamed*;
the other tables are documented as they are, with the same proof.

### W7d-3 — the readers read the named records (the executor)

The readers of the typed tables (`lol_char_data`, `lol_spell_data`,
`lol_compass_data`, `lol_flight_shp_data`, `lol_button_data`) take the named
records out of the file and hand them to the game as they are.  They do not
parse the bytes of the file a second time.  The tables that became records
instead of raw bytes are read the same way.

The tables of this wave are `kLoLCharInvDefs`, `kLoLSpellbookCoords` and
`kLoLSpellbookAnim` (the three that held several values in one field and were
split into the records of the file) and `kLoLHealShapeFrames` (the frames of
the shape of the healing).  The names of the fields are for the person: the
reader does not have to depend on them, but it has to take the records of the
file instead of the raw bytes of the table.

Criterion: in `lolcore/game/resource/` there is no manual parsing of the bytes
of the tables any more, and every table of the file comes back to the same
bytes as the archive (the check of the reader over all 77 tables).

The criterion (i) of the acceptance looked for the manual parsing only in
`lolcore/game/resource/`, and the port parses the bytes of the tables by hand
in the game code (`game/engine/lol.cpp`, `game/gui/gui_lol.cpp`): the bytes of
the spellbook and of the inventory of the characters were indexed there by
hand.  So the criterion was green while its subject was still there.  The
criterion (i-b) of `docs/port/acceptance/check_kyra_json.sh` sees it: the
four tables of this wave must not be read as raw bytes any more.

### W7d-4 — the port lives on the file (the executor)

The port reads the file of the tables and nothing else: no `KYRA.DAT`, no
second parse of the same bytes.  The checks of the audio (the naming of the
voices, the manifests of the WAV and of the MIDI) stay green, and the frame of
the dialogue of the first level stays the same.

Criterion: the trace of the run opens the file of the tables once and the
archive of the engine data never; the level loads (`location: KEEP`); the
frame of the dialogue has the md5 `ea4007d97b1051f808885c4b4d794d6a`.

### W7d-5 — the acceptance (Mavis)

`docs/port/acceptance/check_kyra_json.sh` gets the new criteria:

```
(f) no vague name:          22 -> 0
     the banned names: value, item, offset, coord, modifier, dimData, dim,
     block, slot, description, animation, frame.
     The names that a table says in its own name (the door of the scene, the
     wall, the overlay, the index of the button, the id of the hero, the
     scale, the height, the width, the flags, x and y) are not banned: they
     say which value they are.
(g) no name without a proof: 5 -> 0 (the description of such a field says
     where its bytes are read, a file and a line)
(h) no raw table without a proof: 2 -> 0 (the note of such a table says
     where the engine reads it, a file and a line)
(i) the readers do not parse the bytes of the tables any more: 52 -> 0
(k) the specification of the names: a line for every table of the file
     (77) and a proof (a file and a line) in every line
(j) the port: the file once, the archive never, the level loads, the frame is
     the same (md5 ea4007d97b1051f808885c4b4d794d6a)
```

The counts of the baseline are the counts of the file of the tables of
16.11.2026: 29 points of (f), (g) and (h) together (22 vague names, 5 fields
without a name, 2 raw tables without a proof), 52 places of (i), and no
specification at all for (k).

## The boundaries

* Mavis: `tools/kyra/**`, `docs/port/**`, the generator and the acceptance.
* The executor: `lolcore/game/**`, `port/**`, the code of the readers.

## The prohibitions

* the format of the file does not change without a decision of the operator:
  the keys stay `records` / `strings` / `raw`, the fields keep `name`, `type`,
  `doc`, `source`;
* the file of the tables is a reference: it is not committed to the repository;
* the history is not rewritten, no force push;
* the files of others are not touched;
* no name is invented: a field whose meaning is not established keeps a note
  that says so and points at the place where the bytes are read.
