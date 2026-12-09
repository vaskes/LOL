#!/usr/bin/env python3
"""W10.10 -- the arbiter of the autosave of the port.

The autosave of the port is the todo W10.10 of the wave: the game saves
itself every five minutes of play, when the player is in the field.  This
script is the arbiter of the wave: it reads the journal of the runs and the
savegames they wrote, and it says whether the autosave is what it has to
be.

The run directory of the wave:

    RUN/field.log          the journal of the run in the field
    RUN/field/             the savegames of that run
    RUN/menu.log           the journal of the run in the menu of the game
    RUN/menu/              the savegames of that run
    RUN/dialogue.log       the journal of the run in the dialogue
    RUN/dialogue/          the savegames of that run
    RUN/autosave.txt       the scenario of the run in the field
    RUN/autosave-menu.txt  the scenario of the run in the menu
    RUN/config/lolcore/lolcore.cfg   the settings of the player

The criteria of the wave:

  1. THE FIELD: the autosave is written when the game is in the field:
     the journal says the slot, the name and the seconds of play.
  2. THE NAME: the name of the savegame is the word "autosave" and the
     date and the time of the moment, and the document of the savegame
     carries the same name.
  3. THE FIVE MINUTES: the autosave is written five minutes of play after
     the player turned it on in the menu of the game.
  4. THE MENU: the player is in the menu of the game and not in the field:
     the autosave waits for the field, and it is written when the player
     goes back to the field.
  5. THE DIALOGUE: the dialogue of the guard is on the screen and the game
     is not in the field: the autosave waits for the field, and nothing is
     written.
  6. THE SETTING: the item of the menu of the game ("Autosave: On/Off")
     is the setting of the player, and it lives from one run of the game to
     the next one.

Usage: check_autosave.py RUN_DIR [--control]
"""

import json
import os
import re
import shutil
import sys
import tempfile

# The journal of the autosave that was written: the slot, the name, the
# seconds of the play and the iteration.
RE_WRITTEN = re.compile(
    r'lolcore: the autosave: the five minutes are over, the game is in the field, '
    r'the slot (\d+), the name "([^"]*)", the play seconds (\d+), the iteration (\d+)')
# The journal of the autosave that waits for the field.
RE_WAITS = re.compile(
    r'lolcore: the autosave: the five minutes are over, (.+), the autosave waits, '
    r'the iteration (\d+), the play seconds (\d+)')
# The journal of the item of the menu of the game.
RE_TOGGLE = re.compile(
    r'lolcore: the autosave: the player turns it (on|off), the play seconds (\d+), the iteration (\d+)')
# The name of an autosave: the word and the date.
RE_NAME = re.compile(r'^autosave \d{4}-\d{2}-\d{2} \d{2}:\d{2}$')

# The camp of the field opens the menu of the game, and the item "Resume
# game" closes it.  The items of the menu are the shapes of their text.
CAMP = (21, 188)
RESUME = (195, 175)


def read_text(path):
    if not os.path.isfile(path):
        return ''
    with open(path, 'r', encoding='utf-8', errors='replace') as f:
        return f.read()


def autosaves(saves_dir):
    """The savegames of the run whose name is the name of an autosave."""
    found = []
    if not os.path.isdir(saves_dir):
        return found
    for name in sorted(os.listdir(saves_dir)):
        path = os.path.join(saves_dir, name)
        if not os.path.isfile(path):
            continue
        try:
            with open(path, 'r', encoding='utf-8', errors='replace') as f:
                doc = json.load(f)
        except Exception:
            continue
        if not isinstance(doc, dict):
            continue
        description = doc.get('description', '')
        if isinstance(description, str) and description.startswith('autosave'):
            found.append((name, doc))
    return found


def mouse_moves(path):
    """The places of the mouse of a scenario of the playthrough, and the
    iteration of every one of them.  The pauses of the scenario are the
    iterations of the engine, and the events between two pauses are the
    events of one turn of the engine."""
    moves = []
    iteration = 0
    if not os.path.isfile(path):
        return moves
    with open(path, 'r', encoding='utf-8', errors='replace') as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith('#'):
                continue
            parts = line.split()
            if parts[0] == 'wait':
                try:
                    iteration += int(parts[1])
                except ValueError:
                    pass
            elif parts[0] == 'mouse' and len(parts) > 3 and parts[1] == 'move':
                try:
                    moves.append((iteration, int(parts[2]), int(parts[3])))
                except ValueError:
                    pass
    return moves


def menu_interval(path):
    """The iterations of the menu of the game: the click on the camp of the
    field opens the menu, and the click on "Resume game" closes it."""
    opened = None
    closed = None
    for iteration, x, y in mouse_moves(path):
        if (x, y) == CAMP and opened is None:
            opened = iteration
        elif (x, y) == RESUME and opened is not None:
            closed = iteration
            break
    return opened, closed


def check(run_dir):
    """The criteria of the wave.  The list of the problems is the answer."""
    problems = []

    field_log = read_text(os.path.join(run_dir, 'field.log'))
    menu_log = read_text(os.path.join(run_dir, 'menu.log'))
    dialogue_log = read_text(os.path.join(run_dir, 'dialogue.log'))
    field_saves = os.path.join(run_dir, 'field')
    menu_saves = os.path.join(run_dir, 'menu')
    dialogue_saves = os.path.join(run_dir, 'dialogue')
    settings = os.path.join(run_dir, 'config', 'lolcore', 'lolcore.cfg')

    # 1. THE FIELD: the journal of the run in the field.
    written = RE_WRITTEN.findall(field_log)
    toggles = RE_TOGGLE.findall(field_log)
    if not toggles:
        problems.append('the run in the field has no line of the item of the menu of the game')
        return problems

    state, toggle_seconds, toggle_iteration = toggles[-1]
    toggle_seconds = int(toggle_seconds)
    toggle_iteration = int(toggle_iteration)
    if state != 'on':
        problems.append('the item of the menu of the game turned the autosave %s' % state)

    after = [w for w in written if int(w[3]) > toggle_iteration]
    if not after:
        problems.append('the run in the field wrote no autosave: the journal has no line of it')
        return problems

    slot, name, seconds, iteration = after[0]
    slot = int(slot)
    seconds = int(seconds)
    iteration = int(iteration)

    # 3. THE FIVE MINUTES: the seconds of play.
    gap = seconds - toggle_seconds
    if gap != 300:
        problems.append('the autosave was written %d seconds of play after the player turned it on, '
                        'and it has to be written after five minutes of play' % gap)

    # 1. THE FIELD: the game was in the field when the autosave was written.
    opened, closed = menu_interval(os.path.join(run_dir, 'autosave.txt'))
    if opened is None or closed is None:
        problems.append('the scenario of the run in the field has no camp of the field')
    elif opened <= iteration < closed:
        problems.append('the autosave of the run in the field was written at the iteration %d, '
                        'and the menu of the game was open from the iteration %d to the iteration %d'
                        % (iteration, opened, closed))

    # 2. THE NAME: the name of the savegame.
    if not RE_NAME.match(name):
        problems.append('the name of the autosave is not the word and the date: "%s"' % name)

    # 1. THE FIELD: the file of the savegame.
    path = os.path.join(field_saves, 'lol.%03d' % slot)
    if not os.path.isfile(path):
        problems.append('the savegame of the slot %s is not there: %s' % (slot, path))
    else:
        try:
            with open(path, 'r', encoding='utf-8', errors='replace') as f:
                doc = json.load(f)
        except Exception as e:
            problems.append('the savegame of the slot %s is not a JSON document: %s' % (slot, e))
            doc = None
        if isinstance(doc, dict):
            if doc.get('format') != 'lol-savegame':
                problems.append('the savegame of the slot %s is not a savegame of the port' % slot)
            if doc.get('description') != name:
                problems.append('the name of the savegame of the slot %s is "%s", and the journal says "%s"'
                                % (slot, doc.get('description'), name))
            if not doc.get('play_seconds'):
                problems.append('the savegame of the slot %s has no seconds of play' % slot)

    # 6. THE SETTING: the item of the menu of the game.
    settings_text = read_text(settings)
    if 'autosave=1' not in settings_text.split():
        problems.append('the setting of the autosave is not in the file of the settings: %s' % settings)

    # 4. THE MENU: the player is in the menu of the game.
    if 'lolcore: the autosave: on' not in menu_log:
        problems.append('the run in the menu did not start with the autosave on')
    written_in_menu = RE_WRITTEN.findall(menu_log)
    opened, closed = menu_interval(os.path.join(run_dir, 'autosave-menu.txt'))
    if opened is None or closed is None:
        problems.append('the scenario of the run in the menu has no camp of the field')
    elif not written_in_menu:
        problems.append('the run in the menu wrote no autosave: the autosave has to be written '
                        'when the player goes back to the field')
    else:
        iteration = int(written_in_menu[0][3])
        if opened <= iteration < closed:
            problems.append('the autosave of the run in the menu was written at the iteration %d, '
                            'and the menu of the game was open from the iteration %d to the iteration %d'
                            % (iteration, opened, closed))
        elif iteration > closed + 500:
            problems.append('the autosave of the run in the menu was written at the iteration %d, '
                            'and the player went back to the field at the iteration %d'
                            % (iteration, closed))

    # 5. THE DIALOGUE: the dialogue of the guard is on the screen.
    if 'lolcore: the autosave: on' not in dialogue_log:
        problems.append('the run in the dialogue did not start with the autosave on')
    written_in_dialogue = autosaves(dialogue_saves)
    if written_in_dialogue:
        problems.append('the run in the dialogue wrote %d autosave(s): %s'
                        % (len(written_in_dialogue), ', '.join(n for n, _ in written_in_dialogue)))

    return problems


def main(argv):
    if len(argv) < 2:
        print('usage: check_autosave.py RUN_DIR [--control]')
        return 2

    run_dir = argv[1]
    control = '--control' in argv[2:]

    print('=== the autosave of the port')
    problems = check(run_dir)
    for p in problems:
        print('  PROBLEM: %s' % p)

    if not problems:
        print('  OK: the autosave is written in the field, five minutes of play after')
        print('      the player turned it on, and it waits for the field in the menu')
        print('      of the game and in the dialogue of the game')

    if control:
        print('=== the control of the arbiter')
        # The control: a savegame whose name is not the name of an autosave
        # must not pass as one.
        tmp = tempfile.mkdtemp(prefix='w1010-control-')
        try:
            for name in ('field', 'menu', 'dialogue', 'config'):
                src = os.path.join(run_dir, name)
                dst = os.path.join(tmp, name)
                if os.path.isdir(src):
                    shutil.copytree(src, dst)
            for name in ('autosave.txt', 'autosave-menu.txt'):
                src = os.path.join(run_dir, name)
                if os.path.isfile(src):
                    shutil.copy(src, os.path.join(tmp, name))
            for name in os.listdir(os.path.join(tmp, 'field')):
                path = os.path.join(tmp, 'field', name)
                if not os.path.isfile(path):
                    continue
                try:
                    with open(path, 'r', encoding='utf-8', errors='replace') as f:
                        doc = json.load(f)
                except Exception:
                    continue
                if isinstance(doc, dict) and str(doc.get('description', '')).startswith('autosave'):
                    doc['description'] = 'not an autosave'
                    with open(path, 'w', encoding='utf-8') as f:
                        json.dump(doc, f)
            broken = check(tmp)
            if not broken:
                print('  PROBLEM: the arbiter accepted a savegame that is not an autosave')
                problems.append('the control of the arbiter is red')
            else:
                print('  the control is green: the arbiter finds %d problem(s) in the broken run' % len(broken))
                for p in broken:
                    print('    %s' % p)
        finally:
            shutil.rmtree(tmp, ignore_errors=True)

    if problems:
        print('PROBLEMS: %d' % len(problems))
        return 1

    print('ALL PASSED')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
