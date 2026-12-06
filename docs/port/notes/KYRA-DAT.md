# KYRA.DAT — what it is and what the port reads out of it

## The short answer

`KYRA.DAT` is **not game content**: it is the *static resource* of the Kyra engine
(the tables the engine itself needs). The port reads it through the resource layer
(`lolcore/game/resource/staticres.cpp`) and gets **77 tables, 13 430 bytes** out of
it: 63 of them for Lands of Lore and 14 shared with the RPG games of the family.
**56 of the 77** are asked for by the port.

```
the file:   port/data/kyra.dat        2 028 520 B
the origin: byte-identical to upstream ScummVM  dists/engine-data/kyra.dat
             md5 ebddd7bbd97135a427083db5daf6f9fc   (tracked in the upstream git)
             => it is ScummVM's GPLv3 engine data, NOT an original Westwood binary
the members: 5442, of which the id map of our build lists 77
```

The other 5 365 members belong to the other Kyra games (Kyrania 1/2/3, Eye of the
Beholder 2) and are never read by our port.

**The tables are in JSON now.** `tools/kyra/make_kyra_json.py` extracts them into
`lolcore/data/kyra/static-data.json`; the port reads the JSON instead of the
archive. See `docs/port/notes/KYRA-JSON.md`.

## The container

KYRA.DAT is the archive of the Kyra engine (the loader of the engine is
`ResLoaderPak::load`, `engines/kyra/resource/resource_intern.cpp`). It is not a
Westwood PAK:

```
the head:    uint32le  the offset of the data of the first member
the members: a NUL terminated name, then uint32le the offset where the data of
             the member ends; the data of all the members follow each other at
             the end of the file
```

Two members matter:

```
INDEX        uint32be version (123), uint32be the number of the builds, then
             one uint16be build descriptor per build; a descriptor is
             (game << 12) | (platform << 8) | (special << 4) | language
05010001     the id map of our build (the edition on the CD): uint16be the
             number of the records (78), then per record uint16be id, uint8
             type, uint32be the name of the member with the data
```

**The name of the id map:** it is `"0%01X%01X%01X000%01X"` of the four numbers of
the descriptor: the game, the platform, the special and the language. Our build
is Lands of Lore (game 5), DOS (platform 0), the edition on the CD (special 1 —
the rule of the engine of ScummVM is `getSpecialID`), English (language 1), so
the descriptor is `0x5011` and the id map is the member **`05010001`**. The
member `05000001` is the edition on the floppy (the special 0) and the id map
of the Amiga build is `05100001` (the platform is the third number). Taking
the edition on the floppy instead of the edition on the CD is the classic error
here: the map of the shapes of the game is another one in the two editions, and
the icon of the weapon in the hand of the hero is wrong with it.

`type` is from `ResTypes` (`resource.h`):

```
kStringList  kRawData  kRawDataBe16  kRawDataBe32
kLoLCharData  kLoLSpellData  kLoLCompassData  kLoLFlightShpData  kLoLButtonData
(kRoomList, kShapeList, kAmigaSfxTable, k2*Data belong to the other Kyra games)
```

**Gotcha:** the values of the `KyraResources` enum start at 1 (`kLoadAll = -1`),
so *the value of an id is its index + 1*. Without that correction every id of the
map is shifted by one (the tell-tale: the music track map stops being 240 bytes).

**Gotcha:** the enum holds a preprocessor branch
(`#if defined(ENABLE_EOB) || defined(ENABLE_LOL)`), so the defines of the build
decide which ids exist. Our build defines `ENABLE_LOL`, and with it the whole
branch is in the enum; a parser that ignores the `#if` shifts the ids.

## The tables

The full list, with the id, the type and the size of every table, is in
`lolcore/data/kyra/static-data.json`; the generator writes it from the archive,
so the list cannot drift. The shapes of it:

```
the rules of the game
  kLoLCharacterDefs   (kLoLCharData)     1 170 B   the defaults of the heroes
  kLoLSpellProperties (kLoLSpellData)     476 B   the spells
  kLoLCompassDefs     (kLoLCompassData)   128 B   the compass
  kLoLFlyingObjectShp (kLoLFlightShpData)  65 B   the flying objects
  kLoLButtonDefs      (kLoLButtonData)  1 710 B   the buttons of the interface

the raw tables
  kLoLMusicTrackMap                240 B  = 80 triples (stem, index, track)
  kLoLIngameGMSfxIndex             250 B
  kLoLIngameMT32SfxIndex           250 B
  kLoLIngamePcSpkSfxIndex          250 B
  kLoLIngameSfxIndex             1 000 B
  kLoLIngameSfxFiles             1 835 B   the names of the sfx
  kLoLGameShapeMap                 276 B   the shape map of the scenes
  kLoLSceneItemOffs                  8 B
  kLoLCharInvIndex / kLoLCharInvDefs  5 / 88 B
  kLoLCharDefs{Man,Woman,Kieran,Akshel} 4 x 18 B
  kLoLExpRequirements               44 B
  kLoLMonsterModifiers1..3        3 x 6 B
  kLoLMonsterShiftOffsets / DirFlags / ScaleX / ScaleY / ScaleWH
  kLoLInventoryDesc                22 B
  kLoLStashSetup                   12 B
  kLoLDscWalls / DscOvlMap / DscOvlIndex / BaseDscY
  kLoLDscScaleWidthData / ScaleHeightData / DoorScale / Door4
  kLoLDscDoorX / kLoLDscDoorY    1 152 B each
  kLoLScrollXTop / YTop / XBottom / YBottom   5 B each
  kLoLButtonList1..8               2..40 B
  kLoLLegendData 48 B, kLoLMapCursorOvl 25 B, kLoLMapStringId 60 B
  kLoLSpellbookAnim 28 B, kLoLSpellbookCoords 12 B, kLoLHealShapeFrames 80 B
  kLoLLightningDefs 20 B, kLoLFireballCoords 512 B

the string lists
  kLoLIngamePakFiles               140 B   the paks of the game
  kLoLLevelShpList / LevelDatList 131 B each   the shapes / the data of the levels

the tables shared with the RPG games (kRpgCommon*), 14 of them
```

Four LoL tables are **not** in the DOS id map: `kLoLHistory`, `kLoLCredits`
(the demo maps), `kLoLItemPrices` and `kLoLMonsterModifiers4` (the Amiga maps).
The engine loads only the tables that its id map lists, so the port never asks
for them.

The full id-by-id list is reproducible: the id map `05000001` inside KYRA.DAT
gives `(id, type, filename)` for every table, and the sizes come from the member
table of the archive.

## Where the port uses it

The port asks for the tables in four modules:

```
lolcore/game/resource/staticres_lol.cpp   the tables of the game
lolcore/game/resource/staticres_rpg.cpp   the tables shared with the RPG games
lolcore/game/resource/staticres.cpp       the loader itself
lolcore/game/sequence/sequences_lol.cpp   the sequences
```

The generator counts the tables that are asked for and writes the list into the
`used_by` field of every table of the JSON: **56 of the 77** at the moment.

## Why this matters for the publication

The engine cannot run without these tables: they carry the rules of the game
(the heroes, the spells, the monsters, the level geometry, the interface).
Two consequences for the plan of publishing the port:

1. KYRA.DAT itself is clean from the point of view of the original bytes: it is
   ScummVM's file, shipped in ScummVM's own tree under GPLv3, and our copy is
   bit-identical. It belongs to the code/credits side, not to the content pack
   (unlike the WAV/MIDI pack, which is a derivative work of the original assets).
2. But it is still a binary, and the doctrine of the publication says *no binaries*.
   The way out is the one that the roadmap already names: the tables are turned
   into human-readable JSON (13 430 bytes of tables, 101 792 bytes of JSON) and
   the engine reads the JSON instead of the binary. The generator and the format
   are in `docs/port/notes/KYRA-JSON.md`, the acceptance is
   `docs/port/acceptance/check_kyra_json.sh`.
