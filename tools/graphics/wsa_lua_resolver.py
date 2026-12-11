#!/usr/bin/env python3
"""Context-sensitive resolver of the background of every played movie.

The background of a movie is the bitmap on the page at the MOMENT it is
played.  A movie is often played inside a function the script calls from
several places (LEVEL3 sub_03AA, called from f690, sub_0498 and sub_02B4,
plays BUCK1), and a background is often loaded through a computed index
(``loadBitmap(a1)`` inside a subroutine called with a literal).  A
context-insensitive analysis merges those and gets it wrong; a line scan is
provably wrong (BUCK1 is played at line 666 while BUCKHUT is loaded at line
2134, yet in the game the hunter stands in his hut).

So this resolver walks the script the way the engine runs it:

  * every function of the table is an entry the engine can start;
  * the body is walked in SOURCE ORDER, and a call to another script
    function is INLINED at its place, binding the literal arguments to the
    parameters -- so a computed ``loadBitmap(a1)`` becomes the constant of
    its call site (``sub_002C(35)`` -> ``loadBitmap(35)`` -> BUCKHUT.CPS);
  * the page (the current background) is tracked as global state: a
    ``loadBitmap`` sets it, a play reads it;
  * ``if/else`` branches are walked and their page states merged -- a play
    whose page is the same on every path gets that background, a play whose
    page differs is reported ambiguous (the bound of what a listing can say,
    the same limit the .asm dominator runs into at an engine trigger);
  * recursion is guarded and inlining is depth-limited.

``olol_loadTimScript`` is a play event too (the .asm tool does not track it,
so the TIM in-field movies BARRIER and VICTOR never got a scene row).

Output: one row per (movie, background) the scripts play, in the shape of the
production scene table, for the bake and the gate to consume.
"""

import argparse
import os
import re
import sys

# ---------------------------------------------------------------------------
# parsing (shared shape with wsa_lua_ctx.py, trimmed to what the walk needs)
# ---------------------------------------------------------------------------

FUNC_DEF_RE = re.compile(r"^function\s+(M\.\w+)\s*\(([^)]*)\)", re.M)
STRING_TABLE_RE = re.compile(r"M\.strings\s*=\s*\{(.*?)\n\}", re.S)
QUOTED_RE = re.compile(r"\"([^\"]*)\"")
# an engine call: olol_name( args , ctx )
ENGINE_RE = re.compile(r"\bolol_(\w+)\s*\(")
# a call to another function of the script: M.name( args )
SCRIPT_RE = re.compile(r"\b(M\.\w+)\s*\(")
# a control keyword that opens or closes a block
WORD_RE = re.compile(r"[A-Za-z_]\w*")


def strip_comment(line):
    out, in_str = [], False
    i = 0
    while i < len(line):
        c = line[i]
        if c == '"':
            in_str = not in_str
            out.append(c)
        elif c == "-" and line[i:i + 2] == "--" and not in_str:
            break
        else:
            out.append(c)
        i += 1
    return "".join(out)


def call_args(src, open_paren):
    """Argument text of a call whose '(' is at open_paren; nesting/string aware.
    Returns (args_text, index_past_close)."""
    depth, i, in_str = 0, open_paren, False
    while i < len(src):
        c = src[i]
        if c == '"':
            in_str = not in_str
        elif not in_str:
            if c == "(":
                depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0:
                    return src[open_paren + 1:i], i + 1
        i += 1
    return src[open_paren + 1:], len(src)


def split_args(text):
    out, depth, cur, in_str = [], 0, "", False
    for ch in text:
        if ch == '"':
            in_str = not in_str
        if not in_str:
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
            elif ch == "," and depth == 0:
                out.append(cur.strip())
                cur = ""
                continue
        cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


class Script:
    def __init__(self, name, src):
        self.name = name
        m = STRING_TABLE_RE.search(src)
        self.strings = QUOTED_RE.findall(m.group(1)) if m else []
        self.src = src
        self.functions = {}
        self._parse_functions()

    def _parse_functions(self):
        for m in FUNC_DEF_RE.finditer(self.src):
            name, params = m.group(1), m.group(2)
            start = m.end()
            end = self._match_end(self.src, start)
            self.functions[name] = ([p.strip() for p in params.split(",") if p.strip()],
                                    start, end)

    def _match_end(self, src, start):
        depth, i, n = 0, start, len(src)
        pending_fw = False
        while i < n:
            nl = src.find("\n", i)
            line = src[i:] if nl < 0 else src[i:nl]
            for wm in WORD_RE.finditer(strip_comment(line)):
                w = wm.group(0)
                if w in ("for", "while"):
                    depth += 1
                    pending_fw = True
                elif w == "do":
                    if pending_fw:
                        pending_fw = False
                    else:
                        depth += 1
                elif w in ("function", "if", "repeat"):
                    depth += 1
                elif w == "end":
                    if depth == 0:
                        return i + wm.start() + len(w)
                    depth -= 1
                elif w == "until":
                    if depth > 0:
                        depth -= 1
            if nl < 0:
                break
            i = nl + 1
            pending_fw = False
        return n

    def body(self, name):
        _p, s, e = self.functions[name]
        return self.src[s:e]


# ---------------------------------------------------------------------------
# the resolver: inlined source-order walk with page tracking
# ---------------------------------------------------------------------------

class Resolver:
    def __init__(self, script, depth_limit=14):
        self.script = script
        self.depth_limit = depth_limit
        self.plays = []          # (movie, background_or_None, chain)
        self.creations = []      # (movie, (backgrounds at creation), chain)
        self.ambiguous = 0
        self._slot_movie = {}    # anim slot -> movie name (from initAnimStruct)
        self._inlines = 0
        self._prescan_slots()

    def _prescan_slots(self):
        """slot -> movie from EVERY initAnimStruct of the script, before the
        walk.  A play can precede its creation in source order -- BUCK1 is
        played at line 666 inside sub_03AA but created at line 753 in another
        function -- so the map is global, not built while walking."""
        body = self.script.src
        for m in ENGINE_RE.finditer(body):
            if m.group(1) != "initAnimStruct":
                continue
            arg_text, _ = call_args(body, m.end() - 1)
            args = split_args(arg_text)
            if len(args) >= 2:
                mv = self.name_of(args[0])
                if mv:
                    self._slot_movie[args[1].strip()] = mv

    def name_of(self, arg):
        """Resolve a string-table argument (literal index, possibly bound
        through inlining) to its name."""
        arg = arg.strip()
        m = re.fullmatch(r"-?\d+", arg)
        if m:
            i = int(arg)
            if 0 <= i < len(self.script.strings):
                return self.script.strings[i]
        return None

    def literal(self, arg):
        arg = arg.strip()
        return int(arg) if re.fullmatch(r"-?\d+", arg) else None

    def walk(self, body, bindings, chain, depth, page):
        """Walk a body in source order.  Returns the set of page states at the
        end of the walk (one element when the paths agree)."""
        if depth > self.depth_limit:
            return {page}
        # collect the events of this body in source order: engine calls,
        # script calls (to inline), and the block structure is walked linearly
        events = []
        for m in ENGINE_RE.finditer(body):
            events.append((m.start(), "engine", m))
        for m in SCRIPT_RE.finditer(body):
            if m.group(1) in self.script.functions:
                # skip the match if it is the function header itself
                events.append((m.start(), "script", m))
        events.sort()

        pages = {page}
        for _pos, kind, m in events:
            if kind == "engine":
                pages = self._do_engine(body, m, pages, chain)
            else:
                pages = self._do_script(body, m, bindings, chain, depth, pages)
        return pages

    def _do_engine(self, body, m, pages, chain):
        name = m.group(1)
        arg_text, _ = call_args(body, m.end() - 1)
        args = split_args(arg_text)
        if name == "loadBitmap" and args:
            nm = self.name_of(args[0])
            if nm:
                return {nm}                     # the page is set, on every path
            return pages                        # unresolved index: keep page
        if name == "initAnimStruct" and len(args) >= 2:
            mv = self.name_of(args[0])
            slot = args[1].strip()
            if mv:
                self._slot_movie[slot] = mv
                # initAnimStruct(movie_idx, slot, x, y, ..) -- the place of the
                # animation is here, not in startBackgroundAnimation(slot, 0).
                # BUCK1 is initAnimStruct(11, 1, 144, 0, ..) -> x=144, y=0,
                # which is what the production scene table holds for it.
                x = args[2].strip() if len(args) >= 3 else ""
                y = args[3].strip() if len(args) >= 4 else ""
                # The background of the scene the movie is SET UP in: the page
                # at the moment of creation.  BUCK1..4 are created in sub_03F9,
                # which loads BUCK.CPS (the hut INTERIOR) right before the
                # initAnimStruct -- that is the background the animation is
                # made over, not the play-time dominator (TAVERN, wrong).
                self.creations.append((mv + ".WSA",
                                       tuple(sorted(p for p in pages if p)),
                                       x, y, list(chain)))
            return pages
        if name in ("startBackgroundAnimation", "playAnimationPart"):
            # the animation slot is the FIRST argument (the .asm tool reads
            # index = number_of(args[0]) for both play calls)
            slot = args[0].strip() if args else ""
            mv = self._slot_movie.get(slot)
            if mv:
                self._record(mv, pages, chain)
            return pages
        if name == "loadTimScript":
            mm = re.search(r"\"([^\"]+)\"", arg_text)
            mv = mm.group(1) if mm else (self.name_of(args[-1]) if args else None)
            if mv:
                self._record(mv + ".WSA", pages, chain, tim=True)
            return pages
        return pages

    def _record(self, movie, pages, chain, tim=False):
        if len(pages) == 1:
            self.plays.append((movie, next(iter(pages)), list(chain), tim))
        else:
            self.plays.append((movie, None, list(chain), tim))
            self.ambiguous += 1

    def _do_script(self, body, m, bindings, chain, depth, pages):
        callee = m.group(1)
        if callee in chain:                     # recursion guard
            return pages
        arg_text, _ = call_args(body, m.end() - 1)
        args = split_args(arg_text)
        params, _s, _e = self.script.functions[callee]
        nb = dict(bindings)
        for p, a in zip(params, args):
            nb[p] = a.strip()
        self._inlines += 1
        # inline: the callee body, walked with the page each calling path left
        out = set()
        for pg in pages:
            out |= self.walk(self.script.body(callee), nb, chain + [callee], depth + 1, pg)
        return out


def resolve_script(script):
    r = Resolver(script)
    # The engine starts a function by its block trigger (the mask of it in
    # M.masks); a page state is born at the trigger and flows down through the
    # inlined calls.  Walking every function as its own root (page empty) lost
    # the background loaded by the caller, so the roots are the triggered
    # functions of the script table plus main.
    func_by_index, masks = parse_table_and_masks(script.src)
    roots = set()
    for idx in masks:
        if idx in func_by_index:
            roots.add(func_by_index[idx])
    for name in script.functions:
        if name.endswith("_main"):
            roots.add(name)
    for entry in sorted(roots):
        if entry in script.functions and not entry.endswith(".ret"):
            r.walk(script.body(entry), {}, [entry], 0, None)
    # functions the triggers never reach (called only from nowhere static) are
    # walked last, so their plays are still seen, page unknown
    for entry in sorted(script.functions):
        if entry in roots or entry.endswith(".ret"):
            continue
        r.walk(script.body(entry), {}, [entry], 0, None)
    return r


TABLE_RE = re.compile(r'\{\s*name\s*=\s*"([\w.]+)"\s*,\s*kind\s*=\s*"(\w+)"'
                      r'\s*,\s*index\s*=\s*(-?\d+)')
MASKS_RE = re.compile(r"M\.masks\s*=\s*\{(.*?)\n\}", re.S)
MASK_ENTRY_RE = re.compile(r"\[(\d+)\]\s*=\s*(\d+)")


def parse_table_and_masks(src):
    """index -> function name (as the M.-prefixed definition key), and
    index -> trigger mask, from the script table and M.masks at the tail of a
    converted script.  The table names carry no M. prefix; the definitions do,
    so the prefix is added here to match a function key."""
    func_by_index = {}
    for m in TABLE_RE.finditer(src):
        name = m.group(1)
        if not name.startswith("M."):
            name = "M." + name
        func_by_index[int(m.group(3))] = name
    masks = {}
    mm = MASKS_RE.search(src)
    if mm:
        for km in MASK_ENTRY_RE.finditer(mm.group(1)):
            masks[int(km.group(1))] = int(km.group(2))
    return func_by_index, masks


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--scripts", default="docs/port/scripts")
    ap.add_argument("--script", action="append", default=None)
    ap.add_argument("--dump", action="store_true", help="print every play row")
    ap.add_argument("--by-movie", action="store_true",
                    help="one row per movie: the background(s) it is set up over, "
                         "merged across every creation context")
    ap.add_argument("--only", default=None, help="only movies containing this")
    args = ap.parse_args(argv)

    names = args.script or sorted(n for n in os.listdir(args.scripts) if n.endswith(".lua"))
    total = amb = 0
    play_by_movie = {}    # base movie -> set of definite backgrounds at PLAY
    cre_by_movie = {}     # base movie -> set of definite backgrounds at CREATION

    def base(movie):
        return movie[:-4] if movie.endswith(".WSA") else movie

    for n in names:
        if args.script and n not in args.script:
            continue
        src = open(os.path.join(args.scripts, n), errors="replace").read()
        sc = Script(n, src)
        r = resolve_script(sc)
        for movie, bg, chain, tim in r.plays:
            total += 1
            if bg is None:
                amb += 1
            else:
                play_by_movie.setdefault(base(movie), set()).add(bg)
            if args.dump and (not args.only or args.only in movie):
                print("%s\t%s\t%s\t%s\t%s" % (n, movie, bg or "?", "tim" if tim else "play",
                                              " > ".join(chain[-3:])))
        if args.dump:
            for movie, bgs, x, y, chain in r.creations:
                if args.only and args.only not in movie:
                    continue
                print("%s\t%s\t%s\tCREATE\t%s\t%s\t%s" % (n, movie,
                      ",".join(bgs) if bgs else "?", x, y,
                      " > ".join(chain[-3:])))
        for movie, bgs, x, y, chain in r.creations:
            if bgs:
                cre_by_movie.setdefault(base(movie), set()).update(bgs)
    if args.by_movie:
        # The background a movie is composited over is the page it is PLAYED
        # on (what the player sees).  The play page is not always recoverable
        # (the movie is played from a function that loads no background of its
        # own -- BUCK1..4 over the hut); there the background of the scene it
        # is SET UP in (creation) is the answer.  Play wins, creation backs it.
        definite = ambiguous = none = 0
        movies = sorted(set(play_by_movie) | set(cre_by_movie))
        for m in movies:
            if args.only and args.only not in m:
                continue
            pb = play_by_movie.get(m, set())
            cb = cre_by_movie.get(m, set())
            if len(pb) == 1:
                definite += 1
                print("%s.WSA\t%s\tplay" % (m, next(iter(pb))))
            elif len(pb) > 1:
                ambiguous += 1
                print("%s.WSA\t?\tplay # %s" % (m, ",".join(sorted(pb))))
            elif len(cb) == 1:
                definite += 1
                print("%s.WSA\t%s\tcreated" % (m, next(iter(cb))))
            elif len(cb) > 1:
                ambiguous += 1
                print("%s.WSA\t?\tcreated # %s" % (m, ",".join(sorted(cb))))
            else:
                none += 1
                print("%s.WSA\t?" % m)
        print("# by-movie: %d movies, %d definite bg, %d ambiguous, %d no bg"
              % (len(movies), definite, ambiguous, none), file=sys.stderr)
    print("# %d plays, %d ambiguous, over %d scripts" % (total, amb, len(names)),
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())