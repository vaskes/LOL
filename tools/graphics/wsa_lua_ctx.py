#!/usr/bin/env python3
"""Context-sensitive scene detection over the converted LUA scripts.

The background of a played movie is the bitmap on the page at the MOMENT of
the play.  A movie is often played inside a function the script calls from
several places -- LEVEL3's sub_03AA is called 5 times (lines 635, 813, 1653,
1714, 1829) and plays BUCK1 (anim slot 1) inside it -- so the background of
that one play depends on WHICH call site ran and what was loaded before it.
A context-insensitive dominator (the .asm tool wsa_backgrounds.py) merges
those paths into one shared function body and cannot tell them apart; a
linear line scan is provably wrong (BUCK1 is played at line 666 while BUCKHUT
is loaded at line 2134, yet in the game the hunter is over his hut).

This tool makes the analysis context-sensitive by INLINING: every call to a
subroutine is replaced by that subroutine's body with its literal arguments
substituted (depth-limited, recursion-guarded).  After inlining a computed
``loadBitmap(a1)`` index is the constant of its call site, and each play sits
in one concrete context, so the page state -- and therefore the background --
is determined per call path.

Stages (this file is stage 1+2: parse and inline; the CFG, the dominators and
the pairing are added on top once the inliner is proven on the stand):

  1. parse M.strings and the functions of a script;
  2. inline from every top-level entry, binding literal arguments, and record
     for every engine call the chain of inlined calls that produced it.

Only the subset of LUA the converter emits is parsed: ``function M.x(params)
... end``, engine calls ``olol_f(args, ctx)``, calls to other script
functions ``M.x(args)``, assignments, ``if/then/elseif/else``, ``while/do``,
``for``, ``repeat/until``, bare ``do`` blocks, comments.  Block matching
counts every opener (function/if/for/while/do/repeat) against its closer
(end/until); the ``do`` of ``for ... do`` / ``while ... do`` is consumed by
its opener and is not counted twice.
"""

import argparse
import re
import sys

# ---------------------------------------------------------------------------
# tokens and block matching
# ---------------------------------------------------------------------------

# A word that opens a block, and the word that closes it.
OPENERS = {"function", "if", "for", "while", "do", "repeat"}
# 'then'/'do' after for/while belong to the opener; a bare 'do' opens its own.

FUNC_DEF_RE = re.compile(r"^function\s+(M\.\w+)\s*\(([^)]*)\)", re.M)
STRING_TABLE_RE = re.compile(r"M\.strings\s*=\s*\{(.*?)\n\}", re.S)
QUOTED_RE = re.compile(r"\"([^\"]*)\"")
ENGINE_CALL_RE = re.compile(r"\bolol_(\w+)\s*\(")
FUNC_CALL_RE = re.compile(r"\b(M\.\w+)\s*\(")


def strip_comments(line):
    """Remove a -- comment that is not inside a string."""
    out, in_str = [], False
    i = 0
    while i < len(line):
        c = line[i]
        if c == '"':
            in_str = not in_str
            out.append(c)
        elif c == "-" and i + 1 < len(line) and line[i + 1] == "-" and not in_str:
            break
        else:
            out.append(c)
        i += 1
    return "".join(out)


def split_args(text):
    """Split a call's argument list on top-level commas (nesting aware)."""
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


def call_args(src, open_paren):
    """The argument text of a call whose '(' is at open_paren, and the index
    just past its matching ')'.  Nesting aware, string aware."""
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


# ---------------------------------------------------------------------------
# the script: strings and functions
# ---------------------------------------------------------------------------

class Script:
    def __init__(self, name, src):
        self.name = name
        m = STRING_TABLE_RE.search(src)
        self.strings = QUOTED_RE.findall(m.group(1)) if m else []
        self.src = src
        self.functions = {}          # name -> (param_list, body_start, body_end)
        self._parse_functions()

    def _parse_functions(self):
        """Locate each top-level function and its body span by block matching."""
        src = self.src
        for m in FUNC_DEF_RE.finditer(src):
            name, params = m.group(1), m.group(2)
            # the body starts after the ')' of the header; find its matching end
            body_start = m.end()
            body_end = self._match_end(src, body_start)
            self.functions[name] = ([p.strip() for p in params.split(",") if p.strip()],
                                    body_start, body_end)

    def _match_end(self, src, start):
        """The position of the 'end' that closes the block opened at start.

        Walks the tokens from start, counting openers against closers.  The
        'do' of a 'for'/'while' is consumed by its opener.  Returns the index
        just past that 'end', or len(src) when the block is not closed.
        """
        depth = 0
        i = start
        n = len(src)
        pending_for_while = False
        word_re = re.compile(r"[A-Za-z_]\w*")
        while i < n:
            line_nl = src.find("\n", i)
            line = src[i:] if line_nl < 0 else src[i:line_nl]
            clean = strip_comments(line)
            pos = 0
            for wm in word_re.finditer(clean):
                w = wm.group(0)
                if w in ("for", "while"):
                    depth += 1
                    pending_for_while = True
                elif w == "do":
                    if pending_for_while:
                        pending_for_while = False   # belongs to for/while
                    else:
                        depth += 1                  # bare do block
                elif w in ("function", "if", "repeat"):
                    depth += 1
                    if w == "repeat":
                        pending_for_while = False
                elif w == "end":
                    if depth == 0:
                        abs_pos = i + wm.start()
                        return abs_pos + len(w)
                    depth -= 1
                elif w == "until":
                    if depth > 0:
                        depth -= 1
                # 'then', 'else', 'elseif' do not change the depth
            if line_nl < 0:
                break
            i = line_nl + 1
            pending_for_while = False
        return n

    def body(self, name):
        _params, start, end = self.functions[name]
        return self.src[start:end]


# ---------------------------------------------------------------------------
# stage 2: inlining with literal-argument binding
# ---------------------------------------------------------------------------

class Inliner:
    """Inline subroutine calls, binding literal arguments to parameters.

    Walks a body statement region; on a call to another script function it
    splices that function's body in place (with its parameters bound), up to
    a depth limit and with a recursion guard.  Engine calls and unknown
    arguments are left as they are (recorded, not resolved).
    """

    def __init__(self, script, depth_limit=12):
        self.script = script
        self.depth_limit = depth_limit
        self.events = []        # (kind, detail, context_chain)
        self._inline_count = 0

    def name_of_arg(self, arg):
        """Resolve a string-table argument (literal index) to its name."""
        arg = arg.strip()
        if re.fullmatch(r"-?\d+", arg):
            i = int(arg)
            if 0 <= i < len(self.script.strings):
                return self.script.strings[i]
        return None

    def literal_of_arg(self, arg):
        arg = arg.strip()
        return int(arg) if re.fullmatch(r"-?\d+", arg) else None

    def walk(self, body, bindings, chain, depth):
        """Walk a body region, recording engine calls and inlining script calls."""
        # engine calls: olol_name(args, ctx)
        for m in ENGINE_CALL_RE.finditer(body):
            name = m.group(1)
            arg_text, _ = call_args(body, m.end() - 1)
            args = split_args(arg_text)
            self.events.append(("engine", (name, args), list(chain)))
        # script-function calls: M.name(args)  -> inline
        if depth >= self.depth_limit:
            return
        for m in FUNC_CALL_RE.finditer(body):
            callee = m.group(1)
            if callee not in self.script.functions:
                continue
            if callee in chain:            # recursion guard
                continue
            arg_text, _ = call_args(body, m.end() - 1)
            args = split_args(arg_text)
            params, _s, _e = self.script.functions[callee]
            new_bindings = dict(bindings)
            for p, a in zip(params, args):
                new_bindings[p] = a.strip()
            sub_body = self.script.body(callee)
            self._inline_count += 1
            self.walk(sub_body, new_bindings, chain + [callee], depth + 1)


def inline_script(script):
    """Walk every function of the script as an entry point.

    The engine starts the functions of the script table by their index (the
    trigger of a function), not through a single main -- LEVEL3's main is a
    681-character stub with zero calls to subroutines, while sub_002C and
    f712 carry the real loads.  So each function is a root of the analysis;
    inside a root, calls to other script functions are inlined with their
    literal arguments bound.  A function reached from several roots is walked
    once per root, which is what makes the analysis context-sensitive: the
    same play sees the page state each calling context left behind.
    """
    inl = Inliner(script)
    for entry in sorted(script.functions):
        if entry.endswith(".ret"):
            continue
        inl.walk(script.body(entry), {}, [entry], 0)
    return inl


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--scripts", default="docs/port/scripts")
    ap.add_argument("--script", action="append", default=None)
    ap.add_argument("--dump-events", action="store_true",
                    help="print every engine call the inliner saw, with its chain")
    args = ap.parse_args(argv)

    import os
    names = args.script or sorted(n for n in os.listdir(args.scripts) if n.endswith(".lua"))
    for n in names:
        if args.script and n not in args.script:
            continue
        src = open(os.path.join(args.scripts, n), errors="replace").read()
        sc = Script(n, src)
        inl = inline_script(sc)
        print("=== %s: %d strings, %d functions, %d inlined calls, %d engine events ==="
              % (n, len(sc.strings), len(sc.functions), inl._inline_count, len(inl.events)))
        if args.dump_events:
            for kind, (ename, eargs), chain in inl.events:
                print("  %s(%s)  <- %s" % (ename, ", ".join(eargs), " > ".join(chain)))
    return 0


if __name__ == "__main__":
    sys.exit(main())