#!/usr/bin/env python3
"""The arbiter of the finale of the game (the wave W10.17).

    python3 docs/port/acceptance/check_finale.py \
        --log <the log of the run> --trace <the trace of the run> \
        --rc <the code of the run> \
        --control-log <the log of the broken run> \
        --control-trace <the trace of the broken run> \
        --control-rc <the code of the broken run>

The arbiter checks that the runtime of the port played the finale of the
game out of the data of the port:

  * the run must finish with the code 0;
  * the trace must hold no attempt to open a file of the original delivery;
  * the census of the finale must show the members of the finale out of the
    data of the port and none out of the file of 1994;
  * the three movies with the flag of the XOR (DEATH, DAWNFIN and GIVE) must
    be drawn out of the pack of the PNGs.

The arbiter has a control: it reads the broken run (the same run without the
data of the finale of the port) and it must find the problems in it.
"""

import argparse
import re
import sys

# The movies of the finale with the flag of the XOR.
MOVIES = ["DEATH.WSA", "DAWNFIN.WSA", "GIVE.WSA"]

# The attempt to open a file of the original delivery.
ORIGINAL = re.compile(r'extracted|game/_iso|/source/')

# The line of the census of the finale.
CENSUS = re.compile(
    r'FINALECENSUS: the data of the finale out of the data of the port: (\d+), '
    r'the data of the finale out of the file of 1994: (\d+)')


def read(path):
    try:
        with open(path, 'r', errors='replace') as f:
            return f.read()
    except IOError:
        return ''


def problems(log, trace, rc):
    """The problems of a run: the list is empty when the run is good."""
    found = []

    try:
        code = int(read(rc).strip())
    except ValueError:
        code = -1
    if code != 0:
        found.append("the run did not finish with the code 0 (rc=%s)" % code)

    attempts = 0
    for line in trace.splitlines():
        if ORIGINAL.search(line):
            attempts += 1
    if attempts:
        found.append("the runtime tried to open %d file(s) of the original delivery" % attempts)

    census = CENSUS.search(log)
    if not census:
        found.append("the census of the finale is not in the log of the run")
    else:
        port, old = int(census.group(1)), int(census.group(2))
        if port == 0:
            found.append("the members of the finale did not come out of the data of the port")
        if old != 0:
            found.append("%d member(s) of the finale came out of the file of 1994" % old)

    for movie in MOVIES:
        draws = len(re.findall(r'DRAW: member %s frame' % re.escape(movie), log))
        if draws == 0:
            found.append("the movie %s was not drawn out of the pack" % movie)

    return found


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--log", required=True)
    parser.add_argument("--trace", required=True)
    parser.add_argument("--rc", required=True)
    parser.add_argument("--control-log")
    parser.add_argument("--control-trace")
    parser.add_argument("--control-rc")
    args = parser.parse_args()

    found = problems(read(args.log), read(args.trace), args.rc)

    print("=== the finale of the game")
    if found:
        for problem in found:
            print("    PROBLEM: %s" % problem)
    else:
        print("    OK: the finale of the game is played out of the data of the port,")
        print("        the runtime opens no file of the original delivery, and the")
        print("        three movies with the flag of the XOR are drawn out of the pack")

    control = []
    if args.control_log and args.control_trace and args.control_rc:
        control = problems(read(args.control_log), read(args.control_trace),
                           args.control_rc)
        print("=== the control of the arbiter")
        if control:
            print("    the control is green: the arbiter finds %d problem(s) in the broken run"
                  % len(control))
        else:
            print("    PROBLEM: the control is red: the arbiter finds no problem in the broken run")
            found.append("the control of the arbiter is red")

    if found:
        print("ALL FAILED")
        return 1

    print("ALL PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
