#!/usr/bin/env python3
"""The trace of the port with the time of every line.

The port writes its trace to the error output, and the lines of the trace
have no time in them.  The measure of the sound of the game (the defect B3)
needs the time of every line: the moment a voice starts and the moment a
frame of the mouth is drawn.

This script reads the trace of the port (the standard input, or a file) and
writes every line of it back with the time it was read (the monotonic clock
of the machine, in milliseconds).  The order of the lines is kept.

Every line is flushed at once: the trace of a run that is killed must not be
lost in the buffer of the script.

The usage:
    stamp_log.py [<the file with the trace>]   (the stamped trace goes to the
                                                standard output)
"""
import sys
import time


def stamp(source, out):
    for raw in source:
        out.write(b"%d %s" % (int(time.monotonic() * 1000), raw))
        out.flush()


def main(argv):
    if len(argv) > 2:
        sys.stderr.write(__doc__)
        return 2
    if len(argv) == 2:
        source = open(argv[1], "rb")
    else:
        source = sys.stdin.buffer
    stamp(source, sys.stdout.buffer)
    if source is not sys.stdin.buffer:
        source.close()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
