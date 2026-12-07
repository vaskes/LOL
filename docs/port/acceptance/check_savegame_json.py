#!/usr/bin/env python3
"""The savegame of the port is a JSON document: is it whole, and is it a
fixed point of the round trip?

The instrument of the wave W29 writes the savegame, reads it back, writes it
again, reads it back again and writes it a third time: the slots 990, 991 and
992 of the port.  The second document is the state that was read out of the
first one, the third document is the state that was read out of the second
one.  If the read and the write are exact, the second and the third
documents are the same: the savegame is a fixed point of the round trip.

The script checks:

  * the three files are JSON documents of the format of the port;
  * the fields of the documents are the fields of the savegame of the game
    of 1994, with the names the reverse engineering gives them (the notes of
    the wave W29 list them);
  * the state in the documents is the state of a game that is played: the
    party is on the map of the first level and it has a name;
  * the second and the third documents are the same.  This is the criterion
    of the wave: the savegame is a fixed point of the round trip.
  * the first and the second documents are the same, with one exception that
    is named and explained: the flags of the pending update.  The engine
    takes them back right after a load that restores them (the function
    `restoreAfterSceneWindowDialogue` of the engine clears them), and the
    binary savegame of the engine of ScummVM has the same behaviour.  Every
    other difference is a defect.

The fields of the moment of the save are left out of the comparison: the time
of the save and the time of the play belong to the run, and the description
of the document is the name of the round.

The control of the script: a difference that is made on purpose must be
found, and a broken document must be refused.  A detector that cannot find a
difference it was given cannot say anything about the difference it did not
find.  The mode `--control` makes the difference on purpose and holds the
script against it: once on a field of the state and once on the field of the
exception, so that the exception does not make the detector blind.

The usage:
    check_savegame_json.py <the directory of the savegames> [--control]
"""
import json
import os
import sys
import tempfile

FORMAT = "lol-savegame"
VERSION = 1

# The keys of the document itself.
DOCUMENT_KEYS = ["format", "version", "description", "saved_at", "play_seconds",
                 "characters", "state", "items", "levels"]

# The fields of the moment of the save: the time of the run and the name of
# the round, not the state of the game.
MOMENT_KEYS = ("saved_at", "play_seconds", "description")

# The one difference of the first round trip that the engine makes on
# purpose: the flags of the pending update are taken back by the engine right
# after a load that restores them.
EXCEPTED = ("/state/update_flags",)

STATE_KEYS = ["block", "x", "y", "update_flags", "script_direction",
              "selected_spell", "scene_default_update", "compass_broken",
              "drain_magic", "facing", "compass_direction",
              "selected_character", "level", "inventory", "inventory_scroll",
              "hand_item", "last_mouse_region", "flags_set", "script_globals",
              "brightness", "lamp_oil", "lamp_effect", "money",
              "secondary_globals", "spells_available", "level_mask"]

CHARACTER_KEYS = ["flags", "name", "race_class_sex", "id", "face", "temp_face",
                  "scream_sound", "item_might", "protection_against",
                  "item_protection", "hp", "hp_max", "mp", "mp_max", "field_41",
                  "damage_suffered", "weapon_hit", "total_might_mod",
                  "total_protection_mod", "might_mod", "protection_mod",
                  "next_anim_update", "items", "skill_levels", "skill_modifiers",
                  "experience", "update_events", "update_delays"]

ITEM_KEYS = ["handle", "next_assigned", "next_draw", "flying_height", "block",
             "x", "y", "level", "property", "shape_and_flags"]

LEVEL_KEYS = ["difficulty", "changed_walls", "block_flags", "monsters",
              "flying_objects"]

# The walls of a level are 4096 bytes of the deltas of the walls of 1994,
# the flags of the blocks of a level are 1024 bytes.
WALL_BYTES = 4096
BLOCK_FLAG_BYTES = 1024

MONSTER_KEYS = ["next_assigned", "next_draw", "flying_height", "block", "x", "y",
                "shift_step", "dest_x", "dest_y", "dest_direction",
                "hit_offset_x", "hit_offset_y", "subframe", "mode", "fight_tick",
                "id", "direction", "facing", "flags", "damage_received", "hp",
                "speed_tick", "type", "ranged_attacks", "ranged_weapon",
                "ranged_tick", "assigned_item", "equipment_shapes"]

FLYING_KEYS = ["enabled", "type", "attacker", "item", "x", "y", "flying_height",
                "direction", "distance", "field_D", "c", "flags", "wall_flags"]


def read_document(path):
    """The document of a savegame, or the reason why it is not one."""
    if not os.path.exists(path):
        return None, "the file is not there: %s" % path
    try:
        with open(path, "r", encoding="utf-8") as handle:
            text = handle.read()
    except OSError as error:
        return None, "the file cannot be read: %s (%s)" % (path, error)
    if not text.startswith("{"):
        return None, "the file is not a JSON document: %s" % path
    try:
        document = json.loads(text)
    except ValueError as error:
        return None, "the file is not a JSON document: %s (%s)" % (path, error)
    if not isinstance(document, dict):
        return None, "the document is not an object: %s" % path
    return document, None


def missing_keys(where, keys, obj):
    """The fields of the list that the object does not have."""
    return ["%s: %s" % (where, key) for key in keys if key not in obj]


def strip_moments(document):
    """The document without the fields of the moment of the save."""
    return dict((key, value) for key, value in document.items()
                if key not in MOMENT_KEYS)


def difference(first, second, path=""):
    """The places where the two documents are not the same."""
    out = []
    if isinstance(first, dict) and isinstance(second, dict):
        for key in sorted(set(first) | set(second)):
            where = path + "/" + key
            if key not in first:
                out.append("%s is only in the second document" % where)
            elif key not in second:
                out.append("%s is only in the first document" % where)
            else:
                out.extend(difference(first[key], second[key], where))
    elif isinstance(first, list) and isinstance(second, list):
        if len(first) != len(second):
            out.append("%s has %d items, the other has %d" %
                       (path, len(first), len(second)))
        else:
            for index in range(len(first)):
                out.extend(difference(first[index], second[index],
                                      "%s/%d" % (path, index)))
    elif first != second:
        out.append("%s: %r and %r" % (path, first, second))
    return out


def path_of(line):
    """The place of a document that a line of the difference names."""
    return line.split(":")[0]


def check_schema(document):
    """The fields of the document against the fields of the savegame of 1994."""
    missing = missing_keys("the document", DOCUMENT_KEYS, document)
    if document.get("format") != FORMAT:
        missing.append("the document: the format is %r, not %r" %
                       (document.get("format"), FORMAT))
    if document.get("version") != VERSION:
        missing.append("the document: the version is %r, not %r" %
                       (document.get("version"), VERSION))

    state = document.get("state")
    if not isinstance(state, dict):
        missing.append("the document: there is no state")
    else:
        missing.extend(missing_keys("the state", STATE_KEYS, state))

    characters = document.get("characters")
    if not isinstance(characters, list) or not characters:
        missing.append("the document: there are no characters")
    else:
        for index, character in enumerate(characters):
            if not isinstance(character, dict):
                missing.append("the character %d: it is not an object" % index)
                continue
            missing.extend(missing_keys("the character %d" % index,
                                        CHARACTER_KEYS, character))

    items = document.get("items")
    if not isinstance(items, list):
        missing.append("the document: there are no items")
    else:
        for index, item in enumerate(items):
            if not isinstance(item, dict):
                missing.append("the item %d: it is not an object" % index)
                continue
            missing.extend(missing_keys("the item %d" % index, ITEM_KEYS, item))

    levels = document.get("levels")
    if not isinstance(levels, dict):
        missing.append("the document: there are no levels")
    else:
        for name, level in levels.items():
            if not name.isdigit():
                missing.append("the level %s: the name of the level is not a number" % name)
                continue
            if not isinstance(level, dict):
                missing.append("the level %s: it is not an object" % name)
                continue
            missing.extend(missing_keys("the level %s" % name, LEVEL_KEYS, level))
            walls = level.get("changed_walls")
            if not isinstance(walls, str) or len(walls) != WALL_BYTES * 2:
                missing.append("the level %s: the walls of the level are not %d bytes" %
                               (name, WALL_BYTES))
            flags = level.get("block_flags")
            if not isinstance(flags, str) or len(flags) != BLOCK_FLAG_BYTES * 2:
                missing.append("the level %s: the flags of the blocks are not %d bytes" %
                               (name, BLOCK_FLAG_BYTES))
            for number, monster in enumerate(level.get("monsters") or []):
                missing.extend(missing_keys(
                    "the monster %d of the level %s" % (number, name),
                    MONSTER_KEYS, monster))
            for number, obj in enumerate(level.get("flying_objects") or []):
                missing.extend(missing_keys(
                    "the flying object %d of the level %s" % (number, name),
                    FLYING_KEYS, obj))
    return missing


def check_play(document):
    """The state in the document is the state of a game that is played."""
    out = []
    state = document.get("state") or {}
    if state.get("level") != 1:
        out.append("the state: the level is %r, not 1" % state.get("level"))
    characters = document.get("characters") or []
    names = [c.get("name", "") for c in characters if isinstance(c, dict)]
    if not any(names):
        out.append("the characters: the party has no name")
    if not any((c.get("hp", 0) or 0) > 0 for c in characters
               if isinstance(c, dict)):
        out.append("the characters: nobody of the party is alive")
    return out


def control(documents):
    """A difference made on purpose must be found, a broken document refused."""
    print("=== the control ===")
    ok = True
    second, third = documents[1], documents[2]

    # Two probes: one on a plain field of the state and one on the field of
    # the exception, so that the exception does not make the detector blind.
    for group, name in [("state", "money"), ("state", "update_flags")]:
        broken = json.loads(json.dumps(third))
        value = broken[group].get(name)
        broken[group][name] = (value if isinstance(value, int) else 0) + 1
        found = difference(strip_moments(second), strip_moments(broken))
        print("  a difference made on purpose in /%s/%s : the script finds %d difference(s)" %
              (group, name, len(found)))
        for line in found[:5]:
            print("    %s" % line)
        if not found:
            print("  THE CONTROL IS RED: the script cannot find a difference it was given")
            ok = False

    handle, path = tempfile.mkstemp(prefix="w29-control-", suffix=".json")
    with os.fdopen(handle, "w", encoding="utf-8") as out:
        out.write('{"format": "lol-savegame", "state": {')
    _, error = read_document(path)
    os.unlink(path)
    if error is None:
        print("  THE CONTROL IS RED: the script accepts a broken document")
        ok = False
    else:
        print("  a broken document : the script refuses it (%s)" % error)

    if ok:
        print("  the control is green")
    return ok


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    wants_control = "--control" in sys.argv
    if not args:
        raise SystemExit(__doc__)

    directory = args[0]
    prefix = "lol"
    for arg in sys.argv[1:]:
        if arg.startswith("--prefix="):
            prefix = arg[len("--prefix="):]

    slots = [990, 991, 992]
    documents = []
    print("=== the savegames of the round trip ===")
    for slot in slots:
        path = os.path.join(directory, "%s.%03d" % (prefix, slot))
        document, error = read_document(path)
        if error:
            print("  the slot %d : %s" % (slot, error))
            print("\nFAIL: the savegame of the slot %d is not a document" % slot)
            return 1
        documents.append(document)
        print("  the slot %d : the document is %d bytes, the format is %s" %
              (slot, os.path.getsize(path), document.get("format")))

    print("=== the schema ===")
    missing = []
    for document in documents:
        missing.extend(check_schema(document))
    if missing:
        for line in missing[:20]:
            print("  MISSING %s" % line)
        if len(missing) > 20:
            print("  ... and %d more" % (len(missing) - 20))
        print("\nFAIL: %d fields of the savegame are missing" % len(missing))
        return 1
    print("  the fields of the document, the state, the characters, the items,")
    print("  the levels, the monsters and the flying objects are all there")

    print("=== the state of the game ===")
    played = []
    for document in documents:
        played.extend(check_play(document))
    if played:
        for line in played:
            print("  %s" % line)
        print("\nFAIL: the documents are not the state of a game that is played")
        return 1
    state = documents[0]["state"]
    party = documents[0]["characters"][0]
    print("  the level %s, the party %s with %d of %d hit points, %s credits" %
          (state.get("level"), party.get("name"), party.get("hp"),
           party.get("hp_max"), state.get("money")))

    print("=== the round trip ===")
    first_diff = difference(strip_moments(documents[0]), strip_moments(documents[1]))
    second_diff = difference(strip_moments(documents[1]), strip_moments(documents[2]))
    excepted = [line for line in first_diff if path_of(line) in EXCEPTED]
    others = [line for line in first_diff if path_of(line) not in EXCEPTED]
    print("  the first and the second document : %d difference(s), %d of them the flags of the pending update" %
          (len(first_diff), len(excepted)))
    for line in first_diff[:5]:
        print("    %s" % line)
    print("  the second and the third document : %d difference(s)" % len(second_diff))
    for line in second_diff[:5]:
        print("    %s" % line)

    ok = True
    if wants_control:
        ok = control(documents)

    if second_diff:
        print("\nFAIL: the savegame is not a fixed point of the round trip")
        return 1
    if others:
        print("\nFAIL: the round trip does not keep the state of the game")
        return 1
    print("\nOK: the savegame is a JSON document, and it is a fixed point of the round trip")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
