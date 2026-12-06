# The names of the fields of the tables of the engine

The file of the tables of the engine (`docs/port/notes/KYRA-JSON.md`, the
version 2 of the format) names every field of every table.  This file is the
proof of those names: for every field it says what the field is and where
its bytes are read, in the upstream ScummVM 2026.4.0 of the tree and in our
port.

The rules of the names:

- a name has to say which value the field is; a name that says nothing
  (`value`, `item`, `offset`, `coord`, `modifier`, `dimData`, `dim`, `block`,
  `overlay`, `wall`, `door`, `description`, `animation`, `frame`, `slot`,
  `height`, `width`, `button`, `flags`, `index`, `id`) is not a name;
- a field whose meaning is not established keeps the name it has and says
  so; the proof of such a field is the place where its bytes are read;
- a wrong name is worse than a missing name: the name is given only when the
  proof is there.

The format of a row:

| the table | the field | the name | what it means | the proof (file:line) |

## The numbers

Measured on the file of the tables that is in the tree
(`port/data/static-data-v2.json`, the English build of the engine):

```
the tables of the file                 80
the fields in total                   133
the fields with a vague name            0   (the names of the baseline that
  value/item/offset/coord/modifier/dimData/dim/block/overlay/wall/scale/     were vague are
  door/description/animation/frame/slot/height/width/button/flags/index/id   all named now)
the fields without a name               5   (field_41, field_a, field_c, field_16, field_18)
the raw tables                          3   (k2FontData, kLoLHistory,
                                              kLoLMapCursorOvl)
the tables of this specification       80   (every table of the file has a
                                              line: the three raw tables, the
                                              five tables the port reads itself
                                              and the other 72 as they are)
the rows of this specification         132
the rows with a name                   127
the rows without a name                 5   (field_41, field_a, field_c,
                                              field_16, field_18: the meaning
                                              is not established, so the name
                                              stays, and every one of them
                                              carries the proof of the place
                                              where its bytes are read)
```

The names that are already real are not touched here: they are the names of
the upstream (`shapeIndex`, `stringId`, `fileIndex`, `fileLetter`, `trackNo`,
`spellNameCode`, `mpRequired`, `hpRequired`, `screamSfx`, `hitPointsCur`,
`experiencePts`, `lastFrame`, `frameDiv`, `sfxId`, `shapeFront`, `shapeBack`,
`shapeLeft`, `drawFlags`, `flipFlags`, `buttonflags`, `keyCode`, `keyCode2`,
`screenDim`, `skillLevels`, `skillModifiers`, `itemsMight`,
`protectionAgainstItems`, `curFaceFrame`, `tempFaceFrame`, `raceClassSex`,
`damageSuffered`, `weaponHit`, `totalMightModifier`,
`totalProtectionModifier`, `might`, `protection`, `nextAnimUpdateCountdown`,
`characterUpdateEvents`, `characterUpdateDelay`, `itemProtection`,
`hitPointsMax`, `magicPointsCur`, `magicPointsMax`, `items`, `name`).

`x` and `y` stay `x` and `y`: the table says which coordinate it is (the door
of the dungeon scene, the scroll of the screen, the compass).

The proof holds two places: the upstream (`scummvm-2026.4.0/engines/kyra/`)
and our port (`lolcore/game/`).  The place of the upstream is where the bytes
are read or where the value is used; the place of the port is the same place
in our own code.

## The tables the port reads by their types

These five tables are read by the port itself: the readers take the records
of the file of the tables by their names and they give the values to the
game.  The upstream reads the same bytes out of the archive of the engine
data (`scummvm-2026.4.0/engines/kyra/resource/staticres_lol.cpp`).

### kLoLCharacterDefs — the defaults of the characters

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLCharacterDefs | flags | stateFlags | the state of the character: the bit 1 says that the character is alive and is in the party, the bit 8 says that the character is dead, the bits 0x40 and 0x80 are the immunity of the poison, and the bit 0x200 of the skill says that the skill is off | upstream: engines/kyra/resource/staticres_lol.cpp:59, engines/kyra/engine/lol.cpp:1268, engines/kyra/engine/lol.cpp:1497; port: lolcore/game/engine/lol.h:59, lolcore/game/engine/lol.cpp:1285, lolcore/game/engine/lol.cpp:1501 |
| kLoLCharacterDefs | name | name | the name of the character, eleven bytes | upstream: engines/kyra/resource/staticres_lol.cpp:60, engines/kyra/engine/lol.cpp:1555; port: lolcore/game/engine/lol.h:60, lolcore/game/engine/lol.cpp:3409 |
| kLoLCharacterDefs | raceClassSex | raceClassSex | the race, the class and the sex of the character: the byte is the number of the line of the table of the defaults of the race | upstream: engines/kyra/resource/staticres_lol.cpp:61, engines/kyra/gui/saveload_lol.cpp:100; port: lolcore/game/engine/lol.h:61, lolcore/game/gui/saveload_lol.cpp:115 |
| kLoLCharacterDefs | id | characterId | the id of the character: the defaults are looked up by it, and the scripts speak of the character by it | upstream: engines/kyra/resource/staticres_lol.cpp:62, engines/kyra/engine/lol.cpp:1209; port: lolcore/game/engine/lol.h:62, lolcore/game/engine/lol.cpp:1226 |
| kLoLCharacterDefs | curFaceFrame | curFaceFrame | the frame of the face of the character that is shown now | upstream: engines/kyra/resource/staticres_lol.cpp:63; port: lolcore/game/engine/lol.h:63 |
| kLoLCharacterDefs | tempFaceFrame | tempFaceFrame | the frame of the face of the character of the talk | upstream: engines/kyra/resource/staticres_lol.cpp:64; port: lolcore/game/engine/lol.h:64 |
| kLoLCharacterDefs | screamSfx | screamSfx | the number of the sound of the scream of the character | upstream: engines/kyra/resource/staticres_lol.cpp:65; port: lolcore/game/engine/lol.h:65 |
| kLoLCharacterDefs | defaultModifiers | defaultModifiers | four bytes that are a pointer in the engine and that the file of the tables keeps as they are; the engine sets the pointer itself when it makes a character | upstream: engines/kyra/resource/staticres_lol.cpp:66, engines/kyra/engine/lol.cpp:1211; port: lolcore/game/engine/lol.h:66, lolcore/game/engine/lol.cpp:1228 |
| kLoLCharacterDefs | itemsMight | itemsMight | the might of the eight things of the character | upstream: engines/kyra/resource/staticres_lol.cpp:68; port: lolcore/game/engine/lol.h:67 |
| kLoLCharacterDefs | protectionAgainstItems | protectionAgainstItems | the protection of the eight things of the character | upstream: engines/kyra/resource/staticres_lol.cpp:70; port: lolcore/game/engine/lol.h:68 |
| kLoLCharacterDefs | itemProtection | itemProtection | the protection of the things of the character | upstream: engines/kyra/resource/staticres_lol.cpp:71; port: lolcore/game/engine/lol.h:69 |
| kLoLCharacterDefs | hitPointsCur | hitPointsCur | the health of the character now | upstream: engines/kyra/resource/staticres_lol.cpp:72; port: lolcore/game/engine/lol.h:70 |
| kLoLCharacterDefs | hitPointsMax | hitPointsMax | the health of the character at the start | upstream: engines/kyra/resource/staticres_lol.cpp:73; port: lolcore/game/engine/lol.h:71 |
| kLoLCharacterDefs | magicPointsCur | magicPointsCur | the magic of the character now | upstream: engines/kyra/resource/staticres_lol.cpp:74; port: lolcore/game/engine/lol.h:72 |
| kLoLCharacterDefs | magicPointsMax | magicPointsMax | the magic of the character at the start | upstream: engines/kyra/resource/staticres_lol.cpp:75; port: lolcore/game/engine/lol.h:73 |
| kLoLCharacterDefs | field_41 | field_41 | the meaning is not established: the byte is read and kept, and nothing reads it in the engine | upstream: engines/kyra/resource/staticres_lol.cpp:76, engines/kyra/engine/lol.h:65; port: lolcore/game/engine/lol.h:74 |
| kLoLCharacterDefs | damageSuffered | damageSuffered | the damage the character has suffered | upstream: engines/kyra/resource/staticres_lol.cpp:77; port: lolcore/game/engine/lol.h:75 |
| kLoLCharacterDefs | weaponHit | weaponHit | the hit of the weapon of the character | upstream: engines/kyra/resource/staticres_lol.cpp:78; port: lolcore/game/engine/lol.h:76 |
| kLoLCharacterDefs | totalMightModifier | totalMightModifier | the total modifier of the might of the character | upstream: engines/kyra/resource/staticres_lol.cpp:79; port: lolcore/game/engine/lol.h:77 |
| kLoLCharacterDefs | totalProtectionModifier | totalProtectionModifier | the total modifier of the protection of the character | upstream: engines/kyra/resource/staticres_lol.cpp:80; port: lolcore/game/engine/lol.h:78 |
| kLoLCharacterDefs | might | might | the might of the character | upstream: engines/kyra/resource/staticres_lol.cpp:81; port: lolcore/game/engine/lol.h:79 |
| kLoLCharacterDefs | protection | protection | the protection of the character | upstream: engines/kyra/resource/staticres_lol.cpp:82; port: lolcore/game/engine/lol.h:80 |
| kLoLCharacterDefs | nextAnimUpdateCountdown | nextAnimUpdateCountdown | the number of the ticks before the next update of the animation of the character | upstream: engines/kyra/resource/staticres_lol.cpp:83, engines/kyra/engine/lol.cpp:1220; port: lolcore/game/engine/lol.h:81, lolcore/game/engine/lol.cpp:1237 |
| kLoLCharacterDefs | items | items | the eleven things of the character | upstream: engines/kyra/resource/staticres_lol.cpp:85; port: lolcore/game/engine/lol.h:82 |
| kLoLCharacterDefs | skillLevels | skillLevels | the levels of the three skills of the character | upstream: engines/kyra/resource/staticres_lol.cpp:87; port: lolcore/game/engine/lol.h:83 |
| kLoLCharacterDefs | skillModifiers | skillModifiers | the modifiers of the three skills of the character | upstream: engines/kyra/resource/staticres_lol.cpp:89; port: lolcore/game/engine/lol.h:84 |
| kLoLCharacterDefs | experiencePts | experiencePts | the experience of the three skills of the character | upstream: engines/kyra/resource/staticres_lol.cpp:91; port: lolcore/game/engine/lol.h:85 |
| kLoLCharacterDefs | characterUpdateEvents | characterUpdateEvents | the five events of the update of the character | upstream: engines/kyra/resource/staticres_lol.cpp:93, engines/kyra/engine/lol.cpp:1257; port: lolcore/game/engine/lol.h:86, lolcore/game/engine/lol.cpp:1274 |
| kLoLCharacterDefs | characterUpdateDelay | characterUpdateDelay | the five delays of the update of the character | upstream: engines/kyra/resource/staticres_lol.cpp:95, engines/kyra/engine/lol.cpp:1258; port: lolcore/game/engine/lol.h:87, lolcore/game/engine/lol.cpp:1275 |

### kLoLSpellProperties — the properties of the spells

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLSpellProperties | spellNameCode | spellNameCode | the number of the string of the name of the spell | upstream: engines/kyra/resource/staticres_lol.cpp:109, engines/kyra/engine/lol.cpp:3226; port: lolcore/game/engine/lol.h:91, lolcore/game/engine/lol.cpp:3243 |
| kLoLSpellProperties | mpRequired | mpRequired | the magic that every level of the spell costs | upstream: engines/kyra/resource/staticres_lol.cpp:111, engines/kyra/engine/lol.cpp:3390; port: lolcore/game/engine/lol.h:92, lolcore/game/engine/lol.cpp:3407 |
| kLoLSpellProperties | field_a | field_a | the meaning is not established: the word is read and kept, and nothing reads it in the engine | upstream: engines/kyra/resource/staticres_lol.cpp:112, engines/kyra/engine/lol.h:84; port: lolcore/game/engine/lol.h:93 |
| kLoLSpellProperties | field_c | field_c | the meaning is not established: the word is read and kept, and nothing reads it in the engine | upstream: engines/kyra/resource/staticres_lol.cpp:113, engines/kyra/engine/lol.h:85; port: lolcore/game/engine/lol.h:94 |
| kLoLSpellProperties | hpRequired | hpRequired | the health that every level of the spell costs | upstream: engines/kyra/resource/staticres_lol.cpp:115, engines/kyra/engine/lol.cpp:3394; port: lolcore/game/engine/lol.h:95, lolcore/game/engine/lol.cpp:3411 |
| kLoLSpellProperties | field_16 | field_16 | the meaning is not established: the word is read and kept, and nothing reads it in the engine | upstream: engines/kyra/resource/staticres_lol.cpp:116, engines/kyra/engine/lol.h:87; port: lolcore/game/engine/lol.h:96 |
| kLoLSpellProperties | field_18 | field_18 | the meaning is not established: the word is read and kept, and nothing reads it in the engine | upstream: engines/kyra/resource/staticres_lol.cpp:117, engines/kyra/engine/lol.h:88; port: lolcore/game/engine/lol.h:97 |
| kLoLSpellProperties | flags | spellFlags | the flags of the spell: the bit 0x100 says that a wall stops the spell, and the low byte says what the spell does (1: the spell heals one character); the meaning of the other values of the low byte is not established | upstream: engines/kyra/resource/staticres_lol.cpp:118, engines/kyra/engine/lol.cpp:2101, engines/kyra/gui/gui_lol.cpp:1473; port: lolcore/game/engine/lol.h:98, lolcore/game/engine/lol.cpp:2118, lolcore/game/gui/gui_lol.cpp:1490 |

### kLoLCompassDefs — the shapes of the compass

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLCompassDefs | shapeIndex | shapeIndex | the number of the shape of the pointer of the compass | upstream: engines/kyra/resource/staticres_lol.cpp:131, engines/kyra/gui/gui_lol.cpp:594; port: lolcore/game/engine/lol.h:179, lolcore/game/gui/gui_lol.cpp:611 |
| kLoLCompassDefs | x | x | the place of the pointer of the compass on the screen, to the right | upstream: engines/kyra/resource/staticres_lol.cpp:132, engines/kyra/gui/gui_lol.cpp:604; port: lolcore/game/engine/lol.h:180, lolcore/game/gui/gui_lol.cpp:621 |
| kLoLCompassDefs | y | y | the place of the pointer of the compass on the screen, down | upstream: engines/kyra/resource/staticres_lol.cpp:133, engines/kyra/gui/gui_lol.cpp:604; port: lolcore/game/engine/lol.h:181, lolcore/game/gui/gui_lol.cpp:621 |
| kLoLCompassDefs | flags | drawFlags | the flags of the drawing of the shape of the pointer of the compass (the name is the one of the upstream for the flags of the drawing of a shape) | upstream: engines/kyra/resource/staticres_lol.cpp:134, engines/kyra/gui/gui_lol.cpp:604; port: lolcore/game/engine/lol.h:182, lolcore/game/gui/gui_lol.cpp:621 |

### kLoLFlyingObjectShp — the shapes of the flying things

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLFlyingObjectShp | shapeFront | shapeFront | the number of the shape of the thing that is seen from the front | upstream: engines/kyra/resource/staticres_lol.cpp:148, engines/kyra/engine/sprites_lol.cpp:558; port: lolcore/game/engine/lol.h:222, lolcore/game/engine/sprites_lol.cpp:573 |
| kLoLFlyingObjectShp | shapeBack | shapeBack | the number of the shape of the thing that is seen from the back | upstream: engines/kyra/resource/staticres_lol.cpp:149, engines/kyra/engine/sprites_lol.cpp:561; port: lolcore/game/engine/lol.h:223, lolcore/game/engine/sprites_lol.cpp:576 |
| kLoLFlyingObjectShp | shapeLeft | shapeLeft | the number of the shape of the thing that is seen from the left | upstream: engines/kyra/resource/staticres_lol.cpp:150, engines/kyra/engine/sprites_lol.cpp:569; port: lolcore/game/engine/lol.h:224, lolcore/game/engine/sprites_lol.cpp:584 |
| kLoLFlyingObjectShp | drawFlags | drawFlags | the flags of the drawing of the shape of the thing | upstream: engines/kyra/resource/staticres_lol.cpp:151, engines/kyra/engine/sprites_lol.cpp:552; port: lolcore/game/engine/lol.h:225, lolcore/game/engine/sprites_lol.cpp:567 |
| kLoLFlyingObjectShp | flipFlags | flipFlags | the flags of the turning of the shape of the thing | upstream: engines/kyra/resource/staticres_lol.cpp:152, engines/kyra/engine/sprites_lol.cpp:549; port: lolcore/game/engine/lol.h:226, lolcore/game/engine/sprites_lol.cpp:564 |

### kLoLButtonDefs — the definitions of the buttons of the interface

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLButtonDefs | buttonflags | buttonflags | the flags of the button of the interface | upstream: engines/kyra/resource/staticres_lol.cpp:165, engines/kyra/gui/gui_lol.cpp:922; port: lolcore/game/engine/lol.h:186, lolcore/game/gui/gui_lol.cpp:939 |
| kLoLButtonDefs | keyCode | keyCode | the code of the key of the button | upstream: engines/kyra/resource/staticres_lol.cpp:166, engines/kyra/gui/gui_lol.cpp:919; port: lolcore/game/engine/lol.h:187, lolcore/game/gui/gui_lol.cpp:936 |
| kLoLButtonDefs | keyCode2 | keyCode2 | the second code of the key of the button | upstream: engines/kyra/resource/staticres_lol.cpp:167, engines/kyra/gui/gui_lol.cpp:920; port: lolcore/game/engine/lol.h:188, lolcore/game/gui/gui_lol.cpp:937 |
| kLoLButtonDefs | x | x | the place of the button on the screen, to the right | upstream: engines/kyra/resource/staticres_lol.cpp:168, engines/kyra/gui/gui_lol.cpp:940; port: lolcore/game/engine/lol.h:189, lolcore/game/gui/gui_lol.cpp:957 |
| kLoLButtonDefs | y | y | the place of the button on the screen, down | upstream: engines/kyra/resource/staticres_lol.cpp:169, engines/kyra/gui/gui_lol.cpp:941; port: lolcore/game/engine/lol.h:190, lolcore/game/gui/gui_lol.cpp:958 |
| kLoLButtonDefs | w | w | the width of the button | upstream: engines/kyra/resource/staticres_lol.cpp:170, engines/kyra/gui/gui_lol.cpp:931; port: lolcore/game/engine/lol.h:191, lolcore/game/gui/gui_lol.cpp:948 |
| kLoLButtonDefs | h | h | the height of the button | upstream: engines/kyra/resource/staticres_lol.cpp:171, engines/kyra/gui/gui_lol.cpp:932; port: lolcore/game/engine/lol.h:192, lolcore/game/gui/gui_lol.cpp:949 |
| kLoLButtonDefs | index | arg | the argument that the button gives to its callback | upstream: engines/kyra/resource/staticres_lol.cpp:172, engines/kyra/gui/gui_lol.cpp:924; port: lolcore/game/engine/lol.h:193, lolcore/game/gui/gui_lol.cpp:941 |
| kLoLButtonDefs | screenDim | screenDim | the number of the line of the table of the places of the buttons on the screen | upstream: engines/kyra/resource/staticres_lol.cpp:173, engines/kyra/gui/gui_lol.cpp:921; port: lolcore/game/engine/lol.h:194, lolcore/game/gui/gui_lol.cpp:938 |

## The tables of the things of the characters

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLCharInvIndex | offset | inventoryIndex | the number of the inventory of the character of this race in the table of the inventories: the engine takes the places of the slots from it | upstream: engines/kyra/gui/gui_lol.cpp:323; port: lolcore/game/gui/gui_lol.cpp:340 |
| kLoLCharInvDefs | item | x, y | the places of the eleven slots of the inventory of a hero: the table holds four inventories of twenty-two bytes, and every slot is a pair of bytes (the place to the right, the place down); the byte 0xFF says that the slot is not there | upstream: engines/kyra/gui/gui_lol.cpp:323, engines/kyra/gui/gui_lol.cpp:871; port: lolcore/game/gui/gui_lol.cpp:340, lolcore/game/gui/gui_lol.cpp:891 |
| kLoLCharDefsMan | item | defaultModifier | the default modifiers of the character of this race: the engine takes the table as the modifiers of the character (the might, the protection and the skills) | upstream: engines/kyra/engine/lol.cpp:1183, engines/kyra/gui/saveload_lol.cpp:36; port: lolcore/game/engine/lol.cpp:1200, lolcore/game/gui/saveload_lol.cpp:51 |
| kLoLCharDefsWoman | item | defaultModifier | the default modifiers of the character of this race | upstream: engines/kyra/engine/lol.cpp:1183, engines/kyra/gui/saveload_lol.cpp:36; port: lolcore/game/engine/lol.cpp:1201, lolcore/game/gui/saveload_lol.cpp:51 |
| kLoLCharDefsKieran | item | defaultModifier | the default modifiers of the character of this race | upstream: engines/kyra/engine/lol.cpp:1184, engines/kyra/gui/saveload_lol.cpp:36; port: lolcore/game/engine/lol.cpp:1201, lolcore/game/gui/saveload_lol.cpp:51 |
| kLoLCharDefsAkshel | item | defaultModifier | the default modifiers of the character of this race | upstream: engines/kyra/engine/lol.cpp:1184, engines/kyra/gui/saveload_lol.cpp:36; port: lolcore/game/engine/lol.cpp:1201, lolcore/game/gui/saveload_lol.cpp:51 |
| kLoLInventoryDesc | description | stringId | the number of the string of the description of the slot of the inventory of the character | upstream: engines/kyra/gui/gui_lol.cpp:1208; port: lolcore/game/gui/gui_lol.cpp:1225 |
| kLoLStashSetup | slot | moneyColumn | the column of the money box where the money of this group of twelve coins is put | upstream: engines/kyra/engine/items_lol.cpp:110; port: lolcore/game/engine/items_lol.cpp:125 |
| kLoLItemPrices | price | price | the price of the thing of the shop: the engine looks for the price of the thing in this list, and the price of the thing is the first price of the list that is not smaller than the value of the thing | upstream: engines/kyra/script/script_lol.cpp:2341, engines/kyra/script/script_lol.cpp:2342; port: lolcore/game/script/script_lol.cpp:2357, lolcore/game/script/script_lol.cpp:2358 |

## The tables of the monsters

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLMonsterDirFlags | flags | drawFlags | the flags of the drawing of the monster in this direction and in this facing (the name is the one of the upstream for the flags of the drawing of a shape) | upstream: engines/kyra/engine/sprites_lol.cpp:595; port: lolcore/game/engine/sprites_lol.cpp:610 |
| kLoLMonsterModifiers1 | modifier | hitPointsModifier | the modifier of the hit points of the monsters of this difficulty (a number of 256 is the same) | upstream: engines/kyra/script/script_lol.cpp:825, engines/kyra/engine/sprites_lol.cpp:699; port: lolcore/game/script/script_lol.cpp:841, lolcore/game/engine/sprites_lol.cpp:714 |
| kLoLMonsterModifiers2 | modifier | skillLevelModifier | the modifier of the skill level of the monsters of this difficulty | upstream: engines/kyra/engine/sprites_lol.cpp:483; port: lolcore/game/engine/sprites_lol.cpp:498 |
| kLoLMonsterModifiers3 | modifier | recoveryTickModifier | the modifier of the tick of the recovery of the monsters of this difficulty after the attack | upstream: engines/kyra/engine/sprites_lol.cpp:1118; port: lolcore/game/engine/sprites_lol.cpp:1133 |
| kLoLMonsterModifiers4 | modifier | evadeChanceModifier | the modifier of the chance of the monsters of this difficulty to evade the attack (a number of 256 is the same) | upstream: engines/kyra/engine/lol.cpp:3472; port: lolcore/game/engine/lol.cpp:3576 |
| kLoLMonsterScaleWH | scale | sizeScale | the scale of the width and of the height of the monster of this row of the door | upstream: engines/kyra/engine/sprites_lol.cpp:1005; port: lolcore/game/engine/sprites_lol.cpp:1020 |
| kLoLMonsterScaleX | scale | widthScale | the scale of the width of the monster of this shape | upstream: engines/kyra/engine/sprites_lol.cpp:1004; port: lolcore/game/engine/sprites_lol.cpp:1019 |
| kLoLMonsterScaleY | scale | heightScale | the scale of the height of the monster of this shape | upstream: engines/kyra/engine/sprites_lol.cpp:1003; port: lolcore/game/engine/sprites_lol.cpp:1018 |
| kLoLMonsterShiftOffsets | offset | shiftOffset | the shift of the drawing of the monster of this step of the shift | upstream: engines/kyra/engine/sprites_lol.cpp:601; port: lolcore/game/engine/sprites_lol.cpp:616 |

## The tables of the scenes of the dungeon

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLDscWalls | wall | wallDirection | the direction of the wall of this shape of the scene: the engine turns the direction of the player with it | upstream: engines/kyra/engine/scene_lol.cpp:1457; port: lolcore/game/engine/scene_lol.cpp:1473 |
| kLoLDscOvlMap | overlay | overlayNumber | the number of the overlay of this shape of the scene: the engine draws the shape of the overlay instead of the shape | upstream: engines/kyra/engine/scene_lol.cpp:1472, engines/kyra/engine/scene_lol.cpp:1482; port: lolcore/game/engine/scene_lol.cpp:1488, lolcore/game/engine/scene_lol.cpp:1498 |
| kLoLDscScaleWidthData | width | widthScale | the scale of the width of this shape of the scene | upstream: engines/kyra/engine/scene_lol.cpp:1446; port: lolcore/game/engine/scene_lol.cpp:1462 |
| kLoLDscScaleHeightData | height | heightScale | the scale of the height of this shape of the scene | upstream: engines/kyra/engine/scene_lol.cpp:1447; port: lolcore/game/engine/scene_lol.cpp:1463 |
| kLoLDscDoorScale | scale | doorSizeScale | the scale of the width and of the height of the monster of the door of this dimension of the scene | upstream: engines/kyra/engine/sprites_lol.cpp:853, engines/kyra/engine/sprites_lol.cpp:854; port: lolcore/game/engine/sprites_lol.cpp:868, lolcore/game/engine/sprites_lol.cpp:869 |
| kLoLDscDoor4 | door | monsterShift | the shift of the monster of the door of this dimension of the scene: the engine subtracts it from the place of the monster | upstream: engines/kyra/engine/sprites_lol.cpp:855; port: lolcore/game/engine/sprites_lol.cpp:870 |
| kLoLDscDoorX | door | x | the place of the monster of the door of this kind, to the right (the table says which coordinate it is) | upstream: engines/kyra/engine/sprites_lol.cpp:871; port: lolcore/game/engine/sprites_lol.cpp:886 |
| kLoLDscDoorY | door | y | the place of the monster of the door of this kind, down (the table says which coordinate it is) | upstream: engines/kyra/engine/sprites_lol.cpp:842; port: lolcore/game/engine/sprites_lol.cpp:857 |
| kLoLSceneItemOffs | offset | itemOffset | the shift of the drawing of the thing of the scene: the engine reads the first eight bytes for the place to the right and the next eight for the place down | upstream: engines/kyra/engine/sprites_lol.cpp:524, engines/kyra/engine/sprites_lol.cpp:525; port: lolcore/game/engine/sprites_lol.cpp:539, lolcore/game/engine/sprites_lol.cpp:540 |

## The tables of the interface

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLButtonList1 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/gui/gui_lol.cpp:821, engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/gui/gui_lol.cpp:838, lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLButtonList2 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/gui/gui_lol.cpp:859, engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/gui/gui_lol.cpp:876, lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLButtonList3 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/gui/gui_lol.cpp:840, engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/gui/gui_lol.cpp:857, lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLButtonList4 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/gui/gui_lol.cpp:843, engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/gui/gui_lol.cpp:860, lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLButtonList5 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/gui/gui_lol.cpp:846, engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/gui/gui_lol.cpp:863, lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLButtonList6 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLButtonList7 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/gui/gui_lol.cpp:891, engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/gui/gui_lol.cpp:908, lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLButtonList8 | button | buttonNumber | the number of the button of the definitions of the buttons; the byte 0xFF ends the list | upstream: engines/kyra/engine/lol.cpp:2267, engines/kyra/gui/gui_rpg.cpp:80; port: lolcore/game/engine/lol.cpp:2284, lolcore/game/gui/gui_rpg.cpp:95 |
| kLoLSpellbookCoords | coord | x, y | the place of the spell in the book of the spells: the table holds six pairs of bytes (the place to the right, the place down) | upstream: engines/kyra/engine/lol.cpp:3242, engines/kyra/engine/lol.cpp:3289; port: lolcore/game/engine/lol.cpp:3259, lolcore/game/engine/lol.cpp:3306 |
| kLoLSpellbookAnim | animation | frameDelay, firstFrame, lastFrame, soundId | the animation of the spell in the book of the spells: every spell has four bytes (the time between the frames, the first frame, the last frame and the sound) | upstream: engines/kyra/engine/lol.h:1215, engines/kyra/engine/lol.cpp:3296, engines/kyra/engine/lol.cpp:3249; port: lolcore/game/engine/lol.h:1261, lolcore/game/engine/lol.cpp:3313, lolcore/game/engine/lol.cpp:3266 |
| kLoLHealShapeFrames | frame | shapeFrame | the number of the frame of the shape of the healing of this frame: the table holds five groups of sixteen frames | upstream: engines/kyra/engine/lol.cpp:2298, engines/kyra/engine/lol.cpp:2299; port: lolcore/game/engine/lol.cpp:2315, lolcore/game/engine/lol.cpp:2316 |
| kLoLFireballCoords | coord | flightProgress | the number of the hundredth of the way of the fireball of this table of the flight: the engine takes the place to the right from the first half of the table and the place down from the second half | upstream: engines/kyra/engine/lol.cpp:2637, engines/kyra/engine/lol.cpp:2638; port: lolcore/game/engine/lol.cpp:2654, lolcore/game/engine/lol.cpp:2655 |

## The tables of the games of the family (the RPG)

The port does not play these games, but the tables are in the file of the tables
of the engine, and the engine of the family reads them.

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kRpgCommonDscBlockMap | block | blockNumber | the number of the block of the scene of the dungeon in this direction | upstream: engines/kyra/engine/scene_rpg.cpp:129, engines/kyra/engine/scene_rpg.cpp:130; port: lolcore/game/engine/scene_rpg.cpp:122, lolcore/game/engine/scene_rpg.cpp:123 |
| kRpgCommonDscDimData1 | dimData | dimensionOffset | the shift of the shape of the scene of the dungeon in this dimension | upstream: engines/kyra/engine/scene_rpg.cpp:64; port: lolcore/game/engine/scene_rpg.cpp:57 |
| kRpgCommonDscDimData2 | dimData | dimensionOffset | the shift of the shape of the scene of the dungeon in this dimension: the table holds a pair of bytes for every shape | upstream: engines/kyra/engine/scene_rpg.cpp:48, engines/kyra/engine/scene_rpg.cpp:56; port: lolcore/game/engine/scene_rpg.cpp:41, lolcore/game/engine/scene_rpg.cpp:49 |
| kRpgCommonDscDimMap | dim | dimensionNumber | the number of the dimension of the scene of the dungeon of this block | upstream: engines/kyra/engine/scene_rpg.cpp:102, engines/kyra/engine/sprites_lol.cpp:852; port: lolcore/game/engine/scene_rpg.cpp:95, lolcore/game/engine/sprites_lol.cpp:867 |
| kRpgCommonDscDoorScaleOffs | offset | doorScaleOffset | the shift of the scaling of the door of this wall | upstream: engines/kyra/engine/scene_lol.cpp:1433, engines/kyra/engine/eob.cpp:820; port: lolcore/game/engine/scene_lol.cpp:1449 |


## The other tables of the file

The names of the fields of these tables are already the names of the upstream,
and they are not touched by the wave.  The tables are here with their proof,
so that the specification has a line for every table of the file.

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLBaseDscY | y | y | the place of the shape of the scene of the dungeon, down | upstream: engines/kyra/resource/staticres_lol.cpp:295; port: lolcore/game/engine/lol.h:1077, lolcore/game/engine/scene_lol.cpp:1536 |
| kLoLDscOvlIndex | overlayIndex | overlayIndex | the number of the overlay of the shape of the scene of the dungeon | upstream: engines/kyra/resource/staticres_lol.cpp:292; port: lolcore/game/engine/lol.h:1074, lolcore/game/engine/scene_lol.cpp:1466 |
| kLoLExpRequirements | experience | experience | the experience that a level of a skill costs | upstream: engines/kyra/resource/staticres_lol.cpp:271; port: lolcore/game/engine/lol.h:946, lolcore/game/script/script_lol.cpp:2141 |
| kLoLGameShapeMap | shapeIndex | shapeIndex | the number of the shape of the thing of the game | upstream: engines/kyra/resource/staticres_lol.cpp:263; port: lolcore/game/engine/lol.h:899, lolcore/game/engine/sprites_lol.cpp:598 |
| kLoLIngameGMSfxIndex | soundIndex | soundIndex | the number of the sound of the game for the General MIDI | upstream: engines/kyra/resource/staticres_lol.cpp:259; port: lolcore/game/engine/lol.h:518, lolcore/game/sound/sound_lol.cpp:210 |
| kLoLIngameMT32SfxIndex | soundIndex | soundIndex | the number of the sound of the game for the MT32 | upstream: engines/kyra/resource/staticres_lol.cpp:260; port: lolcore/game/engine/lol.h:520, lolcore/game/sound/sound_lol.cpp:208 |
| kLoLIngamePakFiles | the whole table | the names of the files | the names of the files of the packs of the engine of the game | upstream: engines/kyra/resource/staticres_lol.cpp:255; port: lolcore/game/engine/lol.h:355 |
| kLoLIngamePcSpkSfxIndex | soundIndex | soundIndex | the number of the sound of the game for the speaker of the PC | upstream: engines/kyra/resource/staticres_lol.cpp:261; port: lolcore/game/engine/lol.h:522, lolcore/game/sound/sound_lol.cpp:212 |
| kLoLIngameSfxFiles | the whole table | the names of the files | the names of the files of the sounds of the game | upstream: engines/kyra/resource/staticres_lol.cpp:307; port: lolcore/game/script/script_lol.cpp:1864 |
| kLoLIngameSfxIndex | soundIndex | soundIndex | the number of the sound of the game for every event of the game | upstream: engines/kyra/resource/staticres_lol.cpp:257; port: lolcore/game/engine/lol.h:516, lolcore/game/script/script_lol.cpp:1859 |
| kLoLLevelDatList | the whole table | the names of the files | the names of the files of the data of the levels | upstream: engines/kyra/resource/staticres_lol.cpp:283; port: lolcore/game/engine/lol.h:1068, lolcore/game/engine/scene_lol.cpp:165 |
| kLoLLevelShpList | the whole table | the names of the files | the names of the files of the shapes of the levels | upstream: engines/kyra/resource/staticres_lol.cpp:282; port: lolcore/game/engine/lol.h:1069, lolcore/game/engine/scene_lol.cpp:165 |
| kLoLMapStringId | stringId | stringId | the number of the string of the name of the level on the map | upstream: engines/kyra/resource/staticres_lol.cpp:325; port: lolcore/game/engine/lol.h:1345, lolcore/game/engine/lol.cpp:4317 |
| kLoLMusicTrackMap | fileIndex | fileIndex | the number of the file of the music (LORE%02d) of every sound of the game | upstream: engines/kyra/resource/staticres_lol.cpp:258; port: lolcore/game/engine/lol.h:515, lolcore/game/sound/sound_lol.cpp:267 |
| kLoLMusicTrackMap | fileLetter | fileLetter | the letter of the music: a, b or c | upstream: engines/kyra/resource/staticres_lol.cpp:258; port: lolcore/game/engine/lol.h:515, lolcore/game/sound/sound_lol.cpp:267 |
| kLoLMusicTrackMap | trackNo | trackNo | the number of the track inside the file of the music | upstream: engines/kyra/resource/staticres_lol.cpp:258; port: lolcore/game/engine/lol.h:515, lolcore/game/sound/sound_lol.cpp:267 |
| kLoLScrollXBottom | x | x | the place of the right edge of the screen of the scrolling, at the bottom | upstream: engines/kyra/resource/staticres_lol.cpp:304; port: lolcore/game/engine/lol.h:1030, lolcore/game/engine/scene_lol.cpp:833 |
| kLoLScrollXTop | x | x | the place of the right edge of the screen of the scrolling, at the top | upstream: engines/kyra/resource/staticres_lol.cpp:302; port: lolcore/game/engine/lol.h:1028, lolcore/game/engine/scene_lol.cpp:832 |
| kLoLScrollYBottom | y | y | the place of the bottom edge of the screen of the scrolling | upstream: engines/kyra/resource/staticres_lol.cpp:305; port: lolcore/game/engine/lol.h:1031, lolcore/game/engine/scene_lol.cpp:833 |
| kLoLScrollYTop | y | y | the place of the top edge of the screen of the scrolling | upstream: engines/kyra/resource/staticres_lol.cpp:303; port: lolcore/game/engine/lol.h:1029, lolcore/game/engine/scene_lol.cpp:832 |
| kRpgCommonDscBlockIndex | blockIndex | blockIndex | the number of the block of the scene of the dungeon of this block of the direction | upstream: engines/kyra/resource/staticres_rpg.cpp:70; port: lolcore/game/engine/kyra_rpg.h:448, lolcore/game/engine/scene_rpg.cpp:308 |
| kRpgCommonDscDoorFrameY1 | y | y | the place of the first frame of the door of the dungeon, down | upstream: engines/kyra/resource/staticres_rpg.cpp:74; port: lolcore/game/engine/kyra_rpg.h:454, lolcore/game/engine/scene_rpg.cpp:106 |
| kRpgCommonDscDoorFrameY2 | y | y | the place of the second frame of the door of the dungeon, down | upstream: engines/kyra/resource/staticres_rpg.cpp:75; port: lolcore/game/engine/kyra_rpg.h:455, lolcore/game/engine/scene_rpg.cpp:107 |
| kRpgCommonDscDoorShapeIndex | shapeIndex | shapeIndex | the number of the shape of the door of the dungeon | upstream: engines/kyra/resource/staticres_rpg.cpp:72; port: lolcore/game/engine/kyra_rpg.h:451, lolcore/game/engine/scene_lol.cpp:1454 |
| kRpgCommonDscDoorY2 | y | y | the place of the door of the dungeon, down | upstream: engines/kyra/resource/staticres_rpg.cpp:73; port: lolcore/game/engine/kyra_rpg.h:453, lolcore/game/engine/sprites_lol.cpp:852 |
| kRpgCommonDscShapeIndex | shapeIndex | shapeIndex | the number of the shape of the scene of the dungeon | upstream: engines/kyra/resource/staticres_rpg.cpp:64; port: lolcore/game/engine/kyra_rpg.h:441, lolcore/game/engine/scene_lol.cpp:1464 |
| kRpgCommonDscTileIndex | tileIndex | tileIndex | the number of the tile of the scene of the dungeon | upstream: engines/kyra/resource/staticres_rpg.cpp:65; port: lolcore/game/engine/kyra_rpg.h:449, lolcore/game/engine/scene_lol.cpp:1418 |
| kRpgCommonDscX | x | x | the place of the shape of the scene of the dungeon, to the right | upstream: engines/kyra/resource/staticres_rpg.cpp:63; port: lolcore/game/engine/kyra_rpg.h:445, lolcore/game/engine/scene_lol.cpp:1525 |

## The raw tables

These two tables stay raw: the file of the tables keeps their bytes as they
are, and the note of the table says where the engine reads them.

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| k2FontData | the whole table | raw | the font of the engine for the screens of the DOS: the upstream reads the bytes and gives them to the screen, and the layout of the font is not established | upstream: engines/kyra/graphics/screen.cpp:1480, engines/kyra/graphics/screen.cpp:1481; port: the port does not read this table (the port draws the text with its own font) |
| kLoLMapCursorOvl | the whole table | raw | the picture of the cursor of the map: the upstream copies the bytes into the overlay of the cursor; the layout of the picture is not established | upstream: engines/kyra/resource/staticres_lol.cpp:342; port: lolcore/game/engine/lol.cpp:4518 |
| kLoLHistory | the whole table | raw | the text of the history of the game: the engine reads the bytes of the table and shows them as the text of the chapters; the layout of the table is not established | upstream: engines/kyra/sequence/sequences_lol.cpp:805; port: lolcore/game/sequence/sequences_lol.cpp:823 |

## The tables the port reads itself

These two tables are not raw and not typed: the port reads them itself, and
the wave W7d made it take the records of the file by their names.

| the table | the field | the name | what it means | the proof (file:line) |
| --- | --- | --- | --- | --- |
| kLoLLegendData | shapeIndex | shapeIndex, enable, stringId | the entries of the legend of the map: every entry is the shape of the mark, the flag that says that the mark is shown, and the number of the string of its name; the file of the tables before the wave held the shape and the flag in one word, and the wave W7d splits them | upstream: engines/kyra/resource/staticres_lol.cpp:327, engines/kyra/resource/staticres_lol.cpp:333, engines/kyra/engine/lol.cpp:4398; port: lolcore/game/engine/lol.cpp:4415 |
| kLoLLightningDefs | lastFrame | lastFrame, frameDiv, sfxId | the animation of the lightning of the five levels of the spell: the first frame, the number of the frames and the sound | upstream: engines/kyra/resource/staticres_lol.cpp:353, engines/kyra/engine/lol.cpp:2836; port: lolcore/game/engine/lol.cpp:2853 |
