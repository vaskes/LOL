#!/usr/bin/env python3
"""table_names_to_json.py -- the specification of the names into the file of the names.

The specification of the names is a markdown table, one line per field:

    | the table | the field | the name | what it means | the proof (file:line) |
    |---|---|---|---|---|
    | kLoLCharInvIndex | offset | itemOffset | the offset of the thing in the list of the things of the hero | port:lolcore/game/resource/staticres_lol.cpp:214 |
    | kLoLCharInvIndex | - | - | the list of the things of the hero | port:lolcore/game/resource/staticres_lol.cpp:210 |
    | k2FontData | - | - | the font of the game; the layout is not established | upstream:engines/kyra/resource/resource.h:88 |

A line whose field is "-" (or "the whole table") speaks about the table
itself: its description and the proof of where the engine reads it (for a
table that stays raw, the proof goes into the note of the table).

The result is the file of the names that the generator takes with --names:

    python3 tools/kyra/table_names_to_json.py docs/port/notes/TABLE-NAMES.md \\
        --out docs/port/notes/table-names.json
"""
import argparse
import json
import re
import sys

PROOF = re.compile(r"[A-Za-z0-9_./-]+\.(cpp|h|py|md|sh):[0-9]+")


def parse(text):
    names = {}
    lines = 0
    for raw in text.splitlines():
        line = raw.strip()
        if not line.startswith("|"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 2:
            continue
        if set("".join(cells[0])) <= set("-: "):
            continue  # the separator of the table
        table = cells[0]
        if table.lower() in ("the table", "table"):
            continue  # the header of the table
        field = cells[1] if len(cells) > 1 else ""
        new_name = cells[2] if len(cells) > 2 else ""
        meaning = cells[3] if len(cells) > 3 else ""
        proof = cells[4] if len(cells) > 4 else ""
        if not table:
            continue
        lines += 1
        entry = names.setdefault(table, {})
        if field in ("", "-") or field.lower() == "the whole table":
            whole = {"doc": meaning}
            if proof:
                whole["source"] = proof
                whole["note"] = "%s (the engine reads it at %s)" % (meaning, proof)
            entry["__table__"] = whole
            continue
        field_entry = {}
        if new_name and new_name != "-":
            field_entry["name"] = new_name
        if meaning:
            field_entry["doc"] = meaning
        if proof:
            field_entry["source"] = proof
        entry[field] = field_entry
    return names, lines


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("spec", help="the specification of the names (markdown)")
    parser.add_argument("--out", default="", help="the file of the names (JSON)")
    args = parser.parse_args()

    with open(args.spec, "r", encoding="utf-8") as handle:
        text = handle.read()
    names, lines = parse(text)
    problems = []
    for table, entry in names.items():
        for field, value in entry.items():
            proof = value.get("source", "")
            if not proof:
                problems.append("%s.%s has no proof (a file and a line)" % (table, field))
            elif not PROOF.search(proof):
                problems.append("%s.%s: the proof %r is not a file and a line"
                                % (table, field, proof))
    for line in problems[:20]:
        print("  " + line, file=sys.stderr)
    if len(problems) > 20:
        print("  ... and %d more" % (len(problems) - 20), file=sys.stderr)

    out = json.dumps(names, indent=1, sort_keys=True, ensure_ascii=False)
    if args.out:
        with open(args.out, "w", encoding="utf-8") as handle:
            handle.write(out)
            handle.write("\n")
    else:
        sys.stdout.write(out)
    sys.stderr.write("table_names_to_json: %d lines, %d tables, %d problems\n"
                     % (lines, len(names), len(problems)))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
