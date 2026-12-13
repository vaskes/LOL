#!/usr/bin/env python3
"""The monsters that the scripts of the game really spawn (the wave W42.18).

The scripts of the game spawn a monster with the call olol_initMonster: the
call carries the type of the monster and the four groups of its equipment.
The engine of 1994 draws the monster and then the equipment of every slot
over it, so the picture of a monster depends on the groups of the equipment
of its slots.

This tool reads the code of every script of the CD and writes the table of
the spawns of the game: the script, the place of the call, the type of the
monster, the member of the pack (the file SHP) and the four groups of the
equipment.  The table is the source of the keys of the pictures of the pack:
the pack holds the picture of every subclass of the monster that the game
spawns and not the whole tree of the combinations of the equipment.

The rules of the engine of 1994, as the port mirrors them:

  * the arguments of a call are pushed in the reverse order, so the first
    argument of the call is the value that was pushed last;
  * the arguments of olol_initMonster are the x, the y, the z, the facing,
    the type of the monster, the flags, the mode and then the four groups of
    the equipment (the group 0 is no equipment);
  * the type of the monster names its properties: the properties hold the
    slot of the shapes of the monster (olol_loadMonsterProperties), and the
    slot names the member of the pack (olol_loadMonsterShapes);
  * the engine draws the equipment of the slots in the order of the slots and
    stops at the first slot without equipment; a group that the monster does
    not hold is drawn as nothing;
  * the picture of a subclass is named by the list of the groups of the
    equipment in the order of their last draw: the equipment of a group that
    is in two slots is drawn twice and the second draw is the one that is
    seen.

The script chooses the equipment of a monster at the run time: the slots of
the frame hold the values that the branches of the script write into them,
so the tool keeps every value that a slot can hold and writes every key
that the game can draw.

The main code of the script of a level is the template of the spawn: it
takes the arguments of the monster from the frame of the function and spawns
it.  The callers of the template are the places where the script pushes the
arguments and jumps to the main code, so the tool resolves the template
through them: the arguments of the frame (pushBPAdd) and the slots of the
caller (pushBPNeg) are the values that the caller pushed before the call.
"""

import argparse
import collections
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.dirname(HERE))

import script_api            # noqa: E402
import script_disasm as dis  # noqa: E402

# The number of the arguments of the calls of the engine that this tool
# reads.  The table of the engine counts the arguments that the body of the
# call reads with stackPos; the body of olol_initMonster reads four more of
# them with safeStackPos: the groups of the equipment.
ARITY = {"olol_initMonster": 11,
         "olol_loadMonsterShapes": 3,
         "olol_loadMonsterProperties": 42}

# the place of the arguments of the call olol_initMonster
ARG_TYPE = 4
ARG_FLAGS = 5
ARG_MODE = 6
ARG_EQUIPMENT = 7

# the number of the arguments of the template of the spawn (the main code of
# the script of a level): the x, the y, the z, the facing, the type, the
# flags, the mode and the group of the equipment of the first slot
TEMPLATE_ARGS = 8

# the opcodes of the EMC that change the stack (the port:
# lolcore/game/script/script.h, the table of the opcodes of the interpreter)
OP_PUSH = dis.OP_PUSH
OP_ADDSP = dis.OP_ADDSP
OP_SUBSP = dis.OP_SUBSP
OP_SYSCALL = dis.OP_SYSCALL
OP_POP = dis.OP_POP
OP_PUSHREG = dis.OP_PUSHREG
OP_JMP = dis.OP_JMP


def simulate(script, region, arities, frame=None):
    """The arguments of the calls of a region.

    The stack of the function is simulated.  The value of an argument that
    the call did not push is None, and the value of an argument that the
    code pushed but that the tool cannot resolve is None too: the caller
    tells them apart by the depth of the stack.

    Every value of the stack keeps the values that it can hold: the script
    writes the slots of the frame in the branches of its code, so a slot
    holds a value per branch.

    The frame is the frame of the caller of the region: the arguments of the
    call (pushBPAdd) and the slots of the caller (pushBPNeg).
    """
    stack = []
    slots = {}
    history = collections.defaultdict(set)
    calls = {}
    setups = {}
    addr = region["start"]
    while addr < region["end"]:
        item = script.instructions.get(addr)
        if item is None:
            break
        opcode, param, form, size = item
        if opcode in OP_PUSH:
            stack.append((param, None))
        elif opcode == OP_ADDSP:
            for _ in range(param):
                if stack:
                    stack.pop()
        elif opcode == OP_SUBSP:
            for _ in range(param):
                stack.append((None, None))
        elif opcode in OP_POP:
            value = stack.pop()[0] if stack else None
            if opcode in (10, 11) and value is not None:
                slots[param] = value
                history[param].add(value)
        elif opcode in OP_PUSHREG:
            if opcode == 5:
                stack.append((None, None))
            elif opcode == 6:
                # a slot of the caller of the function
                if frame is None:
                    value = slots.get(param)
                    alts = set(history.get(param, ()))
                else:
                    value = frame["slots"].get(param)
                    alts = set(frame["history"].get(param, ()))
                stack.append((value, alts or None))
            elif opcode == 7:
                # an argument of the function
                stack.append((frame["args"].get(param) if frame is not None
                              else slots.get(param), None))
            else:
                stack.append((slots.get(param), None))
        elif opcode == dis.OP_PUSHRET:
            if param == 0:
                stack.append((None, None))
            else:
                # the setup of the frame of a call: the stack holds the
                # arguments of the call and the slots hold the locals
                setups[addr] = (list(stack), dict(slots),
                                dict(history))
                stack.append((None, None))
                stack.append((None, None))
                slots = {}
                history = collections.defaultdict(set)
        elif opcode == 8:
            if param == 1:
                if stack:
                    stack.pop()
                if stack:
                    stack.pop()
            elif stack:
                stack.pop()
        elif opcode == dis.OP_NEGATE:
            if stack:
                value, alts = stack[-1]
                stack[-1] = (dis.negate_op(param, value), alts)
        elif opcode == dis.OP_EVAL:
            val1 = stack.pop()[0] if stack else None
            val2 = stack.pop()[0] if stack else None
            stack.append((dis.eval_op(param, val1, val2), None))
        elif opcode == dis.OP_SETRETANDJMP:
            if stack:
                stack.pop()
            if stack:
                stack.pop()
        elif opcode == OP_SYSCALL:
            ident = param & 0xFF
            arity = arities.get(ident, 0)
            depth = len(stack)
            values = []
            alts = []
            pushed = []
            for pos in range(arity):
                if depth > pos:
                    values.append(stack[depth - 1 - pos][0])
                    alts.append(stack[depth - 1 - pos][1])
                    pushed.append(True)
                else:
                    values.append(None)
                    alts.append(None)
                    pushed.append(False)
            calls[addr] = (ident, values, alts, pushed, depth)
        addr += size
    return calls, setups


def consumed(script, addr):
    """The number of the values that the call consumed.

    The script cleans the stack after the call with addSP: the number of the
    addSP is the number of the values that the call consumed, and so the
    number of the arguments that the script pushed for the call.
    """
    item = script.instructions.get(addr)
    if item is None:
        return None
    opcode, param, form, size = item
    if opcode != OP_ADDSP:
        return None
    return param


def level_of(name):
    """The level of a script: LEVEL29.INF and LEVEL29.INI are one level."""
    return os.path.splitext(name)[0].upper()


def member_of(script, value):
    """The member of the pack: the name of the file of the shapes.

    The name of the file of the shapes is in the table of the strings of the
    script: the name of the game holds the quotes of the language of the
    script (b'ORC.SHP').
    """
    if not isinstance(value, int) or not (0 <= value < len(script.names)):
        return None
    name = script.names[value]
    if isinstance(name, bytes):
        name = name.decode("latin1")
    if name.startswith("b'") and name.endswith("'"):
        name = name[2:-1]
    return name


def draw_sequence(equipment, groups):
    """The groups of the equipment that the engine draws, in the order of
    their last draw.

    The engine stops at the first slot without equipment, and a group that
    the monster does not hold is drawn as nothing.
    """
    key = []
    for group in equipment:
        if group == 0:
            break
        at = group - 1
        if at >= groups:
            continue
        if at in key:
            key.remove(at)
        key.append(at)
    return tuple(g + 1 for g in key)


def possible_keys(equipment, groups):
    """The keys of the pictures that the engine can draw for the spawn.

    The equipment of a slot holds a value per branch of the script, so the
    engine can draw a picture for every combination of them.  A slot whose
    value the tool cannot know can stop the equipment (0) or hold a group.
    """
    combos = [[]]
    for value, alts in equipment:
        if value is None:
            options = set([0, groups + 1])
            options.update(range(1, groups + 1))
        else:
            options = set(alts) if alts else set()
            options.add(value)
        options = sorted(v for v in options if v >= 0)
        combos = [prefix + [option] for prefix in combos for option in options]
        if len(combos) > 4096:
            break
    keys = set()
    for combo in combos:
        keys.add(draw_sequence(combo, groups))
    return keys


def collect(repo, groups_of):
    """The spawns of every script of the CD."""
    src = os.path.join(repo, "lolcore/game/script/script_lol.cpp")
    names = script_api.read_table(src)
    arities = dict((names.index(name), arity)
                   for name, arity in ARITY.items())

    scripts = []
    for name, pak, data in dis.read_scripts(repo):
        script = dis.Script(name, pak, data).decode()
        calls = {}
        setups = {}
        for region in [script.main] + script.functions:
            got, setup = simulate(script, region, arities)
            calls.update(got)
            setups.update(setup)
        scripts.append((script, calls, setups))

    # the members of the slots of the shapes and the types of the monsters,
    # of every script and of every level (the .INF and the .INI of a level
    # are the two halves of one level)
    members_of = {}
    types_of = {}
    id_shapes = names.index("olol_loadMonsterShapes")
    id_props = names.index("olol_loadMonsterProperties")
    for script, calls, setups in scripts:
        scope = script.name.upper()
        level = level_of(script.name)
        for addr in sorted(calls):
            ident, values, alts, pushed, depth = calls[addr]
            if ident == id_shapes:
                member = member_of(script, values[0])
                slot = values[1]
                if member and isinstance(slot, int):
                    members_of.setdefault(scope, {})[slot] = member
                    members_of.setdefault(level, {})[slot] = member
            elif ident == id_props:
                kind = values[0]
                slot = values[1]
                if isinstance(kind, int) and isinstance(slot, int):
                    types_of.setdefault(scope, {})[kind] = slot
                    types_of.setdefault(level, {})[kind] = slot

    id_init = names.index("olol_initMonster")
    rows = []
    for script, calls, setups in scripts:
        scope = script.name.upper()
        level = level_of(script.name)

        def resolve(kind):
            """The member of the monster of the type."""
            slot = None
            if isinstance(kind, int):
                slot = types_of.get(scope, {}).get(kind)
                if slot is None:
                    slot = types_of.get(level, {}).get(kind)
            member = None
            if slot is not None:
                member = members_of.get(scope, {}).get(slot)
                if member is None:
                    member = members_of.get(level, {}).get(slot)
            return slot, member

        def row_of(addr, ident, values, alts, pushed, count):
            kind = values[ARG_TYPE]
            slot, member = resolve(kind)
            equipment = []
            for pos in range(ARG_EQUIPMENT, ARG_EQUIPMENT + 4):
                if count is not None and pos >= count:
                    equipment.append((0, None))
                elif not pushed[pos]:
                    equipment.append((0, None))
                else:
                    equipment.append((values[pos], alts[pos]))
            groups = groups_of.get(member, 0)
            keys = possible_keys(equipment, groups)
            return {"script": script.name, "addr": addr,
                    "type": kind, "slot": slot, "member": member,
                    "flags": values[ARG_FLAGS], "mode": values[ARG_MODE],
                    "consumed": count, "equipment": equipment,
                    "groups": groups, "keys": keys}

        # the calls of the regions of the script
        for addr in sorted(calls):
            ident, values, alts, pushed, depth = calls[addr]
            if ident != id_init:
                continue
            count = consumed(script, addr + 2)
            rows.append(row_of(addr, ident, values, alts, pushed, count))

        # the template of the spawn: the main code of the script, called by
        # the functions of the script with the arguments of the monster
        for addr in sorted(setups):
            stack, slots, history = setups[addr]
            item = script.instructions.get(addr + 1)
            if item is None or item[0] != OP_JMP or item[1] != 0:
                continue
            count = consumed(script, addr + 3)
            if count is None:
                continue
            args = {}
            for at in range(count):
                if len(stack) > at:
                    # the arguments are pushed in the reverse order: the
                    # last one pushed is the first argument of the call
                    args[at + 1] = stack[len(stack) - 1 - at][0]
            frame = {"args": args, "slots": slots, "history": history}
            calls2, _ = simulate(script, script.main, arities, frame)
            for at in sorted(calls2):
                ident, values, alts, pushed, depth = calls2[at]
                if ident != id_init:
                    continue
                rows.append(row_of(at, ident, values, alts, pushed, count))
    return rows, len(scripts)


def read_census(path):
    """The table of the monsters of the game: the members that the scripts
    load with loadMonsterShapes, and the number of the groups of the
    equipment of every one of them."""
    groups = {}
    members = []
    if not os.path.exists(path):
        return groups, members
    with open(path) as handle:
        header = handle.readline()
        index = header.rstrip("\n").split("\t")
        try:
            at_member = index.index("member")
            at_groups = index.index("groups")
        except ValueError:
            return groups, members
        for line in handle:
            parts = line.rstrip("\n").split("\t")
            if len(parts) <= max(at_member, at_groups):
                continue
            member = parts[at_member].upper()
            if member not in members:
                members.append(member)
            try:
                groups[member] = int(parts[at_groups])
            except ValueError:
                continue
    return groups, members


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--repo", default=os.environ.get("LOL_REPO", "/opt/lol"))
    parser.add_argument("--monsters", default="docs/port/census/monsters.tsv")
    parser.add_argument("--out", default="docs/port/census/monster-spawns.tsv")
    parser.add_argument("--keys", default="docs/port/census/monster-keys.tsv")
    args = parser.parse_args(argv)

    groups_of, members = read_census(os.path.join(args.repo, args.monsters))
    rows, count = collect(args.repo, groups_of)

    header = ["script", "addr", "type", "slot", "member", "flags", "mode",
              "eq0", "eq1", "eq2", "eq3", "groups", "keys"]
    out = os.path.join(args.repo, args.out)
    directory = os.path.dirname(out)
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(out, "w") as handle:
        handle.write("\t".join(header) + "\n")
        for row in rows:
            handle.write("\t".join([
                row["script"], "0x%04X" % row["addr"],
                str(row["type"]), str(row["slot"]), str(row["member"]),
                str(row["flags"]), str(row["mode"])] +
                [str(v) for v, a in row["equipment"]] +
                [str(row["groups"]),
                 " ".join(",".join(str(g) for g in k) or "-"
                          for k in sorted(row["keys"]))]) + "\n")

    # the keys of the pictures of the pack: the keys that the game
    # spawns and the bare monster (the engine can always draw the monster
    # without the equipment).  The members of the census are the monsters
    # of the game: the pack holds the whole sprite of them.
    keys_of = dict((member, set()) for member in members)
    calls = collections.Counter()
    for row in rows:
        if not row["member"]:
            continue
        calls[row["member"]] += 1
        if row["member"] in keys_of:
            keys_of[row["member"]].update(row["keys"])
    for member in keys_of:
        keys_of[member].add(())
    keys = os.path.join(args.repo, args.keys)
    with open(keys, "w") as handle:
        handle.write("member\tkey\n")
        for member in sorted(keys_of):
            for key in sorted(keys_of[member]):
                handle.write("%s\t%s\n" %
                             (member, "-".join(str(g) for g in key) or "-"))

    print("the scripts of the CD: %d" % count)
    print("the spawns: %d calls, %d members" % (len(rows), len(calls)))
    print("the table of the spawns: %s" % out)
    print("the keys of the pictures: %s" % keys)
    print("")
    print("%-16s %5s %6s  %s" %
          ("member", "calls", "keys", "the keys of the pictures"))
    for member in sorted(keys_of):
        print("%-16s %5d %6d  %s" %
              (member, calls[member], len(keys_of[member]),
               " ".join(",".join(str(g) for g in k) or "-" for k in sorted(keys_of[member]))))
    print("")
    print("the keys of the pictures: %d" % sum(len(v) for v in keys_of.values()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
