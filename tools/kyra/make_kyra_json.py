#!/usr/bin/env python3
"""Extract the static tables of the Kyra engine from KYRA.DAT into JSON.

KYRA.DAT is the static resource file of the ScummVM Kyra engine.  This script
reads the archive the way the engine reads it and writes the tables of the
Lands of Lore build as JSON, so that the port can work from a text file
instead of a binary engine-data blob.

The tables are not a list of bytes: every table is written as a list of
records with named fields, with the type and the meaning of every field, and
with the place where the name comes from.  The names are taken from the
upstream ScummVM (the structures of the typed tables live in
engines/kyra/engine/lol.h), and from our own port where the upstream has no
name.  A table whose structure is not established stays raw, with a note that
says so: a wrong meaning is worse than a missing one.

The script needs no dependencies beyond the standard library of Python.
"""

import argparse
import hashlib
import json
import os
import re
import sys

# The build of Lands of Lore the tables of the port come from: the
# edition on the floppy, DOS, English.  The descriptor of a build is 16 bit:
# (game << 12) | (platform << 8) | (special << 4) | language.  The id map of
# a build is the member named "0%01X%01X%01X000%01X" of those four numbers.
#
# The special of the build says which edition it is.  The rule is the one of
# the engine of ScummVM (getSpecialID, engines/kyra/resource/staticres.cpp):
# 0 is the edition on the floppy, 1 is the edition on the CD (the talkie one,
# with the voices), 2 is the demo on the floppy, 3 is the demo on the CD and 4
# is the old edition on the floppy.
#
# The port runs the data of the CD, so the tables of the port are the tables
# of the edition on the CD: that is the build the engine of ScummVM reads
# when it runs the talkie (getSpecialID), and the bytes of the map of the
# shapes of that build (kLoLGameShapeMap) are in the MAIN.EXE of the CD.
# The tables of the port were written against the edition on the floppy, and
# that was wrong: the map of the shapes of the floppy edition names another
# shape for every weapon, so the icon of the weapon in the hand of the hero
# was the icon of another weapon (a crossbow instead of a dagger).
LOL_BUILD = 0x5011

# The builds of the same game, on the same platform and in the same language,
# that the tables of the build of the port are taken from when the build of the
# port does not have them.  The demos are not there: their tables are the
# tables of a part of the game.  The file of the tables says which build
# every table comes from.  The edition on the floppy is the fallback: the
# file of the game (kLoLIngamePakFiles) and the fonts (k2FontData) are not in
# the edition on the CD.
LOL_FALLBACK_SPECIALS = (0,)

# The type of a record of the id map.  The names are the ones of the
# ResTypes enum of the engine (engines/kyra/resource/resource.h).
RES_TYPES = {
    0: "strings",
    1: "raw",
    2: "room_list",
    3: "shape_list",
    4: "amiga_sfx_table",
    5: "hoF_sequence_data",
    6: "hoF_seq_item_anim_data",
    7: "hoF_item_anim_definition",
    8: "lol_char_data",
    9: "lol_spell_data",
    10: "lol_compass_data",
    11: "lol_flight_shp_data",
    12: "lol_button_data",
    13: "raw_be16",
    14: "raw_be32",
    15: "eob2_sequence_data",
    16: "eob2_shape_data",
    17: "eob_npc_data",
}

# The byte order of the fields of the typed tables.
LE = "le"
BE = "be"

# --------------------------------------------------------------------------
# The tables of the Lands of Lore build.
#
# Every entry says what the table is, where the name of its fields comes from,
# and how the bytes of the table are laid out:
#
#   kind     "records"  the table is a list of records of the layout below
#            "strings"  the table is a list of strings
#   layout   the fields of one record: (name, type, doc)
#   count    the number of records; None means "one record with the fields"
#   note     set when the structure is not established
#
# A type is one of uint8, int8, uint16, int16, uint32, int32, char[n],
# string, and the arrays of them.  The byte order of the numbers is little
# endian, except the tables of the buttons, which the engine reads big endian.
# --------------------------------------------------------------------------

PORT_LOL = "port:lolcore/game/resource/staticres_lol.cpp"
PORT_RPG = "port:lolcore/game/resource/staticres_rpg.cpp"
UP_LOL = "upstream:engines/kyra/engine/lol.h"
UP_SOUND = "upstream:engines/kyra/sound/sound_lol.cpp"

SCHEMA = {
    # ---- the rules of the game (the typed tables) ----
    "kLoLCharacterDefs": {
        "kind": "records",
        "doc": "The defaults of the four heroes: their name, their race and "
               "sex, their face, their things and their skills.",
        "source": UP_LOL + ":49",
        "count": 9,
        "layout": [
            ("flags", "uint16", "the flags of the hero"),
            ("name", "char[11]", "the name of the hero"),
            ("raceClassSex", "uint8", "the race, the class and the sex of the hero"),
            ("id", "int16", "the id of the hero"),
            ("curFaceFrame", "uint8", "the frame of the face that is shown now"),
            ("tempFaceFrame", "uint8", "the frame of the face of the talk"),
            ("screamSfx", "uint8", "the sound of the scream"),
            ("defaultModifiers", "uint32", "a pointer in the engine; four empty "
                                          "bytes in the file, not used at run time"),
            ("itemsMight", "uint16[8]", "the might of the eight things of the hero"),
            ("protectionAgainstItems", "uint16[8]", "the protection of the eight things of the hero"),
            ("itemProtection", "uint16", "the protection of the things of the hero"),
            ("hitPointsCur", "int16", "the health of the hero now"),
            ("hitPointsMax", "uint16", "the health of the hero at the start"),
            ("magicPointsCur", "int16", "the magic of the hero now"),
            ("magicPointsMax", "uint16", "the magic of the hero at the start"),
            ("field_41", "uint8", "a field without a name in the upstream"),
            ("damageSuffered", "uint16", "the damage the hero has suffered"),
            ("weaponHit", "uint16", "the hit of the weapon"),
            ("totalMightModifier", "uint16", "the total modifier of the might"),
            ("totalProtectionModifier", "uint16", "the total modifier of the protection"),
            ("might", "uint16", "the might of the hero"),
            ("protection", "uint16", "the protection of the hero"),
            ("nextAnimUpdateCountdown", "int16", "the countdown to the next animation"),
            ("items", "uint16[11]", "the eleven things of the hero"),
            ("skillLevels", "uint8[3]", "the levels of the three skills"),
            ("skillModifiers", "int8[3]", "the modifiers of the three skills"),
            ("experiencePts", "int32[3]", "the experience of the three skills"),
            ("characterUpdateEvents", "uint8[5]", "the five events of the update of the hero"),
            ("characterUpdateDelay", "uint8[5]", "the five delays of the update of the hero"),
        ],
    },
    "kLoLSpellProperties": {
        "kind": "records",
        "doc": "The properties of every spell of the game: what it costs and what it does.",
        "source": UP_LOL + ":81",
        "count": 17,
        "layout": [
            ("spellNameCode", "uint16", "the code of the name of the spell"),
            ("mpRequired", "uint16[4]", "the magic the spell costs"),
            ("field_a", "uint16", "a field without a name in the upstream"),
            ("field_c", "uint16", "a field without a name in the upstream"),
            ("hpRequired", "uint16[4]", "the health the spell costs"),
            ("field_16", "uint16", "a field without a name in the upstream"),
            ("field_18", "uint16", "a field without a name in the upstream"),
            ("flags", "uint16", "the flags of the spell"),
        ],
    },
    "kLoLCompassDefs": {
        "kind": "records",
        "doc": "The compass of the game: the shape of every direction and where it is drawn.",
        "source": UP_LOL + ":169",
        "count": 32,
        "layout": [
            ("shapeIndex", "uint8", "the shape of the direction"),
            ("x", "int8", "the x of the direction on the shape"),
            ("y", "int8", "the y of the direction on the shape"),
            ("flags", "uint8", "the flags of the direction"),
        ],
    },
    "kLoLFlyingObjectShp": {
        "kind": "records",
        "doc": "The shapes of the objects that fly: the three shapes and the flags of the drawing.",
        "source": UP_LOL + ":212",
        "count": 13,
        "layout": [
            ("shapeFront", "uint8", "the shape from the front"),
            ("shapeBack", "uint8", "the shape from behind"),
            ("shapeLeft", "uint8", "the shape from the left"),
            ("drawFlags", "uint8", "the flags of the drawing"),
            ("flipFlags", "uint8", "the flags of the turning"),
        ],
    },
    "kLoLButtonDefs": {
        "kind": "records",
        "doc": "The buttons of the interface of the game: the keys, the place and the size of each.",
        "source": UP_LOL + ":176",
        "count": 95,
        "endian": BE,
        "layout": [
            ("buttonflags", "uint16", "the flags of the button"),
            ("keyCode", "uint16", "the key of the button"),
            ("keyCode2", "uint16", "the second key of the button"),
            ("x", "int16", "the x of the button"),
            ("y", "int16", "the y of the button"),
            ("w", "uint16", "the width of the button"),
            ("h", "uint16", "the height of the button"),
            ("index", "uint16", "the index of the button"),
            ("screenDim", "uint16", "the dim of the screen of the button"),
        ],
    },

    # ---- the names ----
    "kLoLIngamePakFiles": {
        "kind": "strings",
        "doc": "The names of the archives of the game.",
        "source": PORT_LOL + ":270",
    },
    "kLoLIngameSfxFiles": {
        "kind": "strings",
        "doc": "The names of the sounds of the game.",
        "source": PORT_LOL + ":322",
    },
    "kLoLLevelShpList": {
        "kind": "strings",
        "doc": "The names of the shape files of the levels.",
        "source": PORT_LOL + ":297",
    },
    "kLoLLevelDatList": {
        "kind": "strings",
        "doc": "The names of the data files of the levels.",
        "source": PORT_LOL + ":298",
    },
    "kRpgCommonMoreStrings": {
        "kind": "strings",
        "doc": "The names of the rooms of the dungeon of the RPG games of the family.",
        "source": PORT_RPG + ":95",
    },

    # ---- the music and the sounds ----
    "kLoLMusicTrackMap": {
        "kind": "records",
        "doc": "The music of the game: for every track the number of the file, the "
               "letter of the music and the number of the track.",
        "source": UP_SOUND + ":267",
        "count": 80,
        "layout": [
            ("fileIndex", "uint8", "the number of the music file (LORE%02d)"),
            ("fileLetter", "char[1]", "the letter of the music: a, b or c"),
            ("trackNo", "uint8", "the number of the track inside the file"),
        ],
    },
    "kLoLIngameSfxIndex": {
        "kind": "records",
        "doc": "The index of the sounds of the game: the number of the sound of every event.",
        "source": PORT_LOL + ":272",
        "endian": BE,
        "count": 500,
        "layout": [("soundIndex", "int16", "the number of the sound of the event")],
    },
    "kLoLIngameGMSfxIndex": {
        "kind": "records",
        "doc": "The index of the sounds of the game for the General MIDI driver.",
        "source": PORT_LOL + ":274",
        "count": 250,
        "layout": [("soundIndex", "uint8", "the number of the sound of the event")],
    },
    "kLoLIngameMT32SfxIndex": {
        "kind": "records",
        "doc": "The index of the sounds of the game for the MT32 driver.",
        "source": PORT_LOL + ":275",
        "count": 250,
        "layout": [("soundIndex", "uint8", "the number of the sound of the event")],
    },
    "kLoLIngamePcSpkSfxIndex": {
        "kind": "records",
        "doc": "The index of the sounds of the game for the speaker of the PC.",
        "source": PORT_LOL + ":276",
        "count": 250,
        "layout": [("soundIndex", "uint8", "the number of the sound of the event")],
    },

    # ---- the shapes of the scenes ----
    "kLoLGameShapeMap": {
        "kind": "records",
        "doc": "The map of the shapes of the scenes: the shape of every piece of a scene.",
        "source": PORT_LOL + ":278",
        "count": 276,
        "layout": [("shapeIndex", "int8", "the shape of the piece of the scene")],
    },
    "kLoLSceneItemOffs": {
        "kind": "records",
        "doc": "The offsets of the items of a scene.",
        "source": PORT_LOL + ":279",
        "count": 8,
        "layout": [("offset", "int8", "the offset of the item of the scene")],
    },
    "kLoLDscWalls": {
        "kind": "records",
        "doc": "The walls of the dungeon scenes.",
        "source": PORT_LOL + ":304",
        "count": 36,
        "layout": [("wall", "int8", "the wall of the dungeon scene")],
    },
    "kLoLDscOvlMap": {
        "kind": "records",
        "doc": "The map of the overlays of the dungeon scenes.",
        "source": PORT_LOL + ":306",
        "count": 10,
        "layout": [("overlay", "uint8", "the overlay of the piece of the scene")],
    },
    "kLoLDscOvlIndex": {
        "kind": "records",
        "doc": "The index of the overlays of the dungeon scenes.",
        "source": PORT_LOL + ":307",
        "count": 20,
        "layout": [("overlayIndex", "uint8", "the index of the overlay")],
    },
    "kLoLBaseDscY": {
        "kind": "records",
        "doc": "The y of the base of the scenes of the dungeon.",
        "source": PORT_LOL + ":310",
        "count": 36,
        "layout": [("y", "int8", "the y of the base of the scene")],
    },
    "kLoLDscScaleWidthData": {
        "kind": "records",
        "doc": "The width of the scaling of the shapes of the dungeon scenes.",
        "source": PORT_LOL + ":308",
        "endian": BE,
        "count": 36,
        "layout": [("width", "uint16", "the width of the shape")],
    },
    "kLoLDscScaleHeightData": {
        "kind": "records",
        "doc": "The height of the scaling of the shapes of the dungeon scenes.",
        "source": PORT_LOL + ":309",
        "endian": BE,
        "count": 36,
        "layout": [("height", "uint16", "the height of the shape")],
    },
    "kLoLDscDoorScale": {
        "kind": "records",
        "doc": "The scaling of the monsters at the doors of the dungeon scenes.",
        "source": PORT_LOL + ":312",
        "endian": BE,
        "count": 8,
        "layout": [("scale", "uint16", "the scale of the monster at the door")],
    },
    "kLoLDscDoor4": {
        "kind": "records",
        "doc": "The four kinds of the doors of the dungeon scenes.",
        "source": PORT_LOL + ":313",
        "endian": BE,
        "count": 4,
        "layout": [("door", "uint16", "the kind of the door")],
    },
    "kLoLDscDoorX": {
        "kind": "records",
        "doc": "The x of the monsters at the doors of the dungeon scenes.",
        "source": PORT_LOL + ":314",
        "endian": BE,
        "count": 576,
        "layout": [("x", "int16", "the x of the monster at the door")],
    },
    "kLoLDscDoorY": {
        "kind": "records",
        "doc": "The y of the monsters at the doors of the dungeon scenes.",
        "source": PORT_LOL + ":315",
        "endian": BE,
        "count": 576,
        "layout": [("y", "int16", "the y of the monster at the door")],
    },

    # ---- the heroes and their things ----
    "kLoLCharInvIndex": {
        "kind": "records",
        "doc": "The index of the things of the heroes: where the things of every hero start.",
        "source": PORT_LOL + ":280",
        "count": 5,
        "layout": [("offset", "uint8", "the offset of the things of the hero")],
    },
    "kLoLCharInvDefs": {
        "kind": "records",
        "doc": "The places of the things of the heroes: every slot of every "
               "inventory is a pair of bytes (the place to the right, the place "
               "down); the byte 0xFF says that the slot is not there.",
        "source": PORT_LOL + ":281",
        "count": 44,
        "layout": [
            ("x", "uint8", "the place of the slot to the right"),
            ("y", "uint8", "the place of the slot down"),
        ],
    },
    "kLoLCharDefsMan": {
        "kind": "records",
        "doc": "The things of the hero Richard: their numbers.",
        "source": PORT_LOL + ":282",
        "endian": BE,
        "count": 9,
        "layout": [("item", "uint16", "the number of the thing of the hero")],
    },
    "kLoLCharDefsWoman": {
        "kind": "records",
        "doc": "The things of the hero Akana: their numbers.",
        "source": PORT_LOL + ":283",
        "endian": BE,
        "count": 9,
        "layout": [("item", "uint16", "the number of the thing of the hero")],
    },
    "kLoLCharDefsKieran": {
        "kind": "records",
        "doc": "The things of the hero Kieran: their numbers.",
        "source": PORT_LOL + ":284",
        "endian": BE,
        "count": 9,
        "layout": [("item", "uint16", "the number of the thing of the hero")],
    },
    "kLoLCharDefsAkshel": {
        "kind": "records",
        "doc": "The things of the hero Torham: their numbers.",
        "source": PORT_LOL + ":285",
        "endian": BE,
        "count": 9,
        "layout": [("item", "uint16", "the number of the thing of the hero")],
    },
    "kLoLInventoryDesc": {
        "kind": "records",
        "doc": "The description of the places of the inventory of the hero.",
        "source": PORT_LOL + ":296",
        "endian": BE,
        "count": 11,
        "layout": [("description", "uint16", "the description of the place of the inventory")],
    },
    "kLoLItemPrices": {
        "kind": "records",
        "doc": "The prices of the things of the game: the price of every thing "
               "of the shop, in the order of the game.",
        "source": "upstream:engines/kyra/resource/staticres_lol.cpp:286",
        "endian": BE,
        "count": 46,
        "layout": [("price", "uint16", "the price of the thing")],
    },
    "kLoLStashSetup": {
        "kind": "records",
        "doc": "The setup of the stash of the guild: the places of its things.",
        "source": PORT_LOL + ":302",
        "count": 12,
        "layout": [("slot", "uint8", "the place of the thing of the stash")],
    },

    # ---- the monsters ----
    "kLoLExpRequirements": {
        "kind": "records",
        "doc": "The experience that a monster of every level gives.",
        "source": PORT_LOL + ":286",
        "endian": BE,
        "count": 11,
        "layout": [("experience", "int32", "the experience of the monster of the level")],
    },
    "kLoLMonsterModifiers1": {
        "kind": "records",
        "doc": "The first part of the modifiers of the monsters: the fighting values.",
        "source": PORT_LOL + ":287",
        "endian": BE,
        "count": 3,
        "layout": [("modifier", "uint16", "the modifier of the monsters")],
    },
    "kLoLMonsterModifiers2": {
        "kind": "records",
        "doc": "The second part of the modifiers of the monsters: the things and the protection.",
        "source": PORT_LOL + ":288",
        "endian": BE,
        "count": 3,
        "layout": [("modifier", "uint16", "the modifier of the monsters")],
    },
    "kLoLMonsterModifiers3": {
        "kind": "records",
        "doc": "The third part of the modifiers of the monsters: the skills and the flags.",
        "source": PORT_LOL + ":289",
        "endian": BE,
        "count": 3,
        "layout": [("modifier", "uint16", "the modifier of the monsters")],
    },
    "kLoLMonsterModifiers4": {
        "kind": "records",
        "doc": "The fourth part of the modifiers of the monsters: the chance "
               "to evade.",
        "source": "upstream:engines/kyra/resource/staticres_lol.cpp:275",
        "endian": BE,
        "count": 3,
        "layout": [("modifier", "uint16", "the modifier of the monsters")],
    },
    "kLoLMonsterShiftOffsets": {
        "kind": "records",
        "doc": "The offsets of the shape of the monsters when they move.",
        "source": PORT_LOL + ":291",
        "count": 32,
        "layout": [("offset", "int8", "the offset of the shape of the monster")],
    },
    "kLoLMonsterDirFlags": {
        "kind": "records",
        "doc": "The flags of the directions of the monsters.",
        "source": PORT_LOL + ":292",
        "count": 16,
        "layout": [("flags", "uint8", "the flags of the direction of the monster")],
    },
    "kLoLMonsterScaleX": {
        "kind": "records",
        "doc": "The scaling of the monsters along the x.",
        "source": PORT_LOL + ":293",
        "count": 32,
        "layout": [("scale", "uint8", "the scaling of the monster along the x")],
    },
    "kLoLMonsterScaleY": {
        "kind": "records",
        "doc": "The scaling of the monsters along the y.",
        "source": PORT_LOL + ":294",
        "count": 30,
        "layout": [("scale", "uint8", "the scaling of the monster along the y")],
    },
    "kLoLMonsterScaleWH": {
        "kind": "records",
        "doc": "The scaling of the monsters in the width and in the height.",
        "source": PORT_LOL + ":295",
        "endian": BE,
        "count": 65,
        "layout": [("scale", "uint16", "the scaling of the monster in the width and in the height")],
    },

    # ---- the interface ----
    "kLoLScrollXTop": {
        "kind": "records",
        "doc": "The x of the upper left corner of the visible part of the screen.",
        "source": PORT_LOL + ":317",
        "count": 5,
        "layout": [("x", "uint8", "the x of the corner of the screen")],
    },
    "kLoLScrollYTop": {
        "kind": "records",
        "doc": "The y of the upper left corner of the visible part of the screen.",
        "source": PORT_LOL + ":318",
        "count": 5,
        "layout": [("y", "uint8", "the y of the corner of the screen")],
    },
    "kLoLScrollXBottom": {
        "kind": "records",
        "doc": "The x of the lower right corner of the visible part of the screen.",
        "source": PORT_LOL + ":319",
        "count": 5,
        "layout": [("x", "uint8", "the x of the corner of the screen")],
    },
    "kLoLScrollYBottom": {
        "kind": "records",
        "doc": "The y of the lower right corner of the visible part of the screen.",
        "source": PORT_LOL + ":320",
        "count": 5,
        "layout": [("y", "uint8", "the y of the corner of the screen")],
    },
    "kLoLMapStringId": {
        "kind": "records",
        "doc": "The numbers of the strings of the map of the game.",
        "source": PORT_LOL + ":340",
        "endian": BE,
        "count": 30,
        "layout": [("stringId", "uint16", "the number of the string of the map")],
    },
    "kLoLLegendData": {
        "kind": "records",
        "doc": "The legend of the map: the shape, the place and the text of every place.",
        "source": PORT_LOL + ":342",
        "count": 12,
        "note": "the last record is the end marker of the list (0xFFFF, 0xFFFF). "
                "The engine reads the table with a step of the size of the entry, "
                "and the size of the entry is the size of the table divided by "
                "twelve: the entry of the edition on the CD is five bytes (the "
                "shape, the flag, the place of the legend on the screen and the "
                "number of the text), the entry of the edition on the floppy is "
                "four bytes (the place of the legend is not in it)",
        "layout": [
            ("shapeIndex", "uint8", "the shape of the mark of the legend of the map"),
            ("enable", "uint8", "the flag of the mark of the legend of the map"),
            ("y", "int8", "the place of the legend of the map on the screen"),
            ("stringId", "uint16", "the number of the string of the name of the mark"),
        ],
    },
    "kLoLMapCursorOvl": {
        "kind": "raw",
        "doc": "The image of the cursor of the map.",
        "source": PORT_LOL + ":358",
        "note": "the bytes of the picture of the cursor; the layout of the picture "
                "is not established here",
    },
    "kLoLSpellbookCoords": {
        "kind": "records",
        "doc": "The places of the pictures of the spell book: every spell has "
               "a pair of bytes (the place to the right, the place down).",
        "source": PORT_LOL + ":364",
        "count": 6,
        "layout": [
            ("x", "uint8", "the place of the picture to the right"),
            ("y", "uint8", "the place of the picture down"),
        ],
    },
    "kLoLSpellbookAnim": {
        "kind": "records",
        "doc": "The animation of the pictures of the spell book: every spell has "
               "four bytes (the time between the frames, the first frame, the "
               "last frame and the sound).",
        "source": PORT_LOL + ":365",
        "count": 7,
        # The roles of the bytes are the ones of upstream: the call of
        # playSpellAnimation (engines/kyra/engine/lol.h:1215) takes the first
        # frame, the last frame and the time between the frames, and the sound
        # is played from the fourth byte (engines/kyra/engine/lol.cpp:3249).
        "layout": [
            ("frameDelay", "uint8", "the time between the frames of the picture"),
            ("firstFrame", "uint8", "the first frame of the picture"),
            ("lastFrame", "uint8", "the last frame of the picture"),
            ("soundId", "uint8", "the number of the sound"),
        ],
    },
    "kLoLHealShapeFrames": {
        "kind": "records",
        "doc": "The frames of the pictures of the healing.",
        "source": PORT_LOL + ":366",
        "count": 80,
        "layout": [("frame", "uint8", "a frame of the picture of the healing")],
    },
    "kLoLLightningDefs": {
        "kind": "records",
        "doc": "The properties of the lightning: the frames, the speed and the sound.",
        "source": PORT_LOL + ":368",
        "count": 5,
        "layout": [
            ("lastFrame", "uint8", "the last frame of the lightning"),
            ("frameDiv", "uint8", "the divisor of the frames of the lightning"),
            ("sfxId", "uint16", "the number of the sound of the lightning"),
        ],
    },
    "kLoLFireballCoords": {
        "kind": "records",
        "doc": "The places of the fireballs.",
        "source": PORT_LOL + ":379",
        "endian": BE,
        "count": 256,
        "layout": [("coord", "int16", "a coordinate of the fireball")],
    },
    "kLoLButtonList1": {
        "kind": "records",
        "doc": "The first list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":331",
        "count": 40,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },
    "kLoLButtonList2": {
        "kind": "records",
        "doc": "The second list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":332",
        "count": 15,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },
    "kLoLButtonList3": {
        "kind": "records",
        "doc": "The third list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":333",
        "count": 2,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },
    "kLoLButtonList4": {
        "kind": "records",
        "doc": "The fourth list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":334",
        "count": 15,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },
    "kLoLButtonList5": {
        "kind": "records",
        "doc": "The fifth list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":335",
        "count": 16,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },
    "kLoLButtonList6": {
        "kind": "records",
        "doc": "The sixth list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":336",
        "count": 14,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },
    "kLoLButtonList7": {
        "kind": "records",
        "doc": "The seventh list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":337",
        "count": 3,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },
    "kLoLButtonList8": {
        "kind": "records",
        "doc": "The eighth list of the buttons of the interface: their numbers.",
        "source": PORT_LOL + ":338",
        "count": 2,
        "layout": [("button", "uint8", "the number of a button of the interface")],
    },

    # ---- the tables shared with the RPG games of the family ----
    "kRpgCommonDscShapeIndex": {
        "kind": "records",
        "doc": "The index of the shapes of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":79",
        "count": 36,
        "layout": [("shapeIndex", "int8", "the shape of the piece of the scene")],
    },
    "kRpgCommonDscX": {
        "kind": "records",
        "doc": "The x of the pieces of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":78",
        "endian": BE,
        "count": 36,
        "layout": [("x", "int16", "the x of the piece of the scene")],
    },
    "kRpgCommonDscTileIndex": {
        "kind": "records",
        "doc": "The index of the tiles of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":80",
        "count": 18,
        "layout": [("tileIndex", "uint8", "the tile of the piece of the scene")],
    },
    "kRpgCommonDscDimData1": {
        "kind": "records",
        "doc": "The data of the dims of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":81",
        "count": 324,
        "layout": [("dimData", "uint8", "a byte of the dims of the scene")],
    },
    "kRpgCommonDscDimData2": {
        "kind": "records",
        "doc": "The second data of the dims of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":82",
        "count": 648,
        "layout": [("dimData", "uint8", "a byte of the dims of the scene")],
    },
    "kRpgCommonDscDimMap": {
        "kind": "records",
        "doc": "The map of the dims of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":86",
        "count": 18,
        "layout": [("dim", "uint8", "the dim of the piece of the scene")],
    },
    "kRpgCommonDscDoorScaleOffs": {
        "kind": "records",
        "doc": "The offsets of the scaling of the doors of the dungeon of the RPG games.",
        "source": PORT_RPG + ":83",
        "count": 23,
        "layout": [("offset", "uint8", "the offset of the scaling of the door")],
    },
    "kRpgCommonDscBlockMap": {
        "kind": "records",
        "doc": "The map of the blocks of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":84",
        "count": 12,
        "layout": [("block", "uint8", "the block of the piece of the scene")],
    },
    "kRpgCommonDscBlockIndex": {
        "kind": "records",
        "doc": "The index of the blocks of the scenes of the dungeon of the RPG games.",
        "source": PORT_RPG + ":85",
        "count": 72,
        "layout": [("blockIndex", "int8", "the index of the block")],
    },
    "kRpgCommonDscDoorShapeIndex": {
        "kind": "records",
        "doc": "The index of the shapes of the doors of the dungeon of the RPG games.",
        "source": PORT_RPG + ":87",
        "count": 23,
        "layout": [("shapeIndex", "uint8", "the shape of the door")],
    },
    "kRpgCommonDscDoorY2": {
        "kind": "records",
        "doc": "The y of the doors of the dungeon of the RPG games.",
        "source": PORT_RPG + ":88",
        "count": 128,
        "layout": [("y", "uint8", "the y of the door")],
    },
    "kRpgCommonDscDoorFrameY1": {
        "kind": "records",
        "doc": "The first y of the frames of the doors of the dungeon of the RPG games.",
        "source": PORT_RPG + ":89",
        "count": 4,
        "layout": [("y", "uint8", "the y of the frame of the door")],
    },
    "kRpgCommonDscDoorFrameY2": {
        "kind": "records",
        "doc": "The second y of the frames of the doors of the dungeon of the RPG games.",
        "source": PORT_RPG + ":90",
        "count": 4,
        "layout": [("y", "uint8", "the y of the frame of the door")],
    },
    # ---- the history of the game ----
    "kLoLHistory": {
        "kind": "raw",
        "doc": "The history of the game: the text of the chapters that the "
               "game tells between the chapters.",
        "source": "upstream:engines/kyra/sequence/sequences_lol.cpp:805",
        "note": "the engine reads the bytes of the table as the text of the "
                "history; the layout of the table is not established "
                "(upstream: engines/kyra/sequence/sequences_lol.cpp:805; "
                "port: lolcore/game/sequence/sequences_lol.cpp:823)",
    },
    "k2FontData": {
        "kind": "raw",
        "doc": "The font of the engine.",
        "source": "upstream:engines/kyra/resource/staticres.cpp",
        "note": "the layout of the font is not established here",
    },
}

# The size of one field, in bytes.
FIELD_SIZES = {
    "uint8": 1, "int8": 1,
    "uint16": 2, "int16": 2,
    "uint32": 4, "int32": 4,
}


def die(message):
    sys.stderr.write("make_kyra_json: %s\n" % message)
    sys.exit(1)


def read_archive(data):
    """Read the archive of the engine into {name: (offset, size)}.

    The archive starts with the offset of the data of the first member.  The
    members themselves are listed as a name, a NUL terminated string, and the
    offset where the data of the member ends.  The data of all the members
    follow each other at the end of the file.
    """
    filesize = len(data)
    if filesize < 4:
        die("the file is too short to be an archive")
    start = int.from_bytes(data[0:4], "little")
    if start > filesize:
        die("the first offset of the archive is beyond the end of the file")
    first_offset = start
    members = {}
    pos = 4
    while pos < filesize:
        end = data.find(b"\x00", pos)
        if end < 0:
            die("the name of a member is not terminated")
        name = data[pos:end].decode("ascii", "replace")
        pos = end + 1
        if not name:
            break
        if pos + 4 > filesize:
            die("the member table of the archive is truncated")
        end_offset = int.from_bytes(data[pos:pos + 4], "little")
        pos += 4
        if not end_offset or pos == first_offset:
            end_offset = filesize
        if end_offset < start or end_offset > filesize:
            die("the member %s has the broken end offset %d" % (name, end_offset))
        members[name.upper()] = (start, end_offset - start)
        if end_offset == filesize:
            break
        start = end_offset
    if not members:
        die("the archive has no members")
    return members


def member_bytes(data, members, name):
    key = name.upper()
    if key not in members:
        die("the member %s is not in the archive" % name)
    offset, size = members[key]
    return data[offset:offset + size]


def parse_index(raw):
    """Return the list of the build descriptors of the INDEX member."""
    if len(raw) < 8:
        die("the INDEX member is too short")
    version = int.from_bytes(raw[0:4], "big")
    builds = int.from_bytes(raw[4:8], "big")
    if version != 123:
        die("the version of the INDEX member is %d, 123 expected" % version)
    if builds * 2 + 8 != len(raw):
        die("the INDEX member does not hold %d builds" % builds)
    return [
        int.from_bytes(raw[8 + 2 * i:10 + 2 * i], "big")
        for i in range(builds)
    ]


def parse_id_map(raw):
    """Return [(id, type, file name)] of the id map of a build."""
    if len(raw) < 2:
        die("the id map is too short")
    count = int.from_bytes(raw[0:2], "big")
    records = []
    pos = 2
    for _ in range(count):
        if pos + 7 > len(raw):
            die("the id map is truncated")
        ident = int.from_bytes(raw[pos:pos + 2], "big")
        kind = raw[pos + 2]
        filename = int.from_bytes(raw[pos + 3:pos + 7], "big")
        records.append((ident, kind, filename))
        pos += 7
    return records


def build_map_name(descriptor):
    """The name of the member with the id map of a build."""
    return "0%01X%01X%01X000%01X" % (
        (descriptor >> 12) & 0xF, (descriptor >> 8) & 0xF,
        (descriptor >> 4) & 0xF, descriptor & 0xF)


def build_maps(members, build_id):
    """The names of the id maps to read: the build of the port comes first.

    The build of the port comes first: a table that it has is taken from it.
    The other builds of the same game (the same platform and the same
    language) are the fallback: a table that the build of the port does not
    have is taken from them.
    """
    game = (build_id >> 12) & 0xF
    platform = (build_id >> 8) & 0xF
    language = build_id & 0xF

    maps = []
    for special in LOL_FALLBACK_SPECIALS:
        descriptor = (game << 12) | (platform << 8) | (special << 4) | language
        name = build_map_name(descriptor)
        if descriptor != build_id and name in members:
            maps.append(name)

    maps.insert(0, build_map_name(build_id))
    return maps


def parse_enum(path, defines):
    """Return {id: name} of the KyraResources enum of the engine.

    The value of an id is its place in the enum, plus one.  The enum holds
    preprocessor branches, so the defines of the build matter: they decide
    which entries are in the enum and therefore which ids the engine uses.
    """
    with open(path, "r", encoding="utf-8", errors="replace") as handle:
        text = handle.read()
    match = re.search(r"enum\s+KyraResources\s*\{(.*?)\n\}", text, re.S)
    if not match:
        die("the enum KyraResources is not in %s" % path)
    names = {}
    ident = 0
    stack = []
    for raw_line in match.group(1).splitlines():
        line = raw_line.split("//", 1)[0].strip()
        if not line:
            continue
        if line.startswith("#"):
            if line.startswith("#if"):
                stack.append(eval_condition(line, defines))
            elif line.startswith("#else"):
                if not stack:
                    die("an #else without an #if in the enum")
                stack[-1] = not stack[-1]
            elif line.startswith("#endif"):
                if not stack:
                    die("an #endif without an #if in the enum")
                stack.pop()
            else:
                die("unexpected directive in the enum: %s" % line)
            continue
        if not all(stack):
            continue
        token = line.split(",")[0].strip()
        if not token:
            continue
        if "=" in token:
            name, _, value = token.partition("=")
            name = name.strip()
            try:
                ident = int(value.strip(), 0)
            except ValueError:
                die("cannot read the value of %s" % token)
        else:
            name = token
            ident += 1
        if name == "kLoadAll":
            ident = 0
            continue
        if not re.match(r"^k[A-Za-z0-9_]+$", name):
            die("unexpected entry of the enum: %s" % name)
        names[ident] = name
    if not names:
        die("the enum KyraResources is empty")
    return names


def eval_condition(directive, defines):
    """Evaluate a #if line of the enum: defined(X), defined(X) || defined(Y)."""
    body = directive[2:].strip()
    if body.startswith("(") and body.endswith(")"):
        body = body[1:-1].strip()
    for alternative in body.split("||"):
        alternative = alternative.strip()
        negate = False
        if alternative.startswith("!"):
            negate = True
            alternative = alternative[1:].strip()
        if alternative.startswith("defined"):
            name = alternative[len("defined"):].strip().strip("()").strip()
            value = name in defines
        else:
            value = alternative in defines
        if negate:
            value = not value
        if value:
            return True
    return False


def scan_usage(source_dir):
    """Return {name: [files]} of the tables the port asks for."""
    usage = {}
    pattern = re.compile(
        r"\b(?:load(?:RawData|RawDataBe16|RawDataBe32|Strings|Data|CharData|"
        r"SpellData|CompassData|FlyingObjectData|ButtonDefs|ShapeTable|"
        r"AmigaSfxTable)|"
        r"tableRecordCount|tableRecord)\s*\(\s*(k[A-Za-z0-9_]+)")
    for root, _dirs, files in os.walk(source_dir):
        for name in files:
            if not name.endswith((".cpp", ".h")):
                continue
            path = os.path.join(root, name)
            try:
                with open(path, "r", encoding="utf-8", errors="replace") as handle:
                    text = handle.read()
            except OSError:
                continue
            for match in pattern.finditer(text):
                table = match.group(1)
                usage.setdefault(table, set()).add(os.path.relpath(path, source_dir))
    return {name: sorted(files) for name, files in usage.items()}


def parse_strings(raw):
    """Read a string list: uint32be count, then the strings."""
    count = int.from_bytes(raw[0:4], "big")
    strings = []
    pos = 4
    for _ in range(count):
        end = raw.find(b"\x00", pos)
        if end < 0:
            die("a string of the list is not terminated")
        strings.append(raw[pos:end].decode("latin-1"))
        pos = end + 1
    return strings


def field_size(spec):
    """The size of one field, in bytes."""
    match = re.match(r"^(uint8|int8|uint16|int16|uint32|int32)(\[(\d+)\])?$", spec)
    if not match:
        die("unknown type of a field: %s" % spec)
    size = FIELD_SIZES[match.group(1)]
    if match.group(3):
        size *= int(match.group(3))
    return size


def read_field(raw, pos, spec, endian):
    """Read one field out of the bytes, and return (value, the next position)."""
    match = re.match(r"^(uint8|int8|uint16|int16|uint32|int32)(?:\[(\d+)\])?$", spec)
    if not match:
        die("unknown type of a field: %s" % spec)
    kind = match.group(1)
    count = int(match.group(2)) if match.group(2) else 1
    size = FIELD_SIZES[kind]
    if kind in ("uint8", "int8"):
        values = list(raw[pos:pos + count])
    else:
        order = "little" if endian == LE else "big"
        values = [
            int.from_bytes(raw[pos + i * size:pos + (i + 1) * size], order)
            for i in range(count)
        ]
    if kind.startswith("u") and size > 1:
        values = [v & ((1 << (8 * size)) - 1) for v in values]
    elif kind.startswith("i") and size > 1:
        sign = 1 << (8 * size - 1)
        values = [v - (1 << (8 * size)) if v & sign else v for v in values]
    elif kind == "int8":
        values = [v - 256 if v & 0x80 else v for v in values]
    return (values[0] if count == 1 and not match.group(2) else values), pos + size * count


def write_field(values, spec, endian):
    """Write one field back into bytes."""
    match = re.match(r"^(uint8|int8|uint16|int16|uint32|int32)(?:\[(\d+)\])?$", spec)
    if not match:
        die("unknown type of a field: %s" % spec)
    kind = match.group(1)
    size = FIELD_SIZES[kind]
    order = "little" if endian == LE else "big"
    if not match.group(2):
        values = [values]
    out = bytearray()
    for value in values:
        out += (value & ((1 << (8 * size)) - 1)).to_bytes(size, order)
    return bytes(out)


def read_char(raw, pos, length):
    """Read a string of a fixed length, without the zeros."""
    chunk = raw[pos:pos + length]
    return chunk.split(b"\x00", 1)[0].decode("latin-1"), pos + length


def write_char(text, length):
    """Write a string of a fixed length, with the zeros."""
    data = text.encode("latin-1")
    if len(data) > length:
        die("the string %r does not fit into %d bytes" % (text, length))
    return data + b"\x00" * (length - len(data))


def build_table(name, raw, schema, endian):
    """Build the description of one table out of its bytes."""
    entry = {
        "doc": schema["doc"],
        "bytes": len(raw),
        "source": schema.get("source", ""),
    }
    if schema.get("note"):
        entry["note"] = schema["note"]
    kind = schema["kind"]
    if kind == "strings":
        entry["type"] = "strings"
        entry["strings"] = parse_strings(raw)
        return entry

    entry["type"] = schema.get("type", "raw")
    if kind == "raw":
        entry["raw"] = {
            "note": schema.get("note", "the layout of the table is not established"),
            "data": list(raw),
        }
        return entry

    layout = schema["layout"]
    count = schema.get("count")
    fields = []
    for item in layout:
        # a field may carry its own source: the proof of where its bytes are
        # read is not always the source of the table
        name_, spec, doc = item[0], item[1], item[2]
        own = item[3] if len(item) > 3 else ""
        fields.append({
            "name": name_,
            "type": spec,
            "doc": doc,
            "source": own or schema.get("source", ""),
        })
    entry["fields"] = fields

    record_size = 0
    for item in layout:
        spec = item[1]
        if spec.startswith("char["):
            record_size += int(spec[5:-1])
        else:
            record_size += field_size(spec)

    if count is None:
        count = len(raw) // record_size if record_size else 0
    if record_size * count != len(raw):
        # The build holds the table in another shape (the legend of the map is
        # five bytes per record in the Amiga-like builds).  The structure of
        # this build is not established here, so the table stays raw and the
        # note says so: a wrong meaning is worse than a missing one.
        entry.pop("fields", None)
        entry["note"] = ("the layout of this table in this build is not established "
                         "(%d bytes, %d records of %d bytes do not fit); the table stays raw"
                         % (len(raw), count, record_size))
        entry["raw"] = {
            "note": entry["note"],
            "data": list(raw),
        }
        return entry
    records = []
    pos = 0
    for _ in range(count):
        record = {}
        for item in layout:
            name_, spec, doc = item[0], item[1], item[2]
            if spec.startswith("char["):
                value, pos = read_char(raw, pos, int(spec[5:-1]))
            else:
                value, pos = read_field(raw, pos, spec, endian)
            record[name_] = value
        records.append(record)
    entry["records"] = records
    return entry


def table_bytes(entry):
    """Assemble the bytes of a table back out of its description."""
    if "strings" in entry:
        out = bytearray((len(entry["strings"])).to_bytes(4, "big"))
        for text in entry["strings"]:
            out += text.encode("latin-1") + b"\x00"
        return bytes(out)
    if "raw" in entry:
        return bytes(entry["raw"]["data"])
    out = bytearray()
    endian = BE if entry.get("endian") == "big" else LE
    for record in entry["records"]:
        for field in entry["fields"]:
            value = record[field["name"]]
            spec = field["type"]
            if spec.startswith("char["):
                out += write_char(value, int(spec[5:-1]))
            else:
                out += write_field(value, spec, endian)
    return bytes(out)


def split_names(text):
    """The names of one cell of the specification: "a, b" is two names."""
    if not text:
        return []
    return [part.strip() for part in text.split(",") if part.strip()]


def apply_names(schema, names):
    """Apply the names of the specification to the schema of the tables.

    The specification of the names (the file of the names) gives, for every
    table, the new name of a field, its description and the proof of where its
    bytes are read.  The bytes of the table do not change: only the words
    that describe them do.
    """
    if not names:
        return schema
    out = {}
    for table, entry in schema.items():
        entry = dict(entry)
        spec = names.get(table)
        if spec:
            whole = spec.get("__table__")
            if whole:
                if whole.get("doc"):
                    entry["doc"] = whole["doc"]
                if whole.get("source"):
                    entry["source"] = whole["source"]
                if whole.get("note"):
                    entry["note"] = whole["note"]
            # a row of the specification may name several values of one field
            # (the file of the tables held them together).  The names are the
            # parts, so the field of the file has to be split before the names
            # can be applied.
            by_name = {}
            for field_, over in spec.items():
                if field_ == "__table__":
                    continue
                for part in split_names(over.get("name")):
                    by_name.setdefault(part, over)
            layout = []
            for item in entry.get("layout", []):
                name_, typ, doc = item[0], item[1], item[2]
                over = spec.get(name_) or by_name.get(name_)
                if over:
                    parts = split_names(over.get("name"))
                    if parts:
                        if name_ in parts:
                            new_name = name_
                        elif len(parts) == 1:
                            new_name = parts[0]
                        else:
                            die("the field %s of the table %s holds several "
                                "values (%s): split it in the schema of the "
                                "generator before the names are applied"
                                % (name_, table, ", ".join(parts)))
                    else:
                        new_name = name_
                    new_doc = over.get("doc") or doc
                    own = over.get("source") or ""
                    layout.append((new_name, typ, new_doc, own))
                else:
                    # A field of the layout that the specification of the
                    # names does not mention any more keeps its old name
                    # silently -- and then the file of the tables carries a
                    # name that nobody wrote down.  That is refused here.
                    die("the field %s of the table %s is not in the "
                        "specification of the names any more" % (name_, table))
            if layout:
                entry["layout"] = layout
            if spec.get("doc"):
                entry["doc"] = spec["doc"]
            if spec.get("source"):
                entry["source"] = spec["source"]
            if spec.get("note"):
                entry["note"] = spec["note"]
        out[table] = entry
    return out


def load_names(path):
    """Read the file of the names: {table: {field: {name, doc, source}}}."""
    if not path:
        return {}
    if not os.path.exists(path):
        die("the file of the names %s does not exist" % path)
    with open(path, "r", encoding="utf-8") as handle:
        data = json.load(handle)
    if not isinstance(data, dict):
        die("the file of the names %s is not a table of tables" % path)
    return data


def build(dat_path, header_path, source_dir, build_id, defines, field_names=None):
    with open(dat_path, "rb") as handle:
        data = handle.read()
    members = read_archive(data)

    builds = parse_index(member_bytes(data, members, "INDEX"))
    if build_id not in builds:
        die("the build %04X is not in the INDEX member" % build_id)
    maps = build_maps(members, build_id)
    names = parse_enum(header_path, defines)
    usage = scan_usage(source_dir)
    schema_all = apply_names(SCHEMA, field_names)

    tables = {}
    raw_tables = {}
    taken = set()
    table_builds = {}
    total = 0
    for map_name in maps:
        records = parse_id_map(member_bytes(data, members, map_name))
        for ident, kind, filename in records:
            # the build of the port comes first: a table that it has is
            # taken from it, and only a table that it does not have comes
            # from another build of the same game
            if ident in taken or ident not in names:
                continue
            name = names[ident]
            raw = member_bytes(data, members, "%08X" % filename)
            type_name = RES_TYPES.get(kind)
            if type_name is None:
                die("the table %s has the unknown type %d" % (name, kind))
            schema = schema_all.get(name)
            if schema is None:
                schema = {"kind": "raw", "doc": "a table of the engine",
                          "note": "the layout of the table is not established yet",
                          "source": ""}
            entry = build_table(name, raw, schema, schema.get("endian", LE))
            entry["id"] = ident
            raw_tables[name] = raw
            entry["type"] = type_name
            if schema.get("endian") == BE:
                entry["endian"] = "big"
            entry["used_by"] = usage.get(name, [])
            # the build the table comes from: the file of the tables says it,
            # so that a reader knows where to look for the bytes
            entry["build"] = map_name
            taken.add(ident)
            table_builds[name] = map_name
            tables[name] = entry
            total += len(raw)

    used_builds = []
    for map_name in maps:
        if map_name in table_builds.values() and map_name not in used_builds:
            used_builds.append(map_name)

    # A table that the game reads as a list of words has to have its
    # records: a table without them comes back empty, and the game reads
    # nothing out of it.  A table whose layout is not established stays raw,
    # and a raw table of this type is a table the game cannot read.
    for name, entry in tables.items():
        if entry["type"] in ("raw_be16", "raw_be32") and not entry.get("records"):
            die("the table %s is of the type %s and its layout is not "
                "established: the game would read nothing out of it"
                % (name, entry["type"]))

    return {
        "format": "lol-kyra-static",
        "version": 2,
        "source": {
            "file": "KYRA.DAT",
            "md5": hashlib.md5(data).hexdigest(),
            "build": build_map_name(build_id),
            "builds": used_builds,
            "descriptor": "%04X" % build_id,
            "tables": len(tables),
            "bytes": total,
        },
        "tables": tables,
    }, raw_tables, {"usage": usage, "builds": table_builds}


def check_round_trip(document, raw_tables):
    """Assemble every table back and compare it with the bytes of the archive.

    The bytes of the archive are the truth: a table that does not come back
    to the same bytes means that the description of the table is wrong.
    """
    for name, entry in document["tables"].items():
        rebuilt = table_bytes(entry)
        if rebuilt != raw_tables[name]:
            die("the table %s does not come back to its bytes (%d != %d)"
                % (name, len(rebuilt), len(raw_tables[name])))
    return len(document["tables"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dat", default="port/data/kyra.dat",
                        help="the KYRA.DAT of the port (default: %(default)s)")
    parser.add_argument("--header", default="lolcore/game/resource/resource.h",
                        help="the header with the enum KyraResources")
    parser.add_argument("--source", default="lolcore/game",
                        help="the source of the port, to find the used tables")
    parser.add_argument("--out", default="lolcore/data/kyra/static-data.json",
                        help="the JSON to write")
    parser.add_argument("--sums", default="",
                        help="the file of the checksums of the tables "
                             "(default: the name of the JSON with .sha256)")
    parser.add_argument("--check", action="store_true",
                        help="do not write, only compare with the existing file")
    parser.add_argument("--build", default="%04X" % LOL_BUILD,
                        help="the build descriptor of the archive")
    parser.add_argument("--define", action="append", default=[],
                        help="a define of the build, e.g. ENABLE_LOL")
    parser.add_argument("--names", default="",
                        help="the file of the names of the fields: the new name, "
                             "the description and the proof of every field "
                             "(default: the names are the ones of the schema)")
    args = parser.parse_args()

    if not os.path.exists(args.dat):
        die("the file %s does not exist" % args.dat)
    defines = set(args.define)
    if not defines:
        defines.add("ENABLE_LOL")
    field_names = load_names(args.names)
    document, raw_tables, info = build(args.dat, args.header, args.source,
                                       int(args.build, 16), defines, field_names)
    checked = check_round_trip(document, raw_tables)
    text = json.dumps(document, indent=1, sort_keys=True, ensure_ascii=False)

    sums_path = args.sums or (os.path.splitext(args.out)[0] + ".sha256")
    sums = []
    for name in sorted(document["tables"]):
        digest = hashlib.sha256(table_bytes(document["tables"][name])).hexdigest()
        sums.append("%s  %s\n" % (digest, name))
    sums_text = "".join(sums)

    used = sum(1 for t in document["tables"].values() if t["used_by"])
    named = sum(1 for t in document["tables"].values() if t.get("fields") or t.get("strings"))
    sys.stderr.write(
        "make_kyra_json: %d tables, %d bytes, %d of them are asked for by the port, "
        "%d of them have their fields named, %d of them come back to their bytes\n"
        % (len(document["tables"]), document["source"]["bytes"], used, named, checked))
    sys.stderr.write("make_kyra_json: the build of the file is %s\n"
                     % document["source"]["build"])

    other = [(name, build) for name, build in sorted(info["builds"].items())
             if build != document["source"]["build"]]
    if other:
        sys.stderr.write("make_kyra_json: %d tables of another build of the game: %s\n"
                         % (len(other), ", ".join("%s (%s)" % (n, b) for n, b in other)))

    missing = [name for name in sorted(info["usage"]) if name not in document["tables"]]
    if missing:
        sys.stderr.write("make_kyra_json: the tables the port asks for that are in no "
                         "build of the game: %s\n" % ", ".join(missing))

    if args.check:
        if not os.path.exists(args.out):
            die("the file %s does not exist" % args.out)
        with open(args.out, "r", encoding="utf-8") as handle:
            current = handle.read()
        if current != text + "\n":
            die("the file %s differs from the archive" % args.out)
        if os.path.exists(sums_path):
            with open(sums_path, "r", encoding="utf-8") as handle:
                if handle.read() != sums_text:
                    die("the checksums %s differ from the tables" % sums_path)
        sys.stderr.write("make_kyra_json: the file %s is up to date\n" % args.out)
        return

    directory = os.path.dirname(args.out)
    if directory:
        os.makedirs(directory, exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as handle:
        handle.write(text)
        handle.write("\n")
    with open(sums_path, "w", encoding="utf-8") as handle:
        handle.write(sums_text)
    sys.stderr.write("make_kyra_json: wrote %s (%d bytes) and %s\n"
                     % (args.out, len(text) + 1, sums_path))


if __name__ == "__main__":
    main()
