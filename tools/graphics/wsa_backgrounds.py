#!/usr/bin/env python3
"""The animations of the game and the background of their scene.

The scripts of the game (the EMC listings) name every animation of the
game: the call `olol_initAnimStruct` names the movie, the index of the
animation, the place of it on the screen, the time between its frames and
the flags of the draw.  The call `olol_loadBitmap` names the background of
the scene: the bitmap of the scene is on the page of the screen from that
moment on, and every animation that is played over it is drawn over that
background.

The place of the background on the screen is named by the call
`olol_copyRegion` that follows the call `olol_loadBitmap`: the region of
the picture of the background is copied to the page of the screen, and the
animation is drawn at its own place on the page.

The flags of the draw say how the movie is drawn (the runtime of the port,
`TIMInterpreter::initAnimStruct` and `WSAMovie_v2::open`):

  * the bit 0x10 of the flags is the mode of the page: the movie is drawn
    into the page of the indices (the deltas of the frames are XORed over
    the picture of the page) when the bit is set, and the movie is decoded
    off-screen and copied into the page (the plot of the figure) when the
    bit is clear;
  * the bits 12 to 15 of the flags are the plot of the copy (the plot 0
    is the plot of the shape: the run of the index 0 is not written).

The flags of the scripts are expressions of the EMC, and the listing of
the scripts prints them as the value of the expression (`tools/script_disasm.py`
evaluates them).

**The background of an animation is the background of the scene it is set
up in: the bitmap that the function which creates the animation loads**
(the ruling of the operator, December 2026).  The script loads the
background of the scene around the creation of the movie -- BUCK1 is
created in sub_03F9, which loads BUCK.CPS, the interior of the hut -- and
it is played from another function, so the bitmap that dominates the play
can be the background of another scene (TAVERN for BUCK1), and the order
of the addresses guesses a third one (PEDESTAL for DRA_FOOT over a
trigger that loads no background at all).  The tool therefore takes, for
every animation that is played, the context of the creation:

  * first the bitmap that the function creating the movie loads itself,
    in the order of the source: this does not depend on the dominators,
    and a branch inside the function does not hide the bitmap from it;
  * then the bitmap that dominates the call of the creation: a subroutine
    that the function calls loads it (DWIGHT4 is created in f80, which
    calls sub_0375, and sub_0375 loads DWIGHT.CPS);
  * then the bitmap that dominates the call that plays it: the trigger
    loads the background around the play (PATRON over TAVERN);
  * and nothing else: the order of the addresses never attributes a
    background, and a movie whose creation and whose play load no bitmap
    has no background, and the pack keeps its raw frames.

The tool builds the flow of the script (the graph of the calls: the jumps
of the code, the calls of the functions and the returns of them) and the
tree of the dominators of it, for the two last steps.

**The game is the arbiter over the code.**  Some pairings are known from
the game but are not in the static code, or the code contradicts them:
KNOWLTK2 lies over KNOWLTK.CPS, yet no script loads KNOWLTK.CPS; SITTING
is created over KING_LAY in LEVEL28, yet in the game it lies over SIT
only.  Those pairings live in `scene_corrections.tsv`, next to the tool
and committed in the repository: the tool applies the corrections over
the table that the code gives, and a correction replaces every row of
the corrected member.

The tool writes the table of the animations:

    script  index  member  x  y  flags  plot  page  background
    canvas_x  canvas_y  canvas_w  canvas_h  ax  ay  level  group

The canvas is the place of the background on the screen: the animation is
drawn over the background at (ax, ay) inside the canvas, and the frame of
the animation is the whole canvas with the animation over it.

The usage:
    python3 tools/graphics/wsa_backgrounds.py --asm docs/port/census/asm \\
        --out docs/port/census/scenes/backgrounds.tsv \\
        --summary docs/port/census/scenes/backgrounds.json
"""

import argparse
import collections
import json
import os
import re
import sys

TOOL_NAME = "tools/graphics/wsa_backgrounds.py"

# The call of the engine: the address, the name of the call and its
# arguments.
CALL_RE = re.compile(r"^([0-9A-F]{4}):\s+[0-9A-F]{4}\s+sysCall\s+\d+\s+;\s+"
                     r"(olol_\w+)\((.*?)\)\s*\[the id")
# A string of the arguments: the name of a member of the game.
STRING_RE = re.compile('"b\'(.*?)\'(?=[,")])')
# The header of a region of the code: the main code or a function.
REGION_MAIN_RE = re.compile(r"^=== the main code of the script: the words (\d+)\.\.(\d+)")
REGION_FUNC_RE = re.compile(r"^=== the function (\d+): the descriptor 0x[0-9A-F]+ "
                             r"at the word (\d+), the code at (\d+)")
# The line of an instruction of the listing.
INSTR_RE = re.compile(r"^([0-9A-F]{4}):\s+[0-9A-F]{4}\s+(\S+)(?:\s+(.*))?$")
# The line of the data of the script (the second word of an instruction of
# two words is printed as the data).
DATA_RE = re.compile(r"^([0-9A-F]{4}):\s+[0-9A-F]{4}\s+\.word\b")
# The label of a place of the code.
LABEL_RE = re.compile(r"^L([0-9A-F]{4}):$")

# The bit of the flags of the draw that says that the movie is drawn into
# the page of the indices (the runtime, TIMInterpreter::initAnimStruct).
FLAG_PAGE = 0x10
# The bits of the flags of the draw that are the plot of the copy.
PLOT_SHIFT = 12
PLOT_MASK = 0xF


def split_args(text):
    """The arguments of a call: the strings are kept in their place."""
    out = []
    current = ""
    in_string = False
    for char in text:
        if char == '"':
            in_string = not in_string
            current += char
            continue
        if char == "," and not in_string:
            out.append(current.strip())
            current = ""
            continue
        current += char
    if current.strip():
        out.append(current.strip())
    return out


def number_of(token):
    """The number of an argument: the question mark is a value the script
    does not know (the value is computed at the run of the script)."""
    if token is None:
        return None
    token = token.strip()
    try:
        return int(token)
    except ValueError:
        return None


def name_of(token):
    """The name of a member of the game: the string of the argument."""
    if token is None:
        return ""
    found = STRING_RE.findall(token)
    return found[0].upper() if found else ""


def placement_of(args):
    """The place of the background on the screen: the region of the picture
    of the background that the script copies to the page of the screen.

    The region is (x1, y1, w, h) of the picture of the background, and it
    is copied to (x2, y2) of the page of the screen.
    """
    def number(index):
        return number_of(args[index]) if len(args) > index else None

    return (number(0), number(1), number(4), number(5), number(2), number(3))


def level_of(name):
    """The level of the script: the name of the script names it."""
    match = re.match(r"^LEVEL(\d+)\.", name)
    return int(match.group(1)) if match else None


class Listing(object):
    """The listing of one script: the regions of the code and the calls."""

    def __init__(self, path):
        self.path = path
        self.name = os.path.basename(path)[:-4]
        self.level = level_of(self.name)
        self.regions = []       # (name, start, end)
        self.instr = {}         # the address: (the mnemonic, the operand)
        self.size = {}          # the address: the size in words
        self.calls = {}         # the address: the call of the engine
        self.labels = {}        # the label: the address
        self._parse()

    def _parse(self):
        with open(self.path, errors="replace") as handle:
            lines = handle.read().splitlines()

        region = None
        for number, line in enumerate(lines):
            match = REGION_MAIN_RE.match(line)
            if match:
                region = ("main", int(match.group(1)), int(match.group(2)) + 1)
                self.regions.append(region)
                continue
            match = REGION_FUNC_RE.match(line)
            if match:
                region = ("function " + match.group(1), int(match.group(3)), None)
                self.regions.append(region)
                continue
            match = LABEL_RE.match(line)
            if match:
                self.labels["L" + match.group(1)] = int(match.group(1), 16)
                continue
            code, sep, comment = line.partition(";")
            match = INSTR_RE.match(code.rstrip())
            if not match:
                continue
            addr = int(match.group(1), 16)
            mnemonic = match.group(2)
            operand = (match.group(3) or "").strip()
            if mnemonic == ".word":
                continue
            self.instr[addr] = (mnemonic, operand)
            # The instruction of two words prints its second word as the
            # data of the script: the size of the instruction in words is
            # the number of the words it takes.
            size = 1
            if number + 1 < len(lines):
                data = DATA_RE.match(lines[number + 1])
                if data and int(data.group(1), 16) == addr + 1:
                    size = 2
            self.size[addr] = size
            match = CALL_RE.match(line)
            if match:
                self.calls[addr] = (match.group(2), split_args(match.group(3)))

        # The end of the region of every function: the start of the next
        # one (the code of the functions follows the code of the main).
        for index, (_, start, end) in enumerate(self.regions):
            if end is None:
                if index + 1 < len(self.regions):
                    end = self.regions[index + 1][1]
                else:
                    end = max(self.instr) + 1 if self.instr else start
                self.regions[index] = (self.regions[index][0], start, end)

    def region_of(self, addr):
        for name, start, end in self.regions:
            if start <= addr < end:
                return (name, start, end)
        return None


def build_flow(listing):
    """The flow of the script: the successors of every instruction.

    The code of the main script and the code of every function are the
    regions of the flow.  A jump to the start of a function is a call (the
    function returns to the instruction after the jump), and the return of
    a function goes back to every place the function is called from.
    """
    instr = listing.instr
    succ = collections.defaultdict(list)
    preds = collections.defaultdict(list)
    region_of = {}
    for name, start, end in listing.regions:
        for addr in instr:
            if start <= addr < end:
                region_of[addr] = name

    starts = dict((start, name) for name, start, _ in listing.regions)

    # The calls: the jump to the start of a function is a call when the
    # instruction before it is the push of the return place.
    calls = {}                # the address of the jump: the continuation
    call_targets = {}         # the name of the function: the continuations
    for addr in sorted(instr):
        mnemonic, operand = instr[addr]
        if mnemonic != "jmp":
            continue
        target = listing.labels.get(operand)
        if target is None:
            continue
        previous = listing.instr.get(addr - 1)
        if previous and previous[0] == "pushRetOrPos" and previous[1] == "1" \
                and target in starts:
            calls[addr] = addr + listing.size[addr]
            call_targets.setdefault(starts[target], []).append(addr + listing.size[addr])

    for addr in sorted(instr):
        mnemonic, operand = instr[addr]
        size = listing.size[addr]
        region = region_of.get(addr)
        out = []
        if mnemonic == "jmp":
            target = listing.labels.get(operand)
            if target is not None:
                out.append(target)
        elif mnemonic.startswith("ifNotJmp"):
            target = listing.labels.get(operand)
            if target is not None:
                out.append(target)
            out.append(addr + size)
        elif mnemonic == "popRetOrPos" and operand == "1":
            # The return of the function: the place of the call.
            name = region
            for continuation in call_targets.get(name, []):
                out.append(continuation)
        else:
            out.append(addr + size)
        succ[addr] = [target for target in out if target in instr]
        for target in succ[addr]:
            preds[target].append(addr)

    roots = [start for _, start, _ in listing.regions]
    return succ, preds, roots, region_of


def dominators(succ, preds, roots):
    """The tree of the dominators of the flow (the algorithm of Cooper,
    Harvey and Kennedy): every node of the tree is the node that every
    path to the node goes through."""
    # The root of the graph is a virtual node: every region of the code
    # is an entry of the graph (the engine starts the functions of the
    # table by their index, and the main code has no index).
    virtual = -1
    graph = dict(succ)
    graph[virtual] = list(roots)
    incoming = collections.defaultdict(list)
    for node, targets in graph.items():
        for target in targets:
            incoming[target].append(node)

    order = []
    seen = set()

    def visit(node):
        stack = [(node, iter(graph.get(node, [])))]
        seen.add(node)
        while stack:
            current, iterator = stack[-1]
            advanced = False
            for target in iterator:
                if target not in seen:
                    seen.add(target)
                    stack.append((target, iter(graph.get(target, []))))
                    advanced = True
                    break
            if not advanced:
                stack.pop()
                order.append(current)

    visit(virtual)

    rpo = list(reversed(order))
    number = dict((node, index) for index, node in enumerate(rpo))
    idom = {virtual: virtual}

    def intersect(a, b):
        while a != b:
            while number[a] > number[b]:
                a = idom[a]
            while number[b] > number[a]:
                b = idom[b]
        return a

    changed = True
    while changed:
        changed = False
        for node in rpo:
            if node == virtual:
                continue
            # Only the predecessors that are known already take part in the
            # step: the dominator of a node is a predecessor of it that is
            # known, and the others are taken into account later.
            sources = [p for p in incoming.get(node, []) if p in idom]
            if not sources:
                continue
            new = sources[0]
            for other in sources[1:]:
                new = intersect(new, other)
            if idom.get(node) != new:
                idom[node] = new
                changed = True
    return idom, number


# The place of the scene-window scene of a level on the page of the screen:
# the picture of the background is copied to (112, 0) and the window of the
# scene is 176 by 120 (the copyRegion of drawScene).  A movie of a scene that
# the script sets up through a computed load is played inside that window, at
# its own place over the picture.
SCENE_WINDOW = (0, 0, 176, 120, 112, 0)


def resolved_scene_loads(lua_path):
    """The .CPS names that the scripts of a level load through a computed index.

    The disassembly of a script prints a computed loadBitmap index as ``?``
    (``olol_loadBitmap(?, 2)``): the name of the picture is not in the
    listing.  The LUA of the same script keeps the call sites of every
    subroutine, and the first argument of a call site is a literal, so the
    index inside the subroutine is that literal (the resolver of the creation
    context).  This returns the set of the .CPS names those computed loads
    name -- the backgrounds of the scene-window scenes of the level (CHIEF.CPS
    and WDR.CPS of level 11, BRIDGE.CPS of level 24).
    """
    if not lua_path or not os.path.exists(lua_path):
        return set()
    try:
        src = open(lua_path, errors="replace").read()
    except OSError:
        return set()
    block = re.search(r"M\.strings\s*=\s*\{(.*?)\n\}", src, re.S)
    if not block:
        return set()
    strings = re.findall(r"\"([^\"]*)\"", block.group(1))
    lines = src.splitlines()
    # The functions that load through a computed index: loadBitmap(<a name>).
    computed = []
    current = None
    for line in lines:
        head = re.search(r"function (M\.\w+)\(", line)
        if head:
            current = head.group(1)
        if current and re.search(r"loadBitmap\(\s*[A-Za-z_]", line):
            computed.append(current)
    resolved = set()
    for name in computed:
        for line in lines:
            site = re.search(re.escape(name) + r"\(([^)]*)\)", line)
            if not site or "function " in line:
                continue
            arg = site.group(1).split(",")[0].strip()
            if not re.fullmatch(r"-?\d+", arg):
                continue
            index = int(arg)
            if 0 <= index < len(strings) and strings[index].upper().endswith(".CPS"):
                resolved.add(strings[index].upper())
    return resolved


def _in_scene_window(x, y):
    """Whether the place of a creation is inside of the window of the scene.

    The scene-window scenes of a level are set up at the place of the window
    (112, 0) and 176 by 120: a movie of such a scene is created inside of it
    (112 <= x < 288, 0 <= y < 120).  A movie created outside of it (at 0, 0 --
    a picture of the whole screen, an effect, a cinematic) is not a scene of
    the window, and the computed picture of the level is not its background.
    """
    return (x is not None and y is not None
            and 112 <= x < 288 and 0 <= y < 120)


def computed_background(member, resolved):
    """The background of a movie from the computed loads of its level.

    A scene-window scene of a level loads its picture through a computed
    index, and the movie of the scene is named like that picture: CHIEF1 is
    played over CHIEF.CPS, WDRHUT2 over WDRHUT.CPS, BRIDGE1 over BRIDGE.CPS.
    The background of a movie that the script gives no picture to is the
    picture of the level whose name is the longest prefix of the movie and
    whose rest is a short state suffix (digits and at most one letter).  The
    movie is played inside the scene window, at its own place over the
    picture.
    """
    base_member = member[:-4] if member.upper().endswith(".WSA") else member
    best = None
    for name in resolved:
        base = name[:-4]
        if not base or not base_member.upper().startswith(base):
            continue
        tail = base_member[len(base):]
        if not re.fullmatch(r"[0-9]*[A-Za-z]?", tail):
            continue
        if best is None or len(base) > len(best):
            best = base
    if best is None:
        return None, None
    return best + ".CPS", SCENE_WINDOW


def analyse_script(path, lua_dir=None):
    """The animations of one script and the background of every one of them."""
    listing = Listing(path)
    # The pictures that the computed loads of this level name (the scene
    # window scenes the disassembly does not name).
    resolved = set()
    if lua_dir:
        resolved = resolved_scene_loads(
            os.path.join(lua_dir, listing.name + ".lua"))
    succ, preds, roots, region_of = build_flow(listing)
    idom, number = dominators(succ, preds, roots)

    # The chain of the dominators of a node: the nearest one is the first.
    def chain(node):
        out = []
        seen = set()
        while node is not None and node >= 0 and node not in seen:
            seen.add(node)
            out.append(node)
            node = idom.get(node)
        return out

    # The calls of the engine, by the address.
    calls = listing.calls

    # The background of the moment, in the order of the addresses: the
    # bitmap that the script loaded last and the region of its picture
    # that the script copied to the page of the screen.  The functions of
    # the table of the script are started by the engine (the trigger of
    # the function), and the flow of the code does not tell what the page
    # holds when the engine starts them: the order of the addresses is
    # the best that the listing can say about them.
    linear = {}
    member = ""
    page = None
    canvas = None
    for addr in sorted(calls):
        name, args = calls[addr]
        if name == "olol_loadBitmap":
            member = name_of(args[0]) if args else ""
            page = number_of(args[1]) if len(args) > 1 else None
            # The bitmap of the page of the screen is the background
            # itself: the picture is on the screen, and the size of it is
            # the size of the picture of the bitmap.
            if page == 0:
                canvas = (0, 0, None, None, 0, 0)
        elif name == "olol_copyRegion":
            src = number_of(args[6]) if len(args) > 6 else None
            dst = number_of(args[7]) if len(args) > 7 else None
            if dst == 0:
                place = placement_of(args)
                # The picture of the background is copied from its top left
                # corner: a copy of another part of the page is the copy
                # of the window of the scene, not the background.
                if place[0] == 0 and place[1] == 0:
                    canvas = place
        linear[addr] = (member, canvas)

    # The background of a node: the bitmap that dominates it, and the
    # region of the picture of the bitmap that the script copied to the
    # page of the screen.
    def background_of(node):
        # The chain of the dominators is walked from the root of the flow
        # to the node: the state of the page is the state of the last
        # bitmap that the script loaded, and the region of the picture of
        # the bitmap that the script copied to the page of the screen.
        member = ""
        page = None
        canvas = None
        for node_id in reversed(chain(node)):
            call = calls.get(node_id)
            if call is None:
                continue
            name, args = call
            if name == "olol_loadBitmap":
                member = name_of(args[0]) if args else ""
                page = number_of(args[1]) if len(args) > 1 else None
                # The bitmap of the page of the screen is the background
                # itself: the picture is on the screen, and the size of
                # it is the size of the picture of the bitmap.
                if page == 0:
                    canvas = (0, 0, None, None, 0, 0)
            elif name == "olol_copyRegion":
                src = number_of(args[6]) if len(args) > 6 else None
                dst = number_of(args[7]) if len(args) > 7 else None
                if dst == 0:
                    place = placement_of(args)
                    # The picture of the background is copied from its top
                    # left corner: a copy of another part of the page is
                    # the copy of the window of the scene, not the
                    # background.
                    if place[0] == 0 and place[1] == 0:
                        canvas = place
        return member, canvas

    # The background of the context of a creation: the bitmap that the
    # function containing `addr` loaded last before that address, in the
    # order of the source.  This is the background that the scene is set
    # up with: the part of the code that creates the movie is the part
    # that loads the background of its scene.  It does not depend on the
    # dominators (a branch inside the function would hide the bitmap from
    # the dominator chain, which is why BUCK1 came out over TAVERN), and
    # it does not leak the background of a neighbouring function the way
    # the order of all the addresses does (PEDESTAL for DRA_FOOT): a
    # function that loads no bitmap (PORTCLLS in f621, the pedestal of
    # DRA_FOOT in f255) loads no background, and its movie stays raw.
    def region_background_of(addr):
        region = listing.region_of(addr)
        if region is None:
            return ("", None)
        _name, start, end = region
        member = ""
        canvas = None
        for a in sorted(calls):
            if a < start:
                continue
            if a >= addr:
                break
            name, args = calls[a]
            if name == "olol_loadBitmap":
                member = name_of(args[0]) if args else ""
                page = number_of(args[1]) if len(args) > 1 else None
                if page == 0:
                    canvas = (0, 0, None, None, 0, 0)
            elif name == "olol_copyRegion":
                dst = number_of(args[7]) if len(args) > 7 else None
                if dst == 0:
                    place = placement_of(args)
                    if place[0] == 0 and place[1] == 0:
                        canvas = place
        return member, canvas

    # The animation of an index: the call that created it.
    created = {}
    for addr, (name, args) in sorted(calls.items()):
        if name != "olol_initAnimStruct" or not args:
            continue
        member = name_of(args[0])
        if not member:
            continue
        index = number_of(args[1])
        created.setdefault(index, []).append({
            "address": addr,
            "member": member + ".WSA",
            "index": index,
            "x": number_of(args[2]),
            "y": number_of(args[3]),
            "delay": number_of(args[4]),
            "flags": number_of(args[5]),
        })

    rows = []
    problems = []

    for addr, (name, args) in sorted(calls.items()):
        if name not in ("olol_startBackgroundAnimation", "olol_playAnimationPart"):
            continue
        index = number_of(args[0]) if args else None
        if index is None:
            continue
        # The animation that is played: the creation of it that dominates
        # the call, or the nearest one of the index.
        dominators_of_index = [item for item in chain(addr)
                               if item in [c["address"] for c in created.get(index, [])]]
        chosen = None
        if dominators_of_index:
            chosen = created[index][[c["address"] for c in created[index]]
                                    .index(dominators_of_index[0])]
        elif created.get(index):
            chosen = created[index][-1]
            problems.append("the animation %d is played at %04X but the "
                            "creation of it does not dominate the call"
                            % (index, addr))
        if chosen is None:
            problems.append("the animation %d is played at %04X but it is "
                            "not created" % (index, addr))
            continue

        # The background of the page when the animation is played: the
        # bitmap that dominates the call that plays it.  When the flow of
        # the code does not tell it (the engine starts the functions of
        # the table of the script, and the flow of the code of a level is
        # a loop), the background of the creation of the animation is the
        # background of the scene: the part of the code that creates the
        # animation is the part that loads the background of the scene.
        # The root of the matter (the ruling of the operator): the
        # background of an animation is the background of the scene it is
        # SET UP in -- the bitmap that the function creating it loads, in
        # the order of the source.  Not the bitmap that dominates the call
        # that plays it (BUCK1 is created in sub_03F9, which loads BUCK.CPS,
        # the interior of the hut, and is played from sub_03AA, whose
        # dominator points at TAVERN), and not a guess by the order of the
        # addresses (PEDESTAL for DRA_FOOT, over a trigger that loads
        # nothing).  region_background_of walks the per-function context of
        # the creation: it does not depend on the dominators (a branch
        # inside the function hides the bitmap from the dominator chain),
        # and it does not leak the background of a neighbouring function.
        # A function that loads no bitmap (PORTCLLS in f621, the pedestal of
        # DRA_FOOT in f255) loads no background, and its movie stays raw.
        created_member, created_canvas = region_background_of(chosen["address"])
        member, canvas = created_member, created_canvas
        how = "created"
        if not member:
            # The function that creates the movie loads no bitmap of its
            # own, but a subroutine it calls does: DWIGHT4 is created in
            # f80, which calls sub_0375 (line 2443), and sub_0375 loads
            # DWIGHT.CPS before the creation.  The dominator of the
            # creation walks that call and finds the bitmap.
            member, canvas = background_of(chosen["address"])
            how = "created-dom"
        if not member:
            # Neither the creation nor anything dominating it loads a
            # bitmap: the background is loaded around the play, by the
            # trigger that dominates the play (PATRON over TAVERN).  This
            # is the dominator of the play, not the order of the
            # addresses: it never guesses a bitmap that no code on the
            # path loaded.
            member, canvas = background_of(addr)
            how = "dominator"
        if not member and resolved and _in_scene_window(chosen["x"], chosen["y"]):
            # Neither the creation nor the play loads a picture of its own:
            # the movie is a scene-window scene of the level, and the script
            # loads its picture through a computed index (the resolver of the
            # call sites names it).  A movie created outside of the window is
            # not a scene of it, and keeps no picture of the level.
            member, canvas = computed_background(chosen["member"], resolved)
            how = "computed"
        if not canvas:
            # The place of the background on the screen is not in the flow
            # of the code that dominates the call: the order of the
            # addresses knows it.  This only fills in the geometry (canvas)
            # of the background that is already attributed -- it never
            # attributes a background of its own.
            for other_member, other_canvas in (linear.get(addr, ("", None)),
                                               linear.get(chosen["address"], ("", None))):
                if other_canvas and other_member == member:
                    canvas = other_canvas
                    break
        flags = chosen["flags"]
        row = {
            "script": listing.name,
            "index": index,
            "member": chosen["member"],
            "x": chosen["x"],
            "y": chosen["y"],
            "flags": flags,
            "plot": ((flags >> PLOT_SHIFT) & PLOT_MASK) if flags is not None else None,
            "page": bool(flags & FLAG_PAGE) if flags is not None else None,
            "background": member,
            "canvas": canvas,
            "level": listing.level,
            "call": name,
            "address": addr,
            "how": how,
            "background_created": created_member,
            "canvas_created": created_canvas,
        }
        if created_member != member and how != "computed":
            # The computed background of a scene-window scene is not loaded by
            # the function that creates the movie (the script loads it through
            # a computed index), so the creation and the play do not agree on
            # a literal picture: that is the design of the scene, not a fault.
            problems.append("the animation %s is played at %04X over %s but "
                            "it is created over %s" %
                            (row["member"], addr, member or "nothing",
                             created_member or "nothing"))
        # The place of the animation has to be inside the canvas of the
        # background: the animation is drawn over the background.
        if canvas and row["x"] is not None and row["y"] is not None:
            sx, sy, cw, ch, dx, dy = canvas
            if cw is not None and ch is not None and dx is not None and dy is not None:
                if not (dx <= row["x"] < dx + cw and dy <= row["y"] < dy + ch):
                    problems.append("the animation %s is played at %04X at "
                                    "(%s, %s), which is outside of the "
                                    "background %s" %
                                    (row["member"], addr, row["x"], row["y"],
                                     member))
        rows.append(row)

    # The rows of the creation: the movies that the scripts create but
    # that the table of the plays does not hold -- the slot of the play of
    # a movie was taken in the table by another movie of the same slot
    # (the listing of the level 12 creates three movies of the slot 0 in a
    # row), or the TIM of the game plays the movie.  The creation is the
    # moment the scene is set up: its context gives the movie the
    # background of its scene, and the pack bakes the composite of the
    # scene for it.  Only the movies whose creation loads a background are
    # candidates: the rest stays raw and is not a row of the table.
    orphan_rows = []
    seen_orphans = set()
    for index in sorted(created):
        for made in created[index]:
            orphan_member = made["member"]
            orphan_addr = made["address"]
            orphan_bg, orphan_canvas = region_background_of(orphan_addr)
            orphan_how = "creation"
            if not orphan_bg:
                orphan_bg, orphan_canvas = background_of(orphan_addr)
                orphan_how = "creation-dom"
            if not orphan_bg and resolved and _in_scene_window(made["x"], made["y"]):
                # The creation loads no picture of its own: the movie is a
                # scene-window scene of the level, loaded through a computed
                # index (the resolver of the call sites names it).  A movie
                # created outside of the window is not a scene of it.
                orphan_bg, orphan_canvas = computed_background(orphan_member, resolved)
                orphan_how = "computed"
            if not orphan_bg:
                continue
            if orphan_canvas is None:
                orphan_canvas = (0, 0, None, None, 0, 0)
            key = (orphan_member, orphan_bg, made["x"], made["y"])
            if key in seen_orphans:
                continue
            seen_orphans.add(key)
            orphan_flags = made["flags"]
            orphan_rows.append({
                "script": listing.name,
                "index": index,
                "member": orphan_member,
                "x": made["x"],
                "y": made["y"],
                "flags": orphan_flags,
                "plot": ((orphan_flags >> PLOT_SHIFT) & PLOT_MASK)
                        if orphan_flags is not None else None,
                "page": bool(orphan_flags & FLAG_PAGE)
                        if orphan_flags is not None else None,
                "background": orphan_bg,
                "canvas": orphan_canvas,
                "level": listing.level,
                "call": "(creation)",
                "address": orphan_addr,
                "how": orphan_how,
                "background_created": orphan_bg,
                "canvas_created": orphan_canvas,
            })
    return rows, problems, orphan_rows


# The game-verified corrections of the scene table: the pairings that the
# game knows but the static code does not give, or gives falsely.  The
# file is committed next to the tool; every correction replaces every row
# of the corrected member.
CORRECTIONS_NAME = "scene_corrections.tsv"


def read_corrections(path):
    """The corrections of the scene table: member, background, x, y, note.

    An empty background deletes the rows of the member (the movie stays
    raw).  An empty x or y keeps the place that the code gave.
    """
    if not path or not os.path.exists(path):
        return []
    corrections = []
    header = None
    with open(path) as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            fields = [f.strip() for f in line.split("\t")]
            if header is None:
                header = fields
                continue
            entry = dict(zip(header, fields + [""] * len(header)))
            if not entry.get("member"):
                continue
            if len(fields) != len(header):
                print("WARNING: the correction of %s has %d fields and the "
                      "header has %d -- the row is skipped"
                      % (fields[0], len(fields), len(header)), file=sys.stderr)
                continue
            def opt_int(name):
                raw = entry.get(name, "")
                try:
                    return int(raw) if raw else None
                except ValueError:
                    print("WARNING: the correction of %s: %s is not a number "
                          "(%r) -- taken as empty" % (entry["member"], name, raw),
                          file=sys.stderr)
                    return None
            corrections.append({
                "member": entry["member"],
                "background": entry.get("background", ""),
                "x": opt_int("x"),
                "y": opt_int("y"),
                "bg_src_x": opt_int("bg_src_x"),
                "bg_src_y": opt_int("bg_src_y"),
                "bg_w": opt_int("bg_w"),
                "bg_h": opt_int("bg_h"),
                "bg_dst_x": opt_int("bg_dst_x"),
                "bg_dst_y": opt_int("bg_dst_y"),
                "note": entry.get("note", ""),
            })
    return corrections


def apply_corrections(rows, corrections):
    """The corrections over the rows that the code gave.

    Every correction deletes the rows of the corrected member and writes
    one row of the correction: the place of the code when the correction
    does not name one, and the canvas of the whole screen, so that the
    animation is anchored at its own place over the background.
    """
    applied = []
    for correction in corrections:
        member = correction["member"]
        background = correction["background"]
        member_rows = [row for row in rows if row["member"] == member]
        rows = [row for row in rows if row["member"] != member]
        if not background:
            applied.append("%s: corrected to no background, %d rows of the "
                           "code removed" % (member, len(member_rows)))
            continue
        rep_row = member_rows[0] if member_rows else None
        x = correction["x"] if correction["x"] is not None else (rep_row["x"] if rep_row else None)
        y = correction["y"] if correction["y"] is not None else (rep_row["y"] if rep_row else None)
        # The picture of the background of the scene: a CPS of the game can
        # be a sheet of several pictures, and the script of the scene cuts
        # the piece of it that it puts on the screen (the copyRegion of the
        # scene).  The correction names that piece when the background is a
        # sheet; without it the builder bakes the whole sheet.
        if correction.get("bg_w") and correction.get("bg_h"):
            canvas = (correction.get("bg_src_x") or 0,
                      correction.get("bg_src_y") or 0,
                      correction["bg_w"], correction["bg_h"],
                      correction.get("bg_dst_x") or 0,
                      correction.get("bg_dst_y") or 0)
        else:
            canvas = (0, 0, None, None, 0, 0)
        rows.append({
            "script": rep_row["script"] if rep_row else "",
            "index": rep_row["index"] if rep_row else None,
            "member": member,
            "x": x,
            "y": y,
            "flags": rep_row["flags"] if rep_row else None,
            "plot": rep_row["plot"] if rep_row else None,
            "page": rep_row["page"] if rep_row else None,
            "background": background,
            "canvas": canvas,
            "level": rep_row["level"] if rep_row else None,
            "call": rep_row["call"] if rep_row else "",
            "address": rep_row["address"] if rep_row else None,
            "how": "correction",
            "background_created": "",
            "canvas_created": None,
        })
        applied.append("%s: corrected over %s at (%s, %s), %d rows of the "
                       "code replaced" % (member, background, x, y,
                                          len(member_rows)))
    return rows, applied


# The size of the screen of the game: the composite of a scene of the
# cinematics is the whole frame of the screen.
SCREEN_W = 320
SCREEN_H = 200


def read_member_offsets(path):
    """The offset of the header of every member of the pack.

    The place of the movie on the screen is the place of the instruction
    plus the offset of the header of the member (the runtime,
    WSAMovie_v2::displayFrame).  The manifest of the pack holds the offset
    of every member.
    """
    offsets = {}
    if not path or not os.path.exists(path):
        return offsets
    with open(path, "r", encoding="latin-1") as handle:
        header = handle.readline().rstrip("\n").split("\t")
        column = dict((name, number) for number, name in enumerate(header))
        if "member" not in column or "x_add" not in column:
            return offsets
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(header):
                continue
            member = row[column["member"]].upper()
            if not member or member in offsets:
                continue
            try:
                offsets[member] = (int(row[column["x_add"]]),
                                    int(row[column["y_add"]]))
            except ValueError:
                offsets[member] = (0, 0)
    return offsets


def read_index_offsets(path):
    """The offset of the header of every member out of the index of the
    graphics: the manifest of the pack is made after the table of the scenes
    (the pipeline of the build removes the pack before the assets), and the
    index of the previous build holds the geometry of every movie."""
    offsets = {}
    if not path or not os.path.exists(path):
        return offsets
    try:
        with open(path, "r", encoding="latin-1") as handle:
            document = json.load(handle)
    except ValueError:
        return offsets
    for name, entry in document.get("animations", {}).items():
        offsets[name.upper()] = (entry.get("x_add", 0), entry.get("y_add", 0))
    return offsets


def tim_rows(tim_path, manifest_path, index_path=None):
    """The rows of the scenes of the cinematics of the TIM.

    The intro and the prologue of the game are the cinematics of the TIM
    (LOLINTRO.TIM and LOLFINAL.TIM): the opcode 0x02 of the TIM opens the
    movie of a scene, and the flag 0x04 of its flags names the background of
    the scene (the bitmap of the same name is the background of the full
    screen).  The pack holds the composite of the scene: the background of
    the screen with the frames of the movie over it.

    The place of the movie is the place of the instruction of the TIM (a
    place of -1 is the place 0) plus the offset of the header of the member
    (the runtime, TIMInterpreter::initAnimStruct and
    WSAMovie_v2::displayFrame).
    """
    import tim_blocks

    blocks = tim_blocks.load_blocks(tim_path)
    # The offsets of the members: the manifest of the pack when it is there,
    # and the index of the graphics of the previous build when it is not (the
    # pipeline of the build makes the table of the scenes before the pack).
    offsets = read_index_offsets(index_path)
    offsets.update(read_member_offsets(manifest_path))
    rows = []
    for wsa in sorted(blocks):
        block = blocks[wsa]
        background = block.get("cps")
        if not background:
            continue
        x = block.get("x", 0)
        y = block.get("y", 0)
        if x == -1:
            x = 0
        if y == -1:
            y = 0
        x_add, y_add = offsets.get(wsa, (0, 0))
        flags = block.get("flags", 0)
        rows.append({
            "script": block.get("tim", ""),
            "index": block.get("slot", 0),
            "member": wsa,
            "x": x + x_add,
            "y": y + y_add,
            "flags": flags,
            "plot": (flags >> PLOT_SHIFT) & PLOT_MASK,
            # The pack holds the composite of the scene and not the deltas
            # of the frames of the movie: the scene is a composite.
            "page": False,
            "background": background,
            "canvas": (0, 0, SCREEN_W, SCREEN_H, 0, 0),
            "level": block.get("tim", ""),
            "call": "",
            "address": "",
            "how": "the cinematics of the TIM",
        })
    return rows


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--asm", required=True,
                        help="the folder with the listings of the scripts")
    parser.add_argument("--tim", default=None,
                        help="the data of the cinematics of the TIM "
                             "(port/data/tim.json): the rows of the scenes "
                             "of the intro and of the prologue")
    parser.add_argument("--manifest", default=None,
                        help="the manifest of the pack: the offset of the "
                             "header of every member (the place of the "
                             "movie on the screen)")
    parser.add_argument("--out", required=True,
                        help="the file with the table of the animations")
    parser.add_argument("--index", default="port/data/graphics-index.json",
                        help="the index of the graphics: the offsets of the "
                             "members when the manifest of the pack is not "
                             "there (the pipeline makes the table of the "
                             "scenes before the pack)")
    parser.add_argument("--tim-out", default=None,
                        help="the file with the table of the cinematics of the "
                             "TIM (default: cinematics.tsv next to --out)")
    parser.add_argument("--summary", default=None,
                        help="the file with the summary of the table")
    parser.add_argument("--corrections", default=None,
                        help="the file of the game-verified corrections "
                             "(default: scene_corrections.tsv next to the tool)")
    parser.add_argument("--lua", default="docs/port/scripts",
                        help="the folder with the converted LUA scripts: the "
                             "computed loadBitmap indices the disassembly "
                             "prints as ? are resolved through the call sites "
                             "of the LUA (the scene-window scenes of a level)")
    args = parser.parse_args(argv)

    rows = []
    orphans = []
    problems = []
    for name in sorted(os.listdir(args.asm)):
        if not name.endswith(".asm"):
            continue
        found, issues, orphan = analyse_script(os.path.join(args.asm, name),
                                               lua_dir=args.lua)
        rows.extend(found)
        orphans.extend(orphan)
        problems.extend("%s: %s" % (name[:-4], issue) for issue in issues)

    # The movies that the table of the plays does not hold get the row of
    # their creation: the scene of the creation is the scene of the movie.
    played = set(row["member"] for row in rows)
    for orphan in orphans:
        if orphan["member"] not in played:
            rows.append(orphan)

    # The game is the arbiter over the code: the corrections of the scene
    # table are applied over the rows that the code gave.
    corrections_path = args.corrections
    if corrections_path is None:
        corrections_path = os.path.join(
            os.path.dirname(os.path.abspath(__file__)), CORRECTIONS_NAME)
    rows, corrections_applied = apply_corrections(
        rows, read_corrections(corrections_path))

    # The scenes of the cinematics of the TIM: the intro and the prologue of
    # the game are the cinematics of the TIM, and the pack holds the
    # composite of their scenes.
    # The scenes of the cinematics of the TIM (the intro and the prologue):
    # the rows go to a table of their own.  The table of the scenes of the
    # scripts is read by the baker of the pack
    # (tools/graphics/build_pack_colours.py), and a row of the cinematics
    # there is not a scene of the script: the baker took the movies of the
    # cinematics for the composites of a scene, moved the palettes of the
    # pack and dropped a frame of every member (the report of the operator
    # of the 15th of December).  The index of the graphics reads both
    # tables (tools/graphics/build_port_data.py --scenes-extra).
    cinematics = []
    if args.tim:
        cinematics = tim_rows(args.tim, args.manifest, args.index)
        print("the rows of the cinematics of the TIM: %d" % len(cinematics),
              file=sys.stderr)

    header = ["script", "index", "member", "x", "y", "flags", "plot", "page",
              "background", "bg_x", "bg_y", "bg_w", "bg_h", "bg_src_x",
              "bg_src_y", "bg_dst_x", "bg_dst_y", "ax", "ay", "level", "group",
              "call", "address", "how"]
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    with open(args.out, "w") as handle:
        handle.write("\t".join(header) + "\n")
        for row in rows:
            canvas = row["canvas"]
            sx, sy, cw, ch, dx, dy = canvas if canvas else (None,) * 6
            # The place of the background on the screen: the picture of the
            # background is copied to (dx, dy) of the page, and the region
            # of the picture that is copied starts at (sx, sy).
            bx = dx - sx if (dx is not None and sx is not None) else None
            by = dy - sy if (dy is not None and sy is not None) else None
            ax = row["x"] - bx if (bx is not None and row["x"] is not None) else None
            ay = row["y"] - by if (by is not None and row["y"] is not None) else None
            group = "%s/%s" % (row["level"], row["background"]) if row["background"] else ""
            handle.write("\t".join("" if v is None else str(v) for v in [
                row["script"], row["index"], row["member"], row["x"], row["y"],
                row["flags"], row["plot"], row["page"], row["background"],
                bx, by, cw, ch, sx, sy, dx, dy, ax, ay, row["level"], group,
                row["call"], row["address"], row["how"],
            ]) + "\n")

    # The table of the cinematics of the TIM: the table of their own (the
    # baker of the pack reads the table of the scripts and not this one).
    tim_out = args.tim_out
    if tim_out is None and args.out:
        tim_out = os.path.join(os.path.dirname(os.path.abspath(args.out)),
                               "cinematics.tsv")
    if tim_out and args.tim:
        os.makedirs(os.path.dirname(os.path.abspath(tim_out)), exist_ok=True)
        with open(tim_out, "w") as handle:
            handle.write("\t".join(header) + "\n")
            for row in cinematics:
                canvas = row["canvas"]
                sx, sy, cw, ch, dx, dy = canvas if canvas else (None,) * 6
                bx = dx - sx if (dx is not None and sx is not None) else None
                by = dy - sy if (dy is not None and sy is not None) else None
                ax = row["x"] - bx if (bx is not None and row["x"] is not None) else None
                ay = row["y"] - by if (by is not None and row["y"] is not None) else None
                group = "%s/%s" % (row["level"], row["background"]) if row["background"] else ""
                handle.write("\t".join("" if v is None else str(v) for v in [
                    row["script"], row["index"], row["member"], row["x"], row["y"],
                    row["flags"], row["plot"], row["page"], row["background"],
                    bx, by, cw, ch, sx, sy, dx, dy, ax, ay, row["level"], group,
                    row["call"], row["address"], row["how"],
                ]) + "\n")
        print("the table of the cinematics: %s" % tim_out, file=sys.stderr)

    # The groups of the background: every animation of a group is played
    # over the same background.
    groups = collections.OrderedDict()
    for row in rows:
        if not row["background"]:
            continue
        key = (row["level"], row["background"], row["canvas"])
        group = groups.setdefault(key, {"members": [], "rows": 0})
        if row["member"] not in group["members"]:
            group["members"].append(row["member"])
        group["rows"] += 1

    members = sorted(set(row["member"] for row in rows))
    with_background = sorted(set(row["member"] for row in rows if row["background"]))
    page_movies = sorted(set(row["member"] for row in rows if row["page"]))
    summary = {
        "tool": TOOL_NAME,
        "scripts": len([n for n in os.listdir(args.asm) if n.endswith(".asm")]),
        "rows": len(rows),
        "members": len(members),
        "members_with_background": len(with_background),
        "members_in_page_mode": len(page_movies),
        "groups": {},
        "problems": problems,
        "corrections": corrections_applied,
    }
    for key, group in groups.items():
        group["members"].sort()
        summary["groups"]["%s/%s" % (key[0], key[1])] = {
            "background": key[1],
            "placement": key[2],
            "members": group["members"],
            "rows": group["rows"],
        }

    if args.summary:
        with open(args.summary, "w") as handle:
            json.dump(summary, handle, indent=1, sort_keys=True)
            handle.write("\n")

    print("the scripts: %d" % summary["scripts"])
    print("the animations that are played: %d rows, %d movies" % (len(rows), len(members)))
    print("the movies over a background: %d" % len(with_background))
    print("the movies that the scripts draw into the page: %d" % len(page_movies))
    print("the groups of the background: %d" % len(groups))
    for key in sorted(summary["groups"]):
        group = summary["groups"][key]
        print("  %-26s %-16s %s" % (key, group["background"],
                                    ", ".join(group["members"])))
    for line in corrections_applied:
        print("CORRECTION: %s" % line)
    for problem in problems:
        print("PROBLEM: %s" % problem)
    print("the table: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())