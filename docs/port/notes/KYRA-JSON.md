# KYRA.DAT → JSON: the format of the tables and the contract for the port

## The short answer

`KYRA.DAT` is the static resource file of the ScummVM Kyra engine.  The port
reads it through the resource layer (`lolcore/game/resource/staticres.cpp`) and
gets **80 tables, 13 993 bytes** out of it: 66 of them for Lands of Lore and 14
shared with the RPG games of the family.  **79 of the 80** are asked for by the
port.

```
the source:   port/data/kyra.dat                    2 028 520 B
the origin:   byte-identical to upstream ScummVM  dists/engine-data/kyra.dat
              md5 ebddd7bbd97135a427083db5daf6f9fc
              => it is ScummVM's GPLv3 engine data, not an original Westwood binary
the build:    05010001  (Lands of Lore, DOS, English, the edition on the CD)
              + 2 tables of 05000001 (the edition on the floppy): the file of
                the game and the fonts
the tables:   80 (66 of them LoL, 14 shared with the RPG games)
```

The generator is `tools/kyra/make_kyra_json.py`; it extracts the tables out of
the archive into a text file, so that the port can work with a file a person
can read instead of a binary blob.

**The tables are a reference, they are not published with the code.**  They are
extracted out of the files of the DOS game, so the file of the tables does not
belong to the tree of the port.  What stays in the tree is the generator and
this note; the file of the tables is built by the user from the archive, or it
is given from outside.

## The licence of the data

The tables are derived from the files of the DOS game.  Whatever licence the
tree of the port carries (GPLv3 for the code, with the attribution to ScummVM),
**the file of the tables is not a part of it**: the tables are a reference, they
live outside of the published tree, and the port reads them from the tree of
the game at run time.  The generator and this note are ours.

## How the archive looks

The file is an archive of the Kyra engine, not a Westwood PAK.  Its layout,
as `ResLoaderPak::load` of the engine reads it:

```
the head:     uint32le  the offset of the data of the first member
the members:  a NUL terminated name, then uint32le the offset where the data
              of the member ends; the data of all the members follow each
              other at the end of the file
```

The archive holds 5442 members.  All but 77 of them belong to the other games
of the Kyra family (Kyrania 1/2/3, Eye of the Beholder 2) and are never read
by our port.

Two members matter:

```
INDEX       uint32be version (123), uint32be the number of the builds,
            then one uint16be build descriptor per build
the id map  the member named "0%01X%01X%01X000%01X" of the four numbers of a
            build descriptor: uint16be the number of the records, then per
            record uint16be id, uint8 type, uint32be the name of the member
            with the data
```

A build descriptor is `(game << 12) | (platform << 8) | (special << 4) |
language`.  The numbers are the ones of the tables `iGameTable`,
`iPlatformTable` and `iLanguageTable` of the engine: the game Lands of Lore
is 5, DOS is 0, English is 1, and the special of the edition on the CD is 1
(the rule of the engine of ScummVM is `getSpecialID`: the edition on the
floppy is 0, the edition on the CD is 1, the demos are 2 and 3, the old
edition on the floppy is 4).  The descriptor of our build is therefore
`0x5011` and its id map is the member `05010001`.

**The gotcha of the names:** the member of the id map of the edition on the
CD is `05010001`, and the `1` in it is the **special** (the edition), not the
platform: the name is `"0%01X%01X%01X000%01X"` of the game, the platform, the
special and the language.  The id map of the Amiga build is `05100001` (the
platform is the third number).  The build of the port is the edition on the
CD, because the port runs the data of the CD.

The value of an id is its place in the enum `KyraResources` of the engine,
plus one.  The enum holds a preprocessor branch, so the defines of the build
decide the ids: our build defines `ENABLE_LOL`, and with it the whole branch
is in the enum.

The four tables that the id map of the edition on the floppy does not hold
are `kLoLHistory`, `kLoLCredits`, `kLoLItemPrices` and
`kLoLMonsterModifiers4`.  The id map of the edition on the CD holds three of
them (`kLoLHistory`, `kLoLItemPrices`, `kLoLMonsterModifiers4`) and the demo
id maps hold `kLoLCredits`.  The port asks for the prices of the things
(`kLoLItemPrices`): the scripts of the CD ask the engine for them, and
without that table the game dies in the shop (the defect B5).

## The builds of the engine and the file of the tables

The file of the tables belongs to **one build**: the id map of the build decides
which tables there are and what their bytes are.  The archive holds the id maps
of many builds of the game, and they are not the same.  Measured over every id
map of the archive with the game id 5 (Lands of Lore):

```
the build   the tables  the difference from 05000001
050001      77          none (English)
050002      77          none (French)
050003      77          none (German)
050004      77          none (Spanish)
050007      77          the bytes of kLoLCharacterDefs
05000A      77          the bytes of k2FontData
050011      78          three tables of its own, two tables missing, five tables with other bytes
050012..17  78          the same as 050011
050031      74          two tables of its own, five tables missing, eight tables with other bytes
050032..33  74          the same as 050031
050206      72          one table of its own, six tables missing, seven tables with other bytes
050306      72          the same as 050206, and kLoLDscDoor4 as well
050021       5          a demo of the sequence player: five tables of its own
```

**The file of the tables of this note (the build 05010001, the edition on the
CD) serves the four CD builds of the language**: English, French, German and
Spanish hold the same tables with the same bytes, byte for byte (measured over
every table of every id).  The other builds of the family (the demos, the
edition on the floppy, the other languages) hold tables of their own, and the
file of 05010001 does not serve them: a file per build is needed for them.

**Two tables are taken from the edition on the floppy (05000001).**  The id map
of the edition on the CD does not hold the file of the game
(`kLoLIngamePakFiles`, the id 942) and the fonts (`k2FontData`, the id 120),
and the port needs them.  The generator takes the tables that the build of the
port does not have from the build of the floppy, and the file of the tables
says which build every table comes from (the member `build` of every table,
the list `builds` of the source).

**The build of the port is the edition on the CD, and the engine of ScummVM
picks the same one** (`getSpecialID` in
`engines/kyra/resource/staticres.cpp`: the talkie is the special 1).  The
port runs the data of the CD, so it reads the tables of the edition on the
CD.  The file of the tables was made out of the edition on the floppy until
the 02.12.2026, and that was wrong: **the map of the shapes of the game
(`kLoLGameShapeMap`, the id 951) is the map of the edition on the CD** (its
bytes are in the `MAIN.EXE` and in the `MAINW.EXE` of the CD, and the map of
the edition on the floppy is not there at all), so the icon of the weapon in
the hand of the hero was the icon of another weapon (a crossbow instead of a
dagger).  The tables that differ between the two editions are five:
`kLoLIngameSfxFiles` (944, one byte), `kLoLGameShapeMap` (951),
`kLoLMonsterModifiers1` (960, one byte), `kLoLButtonDefs` (990, 25 bytes)
and `kLoLLegendData` (999, 48 against 60 bytes).

## The format of the file (version 2)

The file is JSON, written by the generator, and it is meant to be read by a
person.  A table is not an array of bytes any more: it is a list of records
with named fields, and every field says what it is and what it means.

```json
{
 "format": "lol-kyra-static",
 "source": {
  "build": "05010001",
  "bytes": 14005,
  "descriptor": "5011",
  "file": "KYRA.DAT",
  "md5": "ebddd7bbd97135a427083db5daf6f9fc",
  "tables": 80
 },
 "tables": {
  "kLoLMusicTrackMap": {
   "bytes": 240,
   "doc": "The music of the game: for every track the number of the file, the letter of the music and the number of the track.",
   "fields": [
    {
     "doc": "the number of the music file (LORE%02d)",
     "name": "fileIndex",
     "source": "upstream:engines/kyra/sound/sound_lol.cpp:267",
     "type": "uint8"
    },
    {
     "doc": "the letter of the music: a, b or c",
     "name": "fileLetter",
     "source": "upstream:engines/kyra/sound/sound_lol.cpp:267",
     "type": "char[1]"
    },
    {
     "doc": "the number of the track inside the file",
     "name": "trackNo",
     "source": "upstream:engines/kyra/sound/sound_lol.cpp:267",
     "type": "uint8"
    }
   ],
   "id": 946,
   "records": [
    {
     "fileIndex": 1,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 1,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 1,
     "fileLetter": "a",
     "trackNo": 4
    },
    {
     "fileIndex": 1,
     "fileLetter": "a",
     "trackNo": 5
    },
    {
     "fileIndex": 3,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 1,
     "fileLetter": "a",
     "trackNo": 7
    },
    {
     "fileIndex": 1,
     "fileLetter": "a",
     "trackNo": 8
    },
    {
     "fileIndex": 1,
     "fileLetter": "b",
     "trackNo": 2
    },
    {
     "fileIndex": 1,
     "fileLetter": "d",
     "trackNo": 3
    },
    {
     "fileIndex": 1,
     "fileLetter": "b",
     "trackNo": 4
    },
    {
     "fileIndex": 1,
     "fileLetter": "b",
     "trackNo": 5
    },
    {
     "fileIndex": 1,
     "fileLetter": "b",
     "trackNo": 6
    },
    {
     "fileIndex": 1,
     "fileLetter": "b",
     "trackNo": 7
    },
    {
     "fileIndex": 1,
     "fileLetter": "b",
     "trackNo": 8
    },
    {
     "fileIndex": 1,
     "fileLetter": "b",
     "trackNo": 9
    },
    {
     "fileIndex": 1,
     "fileLetter": "c",
     "trackNo": 2
    },
    {
     "fileIndex": 1,
     "fileLetter": "c",
     "trackNo": 3
    },
    {
     "fileIndex": 1,
     "fileLetter": "c",
     "trackNo": 4
    },
    {
     "fileIndex": 1,
     "fileLetter": "c",
     "trackNo": 5
    },
    {
     "fileIndex": 1,
     "fileLetter": "c",
     "trackNo": 6
    },
    {
     "fileIndex": 1,
     "fileLetter": "c",
     "trackNo": 7
    },
    {
     "fileIndex": 1,
     "fileLetter": "d",
     "trackNo": 2
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 4
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 5
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 6
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 7
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 8
    },
    {
     "fileIndex": 2,
     "fileLetter": "a",
     "trackNo": 9
    },
    {
     "fileIndex": 3,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 3,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 3,
     "fileLetter": "a",
     "trackNo": 4
    },
    {
     "fileIndex": 3,
     "fileLetter": "a",
     "trackNo": 5
    },
    {
     "fileIndex": 3,
     "fileLetter": "a",
     "trackNo": 6
    },
    {
     "fileIndex": 3,
     "fileLetter": "a",
     "trackNo": 7
    },
    {
     "fileIndex": 4,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 4,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 4,
     "fileLetter": "a",
     "trackNo": 4
    },
    {
     "fileIndex": 5,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 5,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 5,
     "fileLetter": "a",
     "trackNo": 4
    },
    {
     "fileIndex": 5,
     "fileLetter": "a",
     "trackNo": 5
    },
    {
     "fileIndex": 5,
     "fileLetter": "a",
     "trackNo": 6
    },
    {
     "fileIndex": 6,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 6,
     "fileLetter": "a",
     "trackNo": 5
    },
    {
     "fileIndex": 6,
     "fileLetter": "a",
     "trackNo": 6
    },
    {
     "fileIndex": 6,
     "fileLetter": "b",
     "trackNo": 2
    },
    {
     "fileIndex": 6,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 6,
     "fileLetter": "a",
     "trackNo": 4
    },
    {
     "fileIndex": 8,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 8,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 8,
     "fileLetter": "a",
     "trackNo": 4
    },
    {
     "fileIndex": 8,
     "fileLetter": "a",
     "trackNo": 5
    },
    {
     "fileIndex": 8,
     "fileLetter": "a",
     "trackNo": 6
    },
    {
     "fileIndex": 8,
     "fileLetter": "a",
     "trackNo": 7
    },
    {
     "fileIndex": 8,
     "fileLetter": "b",
     "trackNo": 2
    },
    {
     "fileIndex": 8,
     "fileLetter": "b",
     "trackNo": 3
    },
    {
     "fileIndex": 1,
     "fileLetter": "a",
     "trackNo": 9
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 2
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 3
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 4
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 5
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 6
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 7
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 8
    },
    {
     "fileIndex": 4,
     "fileLetter": "a",
     "trackNo": 5
    },
    {
     "fileIndex": 4,
     "fileLetter": "a",
     "trackNo": 6
    },
    {
     "fileIndex": 4,
     "fileLetter": "a",
     "trackNo": 7
    },
    {
     "fileIndex": 4,
     "fileLetter": "a",
     "trackNo": 8
    },
    {
     "fileIndex": 5,
     "fileLetter": "b",
     "trackNo": 2
    },
    {
     "fileIndex": 5,
     "fileLetter": "b",
     "trackNo": 3
    },
    {
     "fileIndex": 5,
     "fileLetter": "b",
     "trackNo": 4
    },
    {
     "fileIndex": 7,
     "fileLetter": "a",
     "trackNo": 2
    },
    {
     "fileIndex": 7,
     "fileLetter": "a",
     "trackNo": 3
    },
    {
     "fileIndex": 1,
     "fileLetter": "d",
     "trackNo": 10
    },
    {
     "fileIndex": 3,
     "fileLetter": "b",
     "trackNo": 9
    },
    {
     "fileIndex": 1,
     "fileLetter": "d",
     "trackNo": 4
    },
    {
     "fileIndex": 5,
     "fileLetter": "b",
     "trackNo": 5
    },
    {
     "fileIndex": 5,
     "fileLetter": "b",
     "trackNo": 6
    }
   ],
   "source": "upstream:engines/kyra/sound/sound_lol.cpp:267",
   "type": "raw",
   "used_by": []
  }
 },
 "version": 2
}
```

### The rules

* the key of a table is the name of the enum `KyraResources`; `id` is the
  number the engine asks for, so the port can keep its own calls unchanged;
* `type` is the type of the record of the id map, spelled out
  (`raw`, `strings`, `lol_char_data`, `lol_spell_data`, `lol_compass_data`,
  `lol_flight_shp_data`, `lol_button_data`); it tells the port which reader to
  use, the same way the `ResType` of the engine does;
* `doc` of a table: what the table is for, in one sentence;
* `fields`: the fields of one record, in the order of the archive:
  `name` (the name of the field), `type`, `doc` (what the field means),
  `source` (where the name comes from: `upstream:<file>[:<line>]`,
  `port:<file>[:<line>]`; empty if the name is unknown);
* the data of a table is one of:
  * `records` — an array of objects, one per record, in the order of the
    archive; the keys of an object are the fields of the table, in the order of
    `fields`;
  * `strings` — an array of strings, for the tables of the type `strings`;
  * `raw` — `{"note": "...", "data": [...]}` for a table whose structure is
    **not established**: the bytes stay as they are, and the note says so;
* the order of the bytes: most of the tables are little endian, but the engine
  reads a part of them the other way round (the buttons of the interface, the
  index of the sounds, the things of the heroes, the experience and the
  modifiers of the monsters, the scaling of the monsters, the doors of the
  dungeon scenes, the fireballs, the strings of the map).  Such a table carries
  `"endian": "big`;
* the types of the fields: `uint8`, `int8`, `uint16`, `int16`, `uint32`,
  `int32`, `char[n]` (a string of n bytes without the zeros), `string`,
  `uint8[n]`, `uint16[n]`, `int16[n]`, `int32[n]`; all the numbers are decimal;
* the bytes of the table are the bytes of the member of the archive, without a
  header; the order of the records and of the fields is the order of the
  archive.

### The proof that nothing is lost

From `records`, `strings` or `raw` the bytes of the table have to be
assembled again, little endian, and to be equal to the bytes of the archive.
The generator does it with `--check`: the file that it writes has to be
reproducible from the archive byte for byte.

### The names and the meaning

The name of a field comes from the upstream ScummVM, where it is meaningful
(the structures of the typed tables are in `engines/kyra/engine/lol.h`: the
character at line 49, the spell at 81, the compass at 169, the flying object
at 196).  When the upstream has no name, the name of the variable of our port
is taken.  When neither has it, the field stays without a made up name and the
note of the table says that its structure is not established: **a wrong
meaning is worse than a missing one.**

## The map of the tables

Every table of the build, the reader that the engine uses for it, its size
and what it is for.  The names of the fields are in the file itself; the
five typed tables are described in the structures of the upstream ScummVM
(`engines/kyra/engine/lol.h`).

### the rules of the game

```
the table                      the reader         the bytes the records  what it is
kLoLCharacterDefs              lol_char_data         1170  9 x 130 B  The defaults of the four heroes: their name, their race and sex, their face, their things and their skills.
kLoLSpellProperties            lol_spell_data         476  17 x 28 B  The properties of every spell of the game: what it costs and what it does.
kLoLCompassDefs                lol_compass_data       128   32 x 4 B  The compass of the game: the shape of every direction and where it is drawn.
kLoLFlyingObjectShp            lol_flight_shp_data      65   13 x 5 B  The shapes of the objects that fly: the three shapes and the flags of the drawing.
kLoLButtonDefs                 lol_button_data       1710  95 x 18 B  The buttons of the interface of the game: the keys, the place and the size of each.
```

### the names of the files

```
the table                      the reader         the bytes the records  what it is
kLoLIngamePakFiles             strings                140 11 strings  The names of the archives of the game.
kLoLIngameSfxFiles             strings               1835 230 strings  The names of the sounds of the game.
kLoLLevelShpList               strings                131 12 strings  The names of the shape files of the levels.
kLoLLevelDatList               strings                131 12 strings  The names of the data files of the levels.
```

### the music and the sounds

```
the table                      the reader         the bytes the records  what it is
kLoLMusicTrackMap              raw                    240   80 x 3 B  The music of the game: for every track the number of the file, the letter of the music and the number of the track.
kLoLIngameSfxIndex             raw_be16              1000  500 x 2 B  The index of the sounds of the game: the number of the sound of every event.
kLoLIngameGMSfxIndex           raw                    250  250 x 1 B  The index of the sounds of the game for the General MIDI driver.
kLoLIngameMT32SfxIndex         raw                    250  250 x 1 B  The index of the sounds of the game for the MT32 driver.
kLoLIngamePcSpkSfxIndex        raw                    250  250 x 1 B  The index of the sounds of the game for the speaker of the PC.
```

### the shapes of the scenes

```
the table                      the reader         the bytes the records  what it is
kLoLGameShapeMap               raw                    276  276 x 1 B  The map of the shapes of the scenes: the shape of every piece of a scene.
kLoLSceneItemOffs              raw                      8    8 x 1 B  The offsets of the items of a scene.
kLoLDscWalls                   raw                     36   36 x 1 B  The walls of the dungeon scenes.
kLoLDscOvlMap                  raw                     10   10 x 1 B  The map of the overlays of the dungeon scenes.
kLoLDscOvlIndex                raw                     20   20 x 1 B  The index of the overlays of the dungeon scenes.
kLoLBaseDscY                   raw                     36   36 x 1 B  The y of the base of the scenes of the dungeon.
kLoLDscScaleWidthData          raw_be16                72   36 x 2 B  The width of the scaling of the shapes of the dungeon scenes.
kLoLDscScaleHeightData         raw_be16                72   36 x 2 B  The height of the scaling of the shapes of the dungeon scenes.
kLoLDscDoorScale               raw_be16                16    8 x 2 B  The scaling of the monsters at the doors of the dungeon scenes.
kLoLDscDoor4                   raw_be16                 8    4 x 2 B  The four kinds of the doors of the dungeon scenes.
kLoLDscDoorX                   raw_be16              1152  576 x 2 B  The x of the monsters at the doors of the dungeon scenes.
kLoLDscDoorY                   raw_be16              1152  576 x 2 B  The y of the monsters at the doors of the dungeon scenes.
```

### the heroes and their things

```
the table                      the reader         the bytes the records  what it is
kLoLCharInvIndex               raw                      5    5 x 1 B  The index of the things of the heroes: where the things of every hero start.
kLoLCharInvDefs                raw                     88   88 x 1 B  The things of the heroes: the number of every thing of every hero.
kLoLCharDefsMan                raw_be16                18    9 x 2 B  The things of the hero Richard: their numbers.
kLoLCharDefsWoman              raw_be16                18    9 x 2 B  The things of the hero Akana: their numbers.
kLoLCharDefsKieran             raw_be16                18    9 x 2 B  The things of the hero Kieran: their numbers.
kLoLCharDefsAkshel             raw_be16                18    9 x 2 B  The things of the hero Torham: their numbers.
kLoLInventoryDesc              raw_be16                22   11 x 2 B  The description of the places of the inventory of the hero.
kLoLStashSetup                 raw                     12   12 x 1 B  The setup of the stash of the guild: the places of its things.
```

### the monsters

```
the table                      the reader         the bytes the records  what it is
kLoLExpRequirements            raw_be32                44   11 x 4 B  The experience that a monster of every level gives.
kLoLMonsterModifiers1          raw_be16                 6    3 x 2 B  The first part of the modifiers of the monsters: the fighting values.
kLoLMonsterModifiers2          raw_be16                 6    3 x 2 B  The second part of the modifiers of the monsters: the things and the protection.
kLoLMonsterModifiers3          raw_be16                 6    3 x 2 B  The third part of the modifiers of the monsters: the skills and the flags.
kLoLMonsterShiftOffsets        raw                     32   32 x 1 B  The offsets of the shape of the monsters when they move.
kLoLMonsterDirFlags            raw                     16   16 x 1 B  The flags of the directions of the monsters.
kLoLMonsterScaleX              raw                     32   32 x 1 B  The scaling of the monsters along the x.
kLoLMonsterScaleY              raw                     30   30 x 1 B  The scaling of the monsters along the y.
kLoLMonsterScaleWH             raw_be16               130   65 x 2 B  The scaling of the monsters in the width and in the height.
```

### the interface

```
the table                      the reader         the bytes the records  what it is
kLoLScrollXTop                 raw                      5    5 x 1 B  The x of the upper left corner of the visible part of the screen.
kLoLScrollYTop                 raw                      5    5 x 1 B  The y of the upper left corner of the visible part of the screen.
kLoLScrollXBottom              raw                      5    5 x 1 B  The x of the lower right corner of the visible part of the screen.
kLoLScrollYBottom              raw                      5    5 x 1 B  The y of the lower right corner of the visible part of the screen.
kLoLMapStringId                raw_be16                60   30 x 2 B  The numbers of the strings of the map of the game.
kLoLLegendData                 raw                     48   12 x 4 B  The legend of the map: the shape, the place and the text of every place.
kLoLMapCursorOvl               raw                     25        raw  The image of the cursor of the map.
kLoLSpellbookCoords            raw                     12   12 x 1 B  The places of the pictures of the spell book.
kLoLSpellbookAnim              raw                     28   28 x 1 B  The animation of the pictures of the spell book.
kLoLHealShapeFrames            raw                     80   80 x 1 B  The frames of the pictures of the healing.
kLoLLightningDefs              raw                     20    5 x 4 B  The properties of the lightning: the frames, the speed and the sound.
kLoLFireballCoords             raw_be16               512  256 x 2 B  The places of the fireballs.
```

### the lists of the buttons

```
the table                      the reader         the bytes the records  what it is
kLoLButtonList1                raw                     40   40 x 1 B  The first list of the buttons of the interface: their numbers.
kLoLButtonList2                raw                     15   15 x 1 B  The second list of the buttons of the interface: their numbers.
kLoLButtonList3                raw                      2    2 x 1 B  The third list of the buttons of the interface: their numbers.
kLoLButtonList4                raw                     15   15 x 1 B  The fourth list of the buttons of the interface: their numbers.
kLoLButtonList5                raw                     16   16 x 1 B  The fifth list of the buttons of the interface: their numbers.
kLoLButtonList6                raw                     14   14 x 1 B  The sixth list of the buttons of the interface: their numbers.
kLoLButtonList7                raw                      3    3 x 1 B  The seventh list of the buttons of the interface: their numbers.
kLoLButtonList8                raw                      2    2 x 1 B  The eighth list of the buttons of the interface: their numbers.
```

### the tables shared with the RPG games

```
the table                      the reader         the bytes the records  what it is
kRpgCommonDscShapeIndex        raw                     36   36 x 1 B  The index of the shapes of the scenes of the dungeon of the RPG games.
kRpgCommonDscX                 raw_be16                72   36 x 2 B  The x of the pieces of the scenes of the dungeon of the RPG games.
kRpgCommonDscTileIndex         raw                     18   18 x 1 B  The index of the tiles of the scenes of the dungeon of the RPG games.
kRpgCommonDscDimData1          raw                    324  324 x 1 B  The data of the dims of the scenes of the dungeon of the RPG games.
kRpgCommonDscDimData2          raw                    648  648 x 1 B  The second data of the dims of the scenes of the dungeon of the RPG games.
kRpgCommonDscDimMap            raw                     18   18 x 1 B  The map of the dims of the scenes of the dungeon of the RPG games.
kRpgCommonDscDoorScaleOffs     raw                     23   23 x 1 B  The offsets of the scaling of the doors of the dungeon of the RPG games.
kRpgCommonDscBlockMap          raw                     12   12 x 1 B  The map of the blocks of the scenes of the dungeon of the RPG games.
kRpgCommonDscBlockIndex        raw                     72   72 x 1 B  The index of the blocks of the scenes of the dungeon of the RPG games.
kRpgCommonDscDoorShapeIndex    raw                     23   23 x 1 B  The index of the shapes of the doors of the dungeon of the RPG games.
kRpgCommonDscDoorY2            raw                    128  128 x 1 B  The y of the doors of the dungeon of the RPG games.
kRpgCommonDscDoorFrameY1       raw                      4    4 x 1 B  The first y of the frames of the doors of the dungeon of the RPG games.
kRpgCommonDscDoorFrameY2       raw                      4    4 x 1 B  The second y of the frames of the doors of the dungeon of the RPG games.
k2FontData                     raw                      1        raw  The font of the engine.
```

### A find: the legend of the map is read with a shift

`kLoLLegendData` holds 48 bytes, and the bytes themselves are eleven records of
four bytes (the shape of the place of the map and the number of its text) and
the end marker `0xFFFFFFFF`.  The engine reads the table with a step of six
bytes: it takes the shape, the flag and the number of the text and skips two
bytes, as if the records were of the size of the Amiga build.  In the DOS build
the records are therefore read with a shift: only the first record comes out
right.  The upstream has the same reading, so the port inherits it.

The file of the tables describes the bytes as they are (records of four bytes),
and the note of the table says what the engine does with them.  The reading
itself is a matter of the engine, not of the file.

## The contract for the port

The port must not read `KYRA.DAT` any more.  It reads the file of the tables
instead and keeps the same interface of the resource layer:

* the table of a given id comes from the file, by the id;
* the reader of the type of the table stays the same: the reader of a table of
  the type `raw` reads the bytes, the reader of a table of the type `strings`
  reads the list of the strings, and the readers of the types `lol_*` read
  their structure out of the bytes;
* the id map of the build is not needed any more: the file names every table
  and holds its id and its type;
* the file is looked up in the tree of the game, next to the other data of the
  engine.

## How to regenerate it

```
cd /opt/lol
python3 tools/kyra/make_kyra_json.py \
    --names docs/port/notes/table-names.json \
    --out port/data/static-data-v2.json
```

The generator writes the file of the tables where it is told to.  It takes the
archive `port/data/kyra.dat`, the header `lolcore/game/resource/resource.h`
with the enum `KyraResources` and the source of the port (to mark the tables
that the port asks for).  The names of the fields of the tables are in
`docs/port/notes/table-names.json` (the wave W7d): without `--names` the file
holds the names of the schema of the generator, and the port, which reads the
tables of the task by the names of their fields, reads nothing out of them.
With `--check` it does not write the file but compares it with the archive, so
that a change of the archive or of the enum cannot pass unnoticed:

```
python3 tools/kyra/make_kyra_json.py \
    --names docs/port/notes/table-names.json \
    --out port/data/static-data-v2.json --check
```

The check assembles every table out of the file and compares the bytes with
the bytes of the archive: **80 tables of 80 come back to their own bytes.**

The generator needs nothing but the standard library of Python, the archive
`port/data/kyra.dat` and the header `lolcore/game/resource/resource.h` with
the enum `KyraResources`.

## How the shop is checked by hand (the operator)

The crash of the shop is closed by the code and by the data (the table of
the prices is in the file of the tables), but the shop itself is checked by
a person.  The build of the workstation is the fixed one (the binary of the
2.12 16:04 and the file of the tables of the 2.12 16:04, the commit
`e4a43531`), so the game is started again and the shop is used:

  1. the bottle of the potion is sold to Victor (the merchant of the
     village): the price of the bottle is taken from the table of the
     prices, and the game does not die;
  2. the potion is bought from the apothecary: the same;
  3. the rapier is bought from Victor - this is the step that B4 waits
     for: the weapon in the hand has to become the dagger.

If the game dies in one of the three steps, the tail of the trace of the
run is the thing to send.  The port stops at the start now with the name
of the table that is missing (`the file of the tables of the engine has no
table kLoLItemPrices`), so a death in the shop means that another table is
missing, and its name is in the message.

The machine's half of the acceptance of the file of the tables:

    sh docs/port/acceptance/check_kyra_json.sh

The file of the tree is the default there: the copy outside the tree
(`/opt/refs/kyra-static/`) is an old reference, and the check against it
is red for the age of the copy, not for the port.
