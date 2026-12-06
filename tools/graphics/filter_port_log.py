#!/usr/bin/env python3
"""Keep the interesting lines of the log of the port, count the rest.

The log of the port is huge: the dialogue of the game repeats its own line
millions of times (5 million lines in the run of the executor of the wave
W9).  Only the lines of the census of the draws and the lines of the
palette are of interest, so the rest is counted and dropped.

The lines that are kept:

  ``DRAW:``  the figure that reaches the screen, with the member of the
              pack it comes from and the key of the palette
  ``PAGE:``  the page and the member that was put into it (the provenance
              of the pages, the wave W9)
  ``PAL:``   the palette the host got
  ``PALPUB:``  the publication of the palette
  ``progress:``  the progress of the host
  ``present:``  the frame that was presented
  ``PALKEY:``  the key of the palette of the scene that the engine found
  ``PACKFIG:``  the number of the figures that were drawn out of the pack
  ``FADEIN:``  the palette the fade of the screen starts from and the one
              it goes to (the diagnosis of the trajectory of the fade)

Usage:
    python3 filter_port_log.py <out-file> < <raw-log>
"""
import re
import sys

KEEP = re.compile(rb'^(DRAW:|PAGE:|PAL:|PALPUB:|progress:|present:|PALKEY:|PACKFIG:|FADEIN:)')

out_path = sys.argv[1]
total = 0
kept = 0
lines_total = 0
lines_kept = 0
per_kind = {}
with open(out_path, 'wb') as out:
    for line in sys.stdin.buffer:
        total += len(line)
        lines_total += 1
        if KEEP.match(line):
            out.write(line)
            kept += len(line)
            lines_kept += 1
            kind = line.split(b':', 1)[0].decode('latin-1')
            per_kind[kind] = per_kind.get(kind, 0) + 1

sys.stderr.write("raw bytes %d, raw lines %d, kept bytes %d, kept lines %d\n" %
                 (total, lines_total, kept, lines_kept))
for kind in sorted(per_kind):
    sys.stderr.write("  %-10s %d lines\n" % (kind, per_kind[kind]))
