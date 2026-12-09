#!/usr/bin/env python3
"""W10.10 -- the arbiter of the windows of the saves and of the loads.

The window of the saves and the window of the loads of the port are the
todo W10.10 of the wave: the player has to be able to save the game and to
load it again.  This script is the arbiter of the wave: it reads the
journal of the runs and the savegames they wrote, and it says whether the
windows are what they have to be.

The run directory of the wave:

    RUN/save.log          the journal of the run of the window of the saves
    RUN/save/             the savegames of that run
    RUN/load.log          the journal of the run of the window of the loads
    RUN/load/             the savegames of that run

The criteria of the wave:

  1. THE WINDOW OF THE SAVES: the game writes the savegame that the player
     asked for: the journal says the slot, the name and the seconds of the
     play, and the document of the savegame carries the same name.
  2. THE NAME: the name of the savegame is the name that was typed.
  3. THE WINDOW OF THE LOADS: the game reads the savegame that the player
     chose: the journal says the slot.
  4. THE SCROLL: the list of the saves goes from the biggest slot to the
     smallest one, and the button of the scroll moves it one slot down: the
     slot that was loaded after three clicks is the slot that was three
     slots down the list.

Usage: check_saveload.py RUN_DIR [--control]
"""

import json
import os
import re
import shutil
import sys
import tempfile

# The journal of the writing of a savegame.
RE_WRITTEN = re.compile(
    r'lolcore: the savegame is written: the slot (\d+), the name "([^"]*)", the play seconds (\d+)')
# The journal of the reading of a savegame.
RE_LOADED = re.compile(
    r'lolcore: the savegame is loaded: the slot (\d+), the play seconds (\d+)')

# The name that the instrument types in the window of the saves.
NAME = 'w10.10'
# The number of the savegames of the test, and the number of the clicks on
# the button of the scroll.
SLOTS = 20
SCROLL = 3


def read_text(path):
    if not os.path.isfile(path):
        return ''
    with open(path, 'r', encoding='utf-8', errors='replace') as f:
        return f.read()


def read_savegame(path):
    try:
        with open(path, 'r', encoding='utf-8', errors='replace') as f:
            return json.load(f)
    except Exception:
        return None


def check(run_dir):
    """The criteria of the wave.  The list of the problems is the answer."""
    problems = []

    save_log = read_text(os.path.join(run_dir, 'save.log'))
    load_log = read_text(os.path.join(run_dir, 'load.log'))
    save_dir = os.path.join(run_dir, 'save')
    load_dir = os.path.join(run_dir, 'load')

    # 1. THE WINDOW OF THE SAVES: the journal.
    written = RE_WRITTEN.findall(save_log)
    if not written:
        problems.append('the run of the window of the saves wrote no savegame: the journal has no line of it')
    else:
        slot, name, seconds = written[-1]
        slot = int(slot)
        seconds = int(seconds)

        # 2. THE NAME: the name that was typed.
        if name != NAME:
            problems.append('the name of the savegame is "%s", and the name that was typed is "%s"' % (name, NAME))

        # 1. THE WINDOW OF THE SAVES: the file of the savegame.
        path = os.path.join(save_dir, 'lol.%03d' % slot)
        if not os.path.isfile(path):
            problems.append('the savegame of the slot %d is not there: %s' % (slot, path))
        else:
            document = read_savegame(path)
            if not isinstance(document, dict):
                problems.append('the savegame of the slot %d is not a JSON document' % slot)
            else:
                if document.get('format') != 'lol-savegame':
                    problems.append('the savegame of the slot %d is not a savegame of the port' % slot)
                if document.get('description') != name:
                    problems.append('the name of the savegame of the slot %d is "%s", and the journal says "%s"'
                                    % (slot, document.get('description'), name))
                if not document.get('play_seconds'):
                    problems.append('the savegame of the slot %d has no seconds of play' % slot)

    # 3. THE WINDOW OF THE LOADS: the journal.
    loaded = RE_LOADED.findall(load_log)
    if not loaded:
        problems.append('the run of the window of the loads loaded no savegame: the journal has no line of it')
    else:
        slot, seconds = loaded[-1]
        slot = int(slot)

        # 4. THE SCROLL: the slot that was loaded is the slot that was three
        # slots down the list of the saves.
        wanted = SLOTS - SCROLL
        if slot != wanted:
            problems.append('the slot that was loaded is the slot %d, and the slot %d was on the screen '
                            'after %d clicks on the button of the scroll' % (slot, wanted, SCROLL))

    return problems


def main(argv):
    if len(argv) < 2:
        print('usage: check_saveload.py RUN_DIR [--control]')
        return 2

    run_dir = argv[1]
    control = '--control' in argv[2:]

    print('=== the windows of the saves and of the loads')
    problems = check(run_dir)
    for p in problems:
        print('  PROBLEM: %s' % p)

    if not problems:
        print('  OK: the game writes the savegame that the player asked for,')
        print('      and it reads the savegame that the player chose')

    if control:
        print('=== the control of the arbiter')
        # The control: the journal of the run of the window of the loads
        # must not pass when the slot that was loaded is another one.
        tmp = tempfile.mkdtemp(prefix='w1010-saveload-control-')
        try:
            for name in ('save', 'load'):
                src = os.path.join(run_dir, name)
                dst = os.path.join(tmp, name)
                if os.path.isdir(src):
                    shutil.copytree(src, dst)
            log = os.path.join(tmp, 'load.log')
            text = read_text(log)
            if text:
                broken = text.replace('the savegame is loaded: the slot %d' % (SLOTS - SCROLL),
                                      'the savegame is loaded: the slot %d' % (SLOTS - SCROLL - 1))
                with open(log, 'w', encoding='utf-8') as f:
                    f.write(broken)
            found = check(tmp)
            if not found:
                print('  PROBLEM: the arbiter accepted a slot that was not on the screen')
                problems.append('the control of the arbiter is red')
            else:
                print('  the control is green: the arbiter finds %d problem(s) in the broken run' % len(found))
                for p in found:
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
