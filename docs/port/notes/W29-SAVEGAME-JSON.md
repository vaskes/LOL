# W29 — THE SAVEGAME OF THE PORT IS A JSON DOCUMENT

The savegame of the port was a binary file: the format of the engine of
ScummVM, written by `saveGameStateIntern` and read by the binary reader of
the engine.  The game of 1994 had a format of its own (the legacy WWSV and
the saves of DOS, `_SAVEnnn.DAT`), and the reader of the port still reads
them.  The format of the port is now a **JSON document**, and the names of
its fields are the names of the reverse engineering of the game: the
repository `KForestland/lands-of-lore-1-re` (`docs/savegame_format.md`,
the tool `tools/save_reader.py` with its `--json`).

The names of the files of the savegames do not change: the savegame of the
slot 990 is still the file `lol.990`, and the slots of the menu of the
savegame of 1994 are still the slots of the engine.  Only the content of the
file is a JSON document now.

## THE FILES OF THE WAVE

| the file | what it is |
|---|---|
| `lolcore/game/gui/saveload_lol_json.cpp` | the writer and the reader of the savegame of the port, and the instrument of the round trip |
| `lolcore/game/gui/saveload_lol.cpp` | the dispatcher: the savegame of the port is a JSON document, the savegame of 1994 is still read as it is |
| `lolcore/game/gui/saveload.cpp` | the header: the first byte of the file says that the file is a JSON document |
| `lolcore/game/engine/lol.cpp` | the instrument of the round trip runs in `updateInput()`: the engine asks the host for the events of the player on every turn of the game |
| `host/linux/lol_host_linux.cpp` | the counter of the iterations of the run and the option `--save-roundtrip=N` |
| `docs/port/acceptance/check_savegame_json.py` | the arbiter of the wave: the schema of the document and the fixed point of the round trip |

The fields of the document are the fields of the savegame of 1994:

| the part of the document | the fields |
|---|---|
| the party | `flags`, `name`, `race_class_sex`, `id`, `face`, `temp_face`, `scream_sound`, `item_might`, `protection_against`, `item_protection`, `hp`, `hp_max`, `mp`, `mp_max`, `field_41`, `damage_suffered`, `weapon_hit`, `total_might_mod`, `total_protection_mod`, `might_mod`, `protection_mod`, `next_anim_update`, `items`, `skill_levels`, `skill_modifiers`, `experience`, `update_events`, `update_delays` |
| the state | `block`, `x`, `y`, `update_flags`, `script_direction`, `selected_spell`, `scene_default_update`, `compass_broken`, `drain_magic`, `facing`, `compass_direction`, `selected_character`, `level`, `inventory`, `inventory_scroll`, `hand_item`, `last_mouse_region`, `flags_set`, `script_globals`, `brightness`, `lamp_oil`, `lamp_effect`, `money`, `secondary_globals`, `spells_available`, `level_mask` |
| the items | `handle`, `next_assigned`, `next_draw`, `flying_height`, `block`, `x`, `y`, `level`, `property`, `shape_and_flags` |
| the levels | `difficulty`, `changed_walls`, `block_flags`, `monsters`, `flying_objects` |
| the monsters | `next_assigned`, `next_draw`, `flying_height`, `block`, `x`, `y`, `shift_step`, `dest_x`, `dest_y`, `dest_direction`, `hit_offset_x`, `hit_offset_y`, `subframe`, `mode`, `fight_tick`, `id`, `direction`, `facing`, `flags`, `damage_received`, `hp`, `speed_tick`, `type`, `ranged_attacks`, `ranged_weapon`, `ranged_tick`, `assigned_item`, `equipment_shapes` |
| the flying objects | `enabled`, `type`, `attacker`, `item`, `x`, `y`, `flying_height`, `direction`, `distance`, `field_D`, `c`, `flags`, `wall_flags` |

The two big buffers of a level are written as the hex of their bytes: the
deltas of the walls of the level (`changed_walls`, 4096 bytes) and the flags
of the blocks of the level (`block_flags`, 1024 bytes).  The flags of the
game are written as the list of the flags that are set (`flags_set`), and
the number of a flag is its byte times eight plus its bit, as the reverse
engineering writes it.

## THE INSTRUMENT

The option `--save-roundtrip=N` tells the game to write the savegame, to
read it back, to write it again, to read it back again and to write it a
third time: the slots 990, 991 and 992.  The instrument runs in the field of
the game, `N` iterations after the field has begun (the counter of the
iterations of the host is the timeline of a script of input, and it stands
still while the game waits for the player).

    lolcore --path=/opt/lol --lang=en --virtual-clock \
      --input=docs/port/playthrough/level1_click.txt --saves=/tmp/w29/saves \
      --save-roundtrip=1000 --quit-iterations=200000 --trace-input
    python3 docs/port/acceptance/check_savegame_json.py /tmp/w29/saves --control

The instrument of the wave wrote its three savegames at the iteration 25821
of the run (1000 iterations of the playfield, the field began at the
iteration 24821):

    lolcore: the instrument of the savegame: 1000 iterations of the playfield
    Saved game 'roundtrip 1.'
    Saved game 'roundtrip 2.'
    Saved game 'roundtrip 3.'
    lolcore: savegame roundtrip: three savegames written

## THE RESULTS

    === the savegames of the round trip ===
      the slot 990 : the document is 38490 bytes, the format is lol-savegame
      the slot 991 : the document is 38490 bytes, the format is lol-savegame
      the slot 992 : the document is 38490 bytes, the format is lol-savegame
    === the schema ===
      the fields of the document, the state, the characters, the items,
      the levels, the monsters and the flying objects are all there
    === the state of the game ===
      the level 1, the party Conrad with 23 of 23 hit points, 41 credits
    === the round trip ===
      the first and the second document : 1 difference(s), 1 of them the flags of the pending update
        /state/update_flags: 3 and 0
      the second and the third document : 0 difference(s)
    === the control ===
      a difference made on purpose in /state/money : the script finds 1 difference(s)
        /state/money: 41 and 42
      a difference made on purpose in /state/update_flags : the script finds 1 difference(s)
        /state/update_flags: 0 and 1
      a broken document : the script refuses it (the file is not a JSON document: ...)
      the control is green

    OK: the savegame is a JSON document, and it is a fixed point of the round trip

The document is a real state of a played game: the party of Conrad on the
map of the first level (the block 557, the place 3456/4480), 23 of 23 hit
points, 10 magic points, 41 credits, the three things in the bag of the
party, ten items in play in the world, the level 1 with its 30 monsters and
its 8 flying objects, and the flags of the game (587) that are set.

**The criterion of the wave**: the second and the third documents are the
same.  The savegame is a fixed point of the round trip: the game can be
saved, loaded and saved again, and the state of the game does not drift.
The difference of the first round trip is the flags of the pending update
(`/state/update_flags`): the engine takes them back right after a load
that restores them (`restoreAfterSceneWindowDialogue` of the engine clears
them), and the binary savegame of the engine of ScummVM behaves the same.
The exception is named in the arbiter, and the control of the arbiter holds
the named exception itself: a difference made on purpose in that field is
found.

## THE DEFECT THAT THE INSTRUMENT FOUND

The first run of the instrument did not pass, and the arbiter said why:

    the first and the second document : 7 difference(s)
      /state/spells_available/1: -1 and 0
      /state/spells_available/2: -1 and 0
      ...

The reader of the port cleared the array of the spells that are available
*after* it had read it.  The savegame of 1994 holds seven of the eight
spells of the array, and the reader of the binary savegame of the engine of
ScummVM leaves the eighth alone; the reader of the port did the same, and
the seventh spell of the party was lost on every load.  The reader was fixed
and the round trip is whole now.

## THE GATES

The seven gates of the wave W25 were run on the build of this wave
(`build102`): the gate script is the one of the wave W25 with the build of
this wave.  All of them are green.

    === 1 the cleanliness of the original
    the criterion of the wave W24: ok
    === 2 the gate of the pixels and the corpus
    === the corpus of 18.11
      chargen     the corpus chargen.bmp: 0 different pixels (the same bytes)
      base25000   the corpus base25000.bmp: 0 different pixels (the same bytes)
      keep        the corpus keep.bmp: 0 different pixels (the same bytes)
    PROBLEMS: 0
    ALL PASSED
    === 3 the gate of the runtime of the scripts
    the check of the runtime of the scripts: ok
    === 4 the determinism of the mixer
    the check of the determinism of the mixer: ok
    === 5 the reads of the DIP and of the filedata
    the criterion of the wave W21: ok
    the criterion of the wave W22: ok
    === 6 the assets of the port
    the criterion of the wave W23: ok
    === 7 the members of the talk files
    OK: every member of every talk file carries the bytes of the upstream engine

The corpus of the gate of the pixels is the corpus of the 18.11 and it is
the same bytes: the change of the savegame does not move a picture of the
game.

## WHAT IS NOT DONE

* The window of the load and of the save is still broken (the todo W10.10):
  the player cannot load a savegame from the menu of the game yet.  The
  reading of the savegames of 1994 (`game/save/_save000.dat`, the legacy
  WWSV and the saves of DOS) is therefore not measured by this wave; the
  binary reader of the engine is untouched by it.
* The autosave of the port (the todo W10.10) writes through the same writer,
  so it writes a JSON document too; it is off by default and this wave does
  not measure it.
