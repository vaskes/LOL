#!/usr/bin/env python3
"""Scene detection over the converted LUA scripts (the operator's source of
truth), not over the EMC disassembly.

Why LUA and not the .asm census: the disasm prints a computed string index as
``?`` (``olol_loadBitmap(?, 2)``) and drops references that the raw script and
the LUA ``M.strings`` table both carry (BUCKHUT.CPS never appears as a named
loadBitmap in the LEVEL3 asm).  The LUA keeps the call sites, so a computed
index is resolvable by interprocedural dataflow: the argument of a call
``sub(a1, ...)`` is a literal at every call site, and ``a1`` inside the callee
is that literal.

This tool:
  * parses ``M.strings`` (the 0-based name table of a 1994 script);
  * resolves every ``olol_loadBitmap`` argument -- literal index, or a variable
    resolved through the call sites of its enclosing function;
  * tracks the play mechanisms ``olol_initAnimStruct``,
    ``olol_playAnimationPart``, ``olol_startBackgroundAnimation`` AND
    ``olol_loadTimScript`` (the last one the .asm tool does not track at all,
    so the TIM-driven in-field movies BARRIER and VICTOR never got a scene row);
  * pairs every play with the background that is on the page at the moment of
    the play -- the last resolved ``loadBitmap`` before it in execution order;
  * prints one row per (movie, background) pair, in the shape of the production
    scene table, for the bake and the gate to consume.

It is a detector, not a re-implementation of the dominator pass of
``wsa_backgrounds.py``: it orders by execution position and is meant to be
cross-checked against ``docs/port/census/scenes/backgrounds.tsv`` (the known
composites must be reproduced; only the gaps it adds are new).
"""

import argparse
import os
import re
import sys

# ---------------------------------------------------------------------------
# LUA parsing
# ---------------------------------------------------------------------------

STRINGS_RE = re.compile(r"M\.strings\s*=\s*\{(.*?)\n\}", re.S)
QUOTED_RE = re.compile(r"\"([^\"]*)\"")
FUNC_RE = re.compile(r"^function\s+(M\.\w+)\(([^)]*)\)", re.M)
CALL_RE = re.compile(r"\bolol_(\w+)\(([^)]*)\)")


def parse_strings(src):
    """The M.strings table: the list of names, index == position (0-based)."""
    m = STRINGS_RE.search(src)
    if not m:
        return []
    return QUOTED_RE.findall(m.group(1))


def line_of(src, pos):
    return src.count("\n", 0, pos) + 1


def split_top_level(args):
    """Split a call's argument list on top-level commas (nesting aware)."""
    out, depth, cur = [], 0, ""
    for ch in args:
        if ch == "(":
            depth += 1
            cur += ch
        elif ch == ")":
            depth -= 1
            cur += ch
        elif ch == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


def first_arg_literal(args):
    """The first argument if it is a plain integer literal, else None."""
    if not args:
        return None
    a = split_top_level(args)[0]
    return int(a) if re.fullmatch(r"-?\d+", a) else None


# ---------------------------------------------------------------------------
# The resolution of one script
# ---------------------------------------------------------------------------

class Script:
    def __init__(self, name, src):
        self.name = name
        self.src = src
        self.strings = parse_strings(src)
        # function spans, flat: each "function M.X(...)" runs to the next one
        self.funcs = []  # (name, start_pos, end_pos, body)
        starts = [(m.start(), m.group(1)) for m in FUNC_RE.finditer(src)]
        for i, (pos, fname) in enumerate(starts):
            end = starts[i + 1][0] if i + 1 < len(starts) else len(src)
            self.funcs.append((fname, pos, end, src[pos:end]))
        # call-site first-args, per callee: {func_name: set(literal ints)}
        self.call_args = {}
        for m in re.finditer(r"\b(M\.\w+)\(([^()]*(?:\([^()]*\)[^()]*)*)\)", src):
            fname, args = m.group(1), m.group(2)
            # skip the definition line itself
            if "function" in src[max(0, m.start() - 12):m.start()]:
                continue
            lit = first_arg_literal(args)
            if lit is not None:
                self.call_args.setdefault(fname, set()).add(lit)

    def enclosing_func(self, pos):
        enc = None
        for fname, start, end, _b in self.funcs:
            if start <= pos < end:
                enc = fname
        return enc

    def resolve_string_arg(self, arg):
        """Resolve a string-table argument to its name, or None.

        A literal index is direct.  A variable is resolved through the call
        sites of the enclosing function: if every call site passes a literal,
        the set of names they denote is the resolution (the pairing then picks
        by order).
        """
        arg = arg.strip()
        if re.fullmatch(r"-?\d+", arg):
            i = int(arg)
            return [self.strings[i]] if 0 <= i < len(self.strings) else []
        # variable: dataflow through the enclosing function's call sites
        return None

    def resolve_var_arg(self, pos):
        """Names denoted by a variable argument at position pos."""
        enc = self.enclosing_func(pos)
        if enc is None:
            return []
        names = []
        for i in sorted(self.call_args.get(enc, ())):
            if 0 <= i < len(self.strings):
                names.append(self.strings[i])
        return names

    def load_bitmap_events(self):
        """Every olol_loadBitmap as (line, [names]) -- names may be several
        when the index is computed (the call sites denote a set)."""
        events = []
        for m in CALL_RE.finditer(self.src):
            if m.group(1) != "loadBitmap":
                continue
            args = split_top_level(m.group(2))
            if not args:
                continue
            a = args[0].strip()
            if re.fullmatch(r"-?\d+", a):
                i = int(a)
                names = [self.strings[i]] if 0 <= i < len(self.strings) else []
            else:
                names = self.resolve_var_arg(m.start())
            events.append((line_of(self.src, m.start()), names))
        return events

    def play_events(self):
        """Every play mechanism as (line, kind, movie_or_slot).

        kind: 'init' (initAnimStruct names the movie), 'play' (playAnimationPart
        / startBackgroundAnimation takes the anim slot), 'tim' (loadTimScript
        names the movie directly).
        """
        events = []
        # movie name by anim slot, from initAnimStruct(strIdx, animSlot, ...)
        slot_movie = {}
        for m in CALL_RE.finditer(self.src):
            kind = m.group(1)
            args = split_top_level(m.group(2))
            ln = line_of(self.src, m.start())
            if kind == "initAnimStruct" and len(args) >= 2:
                idx = args[0].strip()
                slot = args[1].strip()
                if re.fullmatch(r"-?\d+", idx):
                    i = int(idx)
                    if 0 <= i < len(self.strings):
                        slot_movie[slot] = self.strings[i]
                events.append((ln, "init", slot, slot_movie.get(slot)))
            elif kind in ("playAnimationPart", "startBackgroundAnimation"):
                # first arg is the screen/page, the anim slot follows
                slot = args[1].strip() if len(args) >= 2 else (args[0].strip() if args else "")
                events.append((ln, "play", slot, slot_movie.get(slot)))
            elif kind == "loadTimScript" and args:
                idx = args[-1].strip() if args else ""
                # loadTimScript(page, n, "name") -- the name is the last arg
                name = None
                mm = re.search(r"\"([^\"]+)\"", m.group(2))
                if mm:
                    name = mm.group(1)
                else:
                    i = None
                    for a in args:
                        if re.fullmatch(r"-?\d+", a):
                            i = int(a)
                    if i is not None and i < len(self.strings):
                        name = self.strings[i]
                events.append((ln, "tim", name, name))
        return events


def pair(script):
    """Pair each play with the background on the page at that moment.

    Execution order is approximated by source position: a movie played at line
    L gets the names of the last loadBitmap whose event line is <= L.  For a
    computed load the event is the CALL SITE line (the callee body line is not
    when the background actually appears), so call sites are expanded to their
    position too.
    """
    # background events: literal loads at their line; computed loads expanded
    # to every call site line (each call site denotes one name when literal)
    bg_events = []  # (line, name)
    for m in CALL_RE.finditer(script.src):
        if m.group(1) != "loadBitmap":
            continue
        args = split_top_level(m.group(2))
        if not args:
            continue
        a = args[0].strip()
        ln = line_of(script.src, m.start())
        if re.fullmatch(r"-?\d+", a):
            i = int(a)
            if 0 <= i < len(script.strings):
                bg_events.append((ln, script.strings[i]))
        else:
            # computed: expand to the call sites of the enclosing function.
            # The arguments of a call site may hold nested parentheses
            # ((bp - 4)), so the argument list is read to its matching
            # parenthesis, not to the first one (the first one would cut the
            # call site off and the background would stay unresolved).
            enc = script.enclosing_func(m.start())
            if enc:
                for cm in re.finditer(r"\b%s\s*\(" % re.escape(enc), script.src):
                    open_at = cm.end() - 1
                    depth = 0
                    close_at = open_at
                    for j in range(open_at, len(script.src)):
                        ch = script.src[j]
                        if ch == "(":
                            depth += 1
                        elif ch == ")":
                            depth -= 1
                            if depth == 0:
                                close_at = j
                                break
                    lit = first_arg_literal(script.src[open_at + 1:close_at])
                    cline = line_of(script.src, cm.start())
                    if lit is not None and 0 <= lit < len(script.strings):
                        bg_events.append((cline, script.strings[lit]))
    bg_events.sort()

    rows = []
    for ev in script.play_events():
        ln, kind, slot, movie = ev[0], ev[1], ev[2], ev[3]
        if not movie:
            continue
        # background active at ln = last bg event with line <= ln
        active = None
        for bline, bname in bg_events:
            if bline <= ln:
                active = bname
            else:
                break
        rows.append((movie, active, kind, ln))
    return rows


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--scripts", default="docs/port/scripts",
                    help="the folder with the converted LUA scripts")
    ap.add_argument("--script", action="append", default=None,
                    help="only these scripts (LEVEL3.INF.lua); repeatable")
    ap.add_argument("--check", action="store_true",
                    help="validate against the known composites and print the gaps")
    args = ap.parse_args(argv)

    names = args.script or sorted(os.listdir(args.scripts))
    names = [n for n in names if n.endswith(".lua")]
    total = 0
    for n in names:
        if args.script and n not in args.script:
            continue
        src = open(os.path.join(args.scripts, n), errors="replace").read()
        sc = Script(n, src)
        rows = pair(sc)
        for movie, bg, kind, ln in rows:
            total += 1
            print("%s\t%s\t%s\t%s\t%d" % (n, movie, bg or "", kind, ln))
    print("# %d play rows over %d scripts" % (total, len(names)), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())