#!/usr/bin/env python3
"""W10.10 -- the savegames of the test of the window of the loads.

The script takes a savegame of the port and writes it into the slots 1..N
with a description of its own in every slot, so that the list of the saves
of the window of the loads has something to show, and so that the scroll of
the list can be measured: the list of the saves goes from the biggest slot
to the smallest one.

Usage: make_test_saves.py SAVE_DIR COUNT
"""

import json
import os
import sys


def main(argv):
    if len(argv) < 3:
        print('usage: make_test_saves.py SAVE_DIR COUNT')
        return 2

    save_dir = argv[1]
    count = int(argv[2])
    source = os.path.join(save_dir, 'lol.990')
    if not os.path.isfile(source):
        print('make_test_saves.py: no such savegame: %s' % source)
        return 1

    with open(source, 'r', encoding='utf-8', errors='replace') as f:
        text = f.read()

    try:
        document = json.loads(text)
    except ValueError as e:
        print('make_test_saves.py: the savegame is not a JSON document: %s' % e)
        return 1

    if not isinstance(document, dict) or document.get('format') != 'lol-savegame':
        print('make_test_saves.py: the savegame is not a savegame of the port')
        return 1

    for slot in range(1, count + 1):
        document['description'] = 'test save %03d' % slot
        path = os.path.join(save_dir, 'lol.%03d' % slot)
        with open(path, 'w', encoding='utf-8') as f:
            json.dump(document, f)

    print('make_test_saves.py: %d savegames of the test are written in %s' % (count, save_dir))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
