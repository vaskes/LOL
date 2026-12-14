#!/usr/bin/env python3
"""The translation of the scripts of the game from the EMC into Lua.

The scripts of the game (the .INF members of the packs of the CD) hold the
logic of the game in the pseudo assembly of Westwood (the EMC).  The tool
`tools/script_disasm.py` makes a listing of them; this tool makes the
translation of the same code into Lua: the same functions, the same calls
of the engine (by the names of the table `setupOpcodeTable()`), the same
order of the operations.

The state of the EMC that the translation keeps:

  the stack       the temporaries of the function (below its frame); every
                  slot of the stack holds a *copy* of the value;
  the frame       the arguments of the call (above the frame) and the locals
                  of the function (below the frame, reserved by `subSP`);
  the registers   thirty values of the script state (shared by the whole
                  script, written by the engine before the call);
  the retValue    the value of the last call (shared by the whole script).

The values of the EMC are the integers of 16 bits, and the zero is false;
in Lua the zero is true, so every condition of the EMC is written as a
comparison with the zero.

The calling convention of the engine: the arguments are pushed in the
reverse order (the first argument of the call is pushed last), and the first
argument is the top of the stack when the call is made.  The call of a
function of the script is the other way round: the first argument is the
first value that is pushed, and the caller drops them with `addSP` after
the call.

The shape of the code: every region of the script (the main code and the
code of every function of the table ORDR) holds the body of the function
and, after it, the subroutines that it calls; every subroutine is the entry
of its own code and ends with the return.

Usage:
  python3 tools/script_lua.py [--repo /opt/lol] [--script ONETIME.INF,...]
                               [--out docs/port/scripts]
"""
import argparse
import hashlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import script_disasm as dis

REPO_DEFAULT = "/opt/lol"
PILOT = ["ONETIME.INF", "ITEM.INF", "LEVEL1.INF"]

# The number of the parameters of the frame of a call: the frame pointer of
# the callee, the frame pointer that was saved and the address of the return.
FRAME_PARAMS = 3

# the opcodes of the EMC (the port: EMCInterpreter::run)
OP_JMP = 0
OP_SETRET = 1
OP_PUSHRETPOS = 2
OP_PUSH = 3
OP_PUSHBYTE = 4
OP_PUSHREG = 5
OP_PUSHBPNEG = 6
OP_PUSHBPADD = 7
OP_POPRETPOS = 8
OP_POPREG = 9
OP_POPBPNEG = 10
OP_POPBPADD = 11
OP_ADDSP = 12
OP_SUBSP = 13
OP_SYSCALL = 14
OP_IFNOTJMP = 15
OP_NEGATE = 16
OP_EVAL = 17
OP_SETRETANDJMP = 18

# The calls of the engine that read a list of the values out of the stack
def eval_expr(op, top, under):
    """The expression of the operation of the EMC (op_eval).

    The EMC: `val1` is the value on the top of the stack, `val2` the value
    under it.  The comparison takes `val1` as the left operand, the
    arithmetic takes `val2`.
    """
    if op == 0:
        return "((((%s) ~= 0) and ((%s) ~= 0)) and 1 or 0)" % (under, top)
    if op == 1:
        return "((((%s) ~= 0) or ((%s) ~= 0)) and 1 or 0)" % (under, top)
    if op == 2:
        return "((((%s) == (%s)) and 1 or 0))" % (under, top)
    if op == 3:
        return "((((%s) ~= (%s)) and 1 or 0))" % (under, top)
    if op == 4:
        return "((((%s) > (%s)) and 1 or 0))" % (top, under)
    if op == 5:
        return "((((%s) >= (%s)) and 1 or 0))" % (top, under)
    if op == 6:
        return "((((%s) < (%s)) and 1 or 0))" % (top, under)
    if op == 7:
        return "((((%s) <= (%s)) and 1 or 0))" % (top, under)
    if op == 8:
        return "i16((%s) + (%s))" % (under, top)
    if op == 9:
        return "i16((%s) - (%s))" % (under, top)
    if op == 10:
        return "i16((%s) * (%s))" % (under, top)
    if op == 11:
        return "i16(idiv((%s), (%s)))" % (under, top)
    if op == 12:
        return "i16(asr((%s), (%s)))" % (under, top)
    if op == 13:
        return "i16(shl((%s), (%s)))" % (under, top)
    if op == 14:
        return "i16((%s) & (%s))" % (under, top)
    if op == 15:
        return "i16((%s) | (%s))" % (under, top)
    if op == 16:
        return "i16(imod((%s), (%s)))" % (under, top)
    if op == 17:
        return "i16((%s) ~ (%s))" % (under, top)
    raise ValueError("the unknown operation %d" % op)


HELPERS = """-- the helpers of the arithmetic of the EMC: the values of the EMC are the
-- integers of 16 bits, and the division is toward zero

-- the value of the EMC: the integer of 16 bits
local function i16(v)
    v = v % 65536
    if v >= 32768 then
        v = v - 65536
    end
    return v
end

-- the integer division, toward zero
local function idiv(a, b)
    local q = a // b
    if (a < 0) ~= (b < 0) and q * b ~= a then
        q = q + 1
    end
    return q
end

-- the remainder, with the sign of the dividend
local function imod(a, b)
    return a - idiv(a, b) * b
end

-- the shift right, with the sign kept
local function asr(a, b)
    return math.floor(a / 2 ^ (b & 31))
end

-- the shift left
local function shl(a, b)
    return a << (b & 31)
end
"""


def vid_of(expr):
    """The identity of a value: the hash of its expression."""
    return ("e", hashlib.md5(expr.encode("utf-8")).hexdigest()[:12])


def signed16(value):
    """The value of the EMC: the integer of 16 bits."""
    value &= 0xFFFF
    if value & 0x8000:
        value -= 0x10000
    return value


class Block(object):
    """A block of the code: the instructions between the branches."""

    def __init__(self, addr):
        self.addr = addr
        self.instrs = []
        self.end = addr
        self.succ = []
        self.call = None
        self.branch = None
        self.goto = None
        self.ret = False


class Translator(object):
    """The translation of one script into Lua."""

    def __init__(self, script, annot):
        self.script = script
        self.annot = annot
        self.temps = 0
        self.temp_names = {}
        self.entry_temps = set()
        self.blocks = []
        self.by_addr = {}
        self.entries = []
        self.entry_names = {}
        self.arity = {}
        self.formals = {}

    # ---------------------------------------------------------- the blocks

    def build(self):
        """The blocks of the whole script and the entries of the code."""
        script = self.script
        regions = [script.main] + script.functions
        # the blocks begin at the targets of the branches and of the jumps
        targets = set()
        for region in regions:
            for addr in range(region["start"], region["end"]):
                item = script.instructions.get(addr)
                if item is None:
                    continue
                opcode, param, form, size = item
                if opcode == OP_IFNOTJMP:
                    targets.add(param & 0x7FFF)
                elif opcode == OP_JMP:
                    targets.add(param)
        for region in regions:
            addr = region["start"]
            while addr < region["end"]:
                if script.instructions.get(addr) is None:
                    addr += 1
                    continue
                block = Block(addr)
                while addr < region["end"]:
                    item = script.instructions.get(addr)
                    if item is None:
                        addr += 1
                        break
                    opcode, param, form, size = item
                    block.instrs.append((addr, item))
                    addr += size
                    if opcode == OP_POPRETPOS and param == 1:
                        # the return ends the block
                        block.ret = True
                        break
                    if opcode == OP_PUSHRETPOS and param == 1:
                        # the frame of a call: the next instruction is the jump
                        nxt = script.instructions.get(addr)
                        if nxt and nxt[0] == OP_JMP:
                            block.instrs.append((addr, nxt))
                            block.call = nxt[1]
                            addr += nxt[3]
                        break
                    if opcode == OP_JMP:
                        # the jump of the block: the next address may be the
                        # target of another branch, and the jump of this
                        # block is still the jump of the block
                        block.goto = param
                        break
                    if opcode == OP_IFNOTJMP:
                        block.branch = param & 0x7FFF
                        break
                    if addr in targets:
                        break
                block.end = addr
                self.blocks.append(block)
                self.by_addr[block.addr] = block
        for block in self.blocks:
            if block.call is not None:
                block.succ = [self.block_at(block.end)]
            elif block.branch is not None:
                block.succ = [self.block_at(block.branch), self.block_at(block.end)]
            elif block.goto is not None:
                block.succ = [self.block_at(block.goto)]
            elif not block.ret:
                block.succ = [self.block_at(block.end)]
        entries = []
        for region in regions:
            entries.append((region["start"], "function", region))
        for block in self.blocks:
            if block.call is not None:
                entries.append((block.call, "subroutine", None))
        entries.sort(key=lambda e: e[0])
        self.entries = []
        seen = set()
        for addr, kind, region in entries:
            if addr in seen:
                continue
            seen.add(addr)
            self.entries.append({"addr": addr, "kind": kind, "region": region})
            self.entry_names[addr] = self.name_of(addr, kind, region)
        for entry in self.entries:
            entry["blocks"] = self.reachable(entry["addr"])
            self.arity[entry["addr"]] = self.arity_of(entry["blocks"])
            self.formals[entry["addr"]] = self.formals_of(entry["blocks"])

    def reachable(self, addr):
        start = self.by_addr.get(addr)
        if start is None:
            return []
        seen = set()
        out = []
        stack = [start]
        while stack:
            block = stack.pop()
            if block.addr in seen:
                continue
            seen.add(block.addr)
            out.append(block)
            for succ in block.succ:
                if succ is not None and succ.addr not in seen:
                    stack.append(succ)
        out.sort(key=lambda b: b.addr)
        return out

    def block_at(self, addr):
        for block in self.blocks:
            if block.addr <= addr < block.end:
                return block
        return None

    def name_of(self, addr, kind, region):
        if kind == "function":
            if region["index"] is None:
                return "%s_main" % self.script.slug
            return "%s_f%d" % (self.script.slug, region["index"])
        return "%s_sub_%04X" % (self.script.slug, addr)

    def arity_of(self, blocks):
        """The number of the arguments of the call: the biggest pushBPAdd."""
        count = 0
        for block in blocks:
            for addr, item in block.instrs:
                if item[0] == OP_PUSHBPADD:
                    count = max(count, item[1])
        return count

    def formals_of(self, blocks):
        """The number of the formal parameters of the entry."""
        return self.arity_of(blocks)

    def new_temp(self, key):
        if key not in self.temp_names:
            self.temps += 1
            kind = key[0] if isinstance(key, tuple) else "t"
            prefix = {"phi": "p", "copy": "c", "call": "v"}.get(kind, "t")
            self.temp_names[key] = "%s%d" % (prefix, self.temps)
        self.entry_temps.add(self.temp_names[key])
        return self.temp_names[key]

    # ------------------------------------------------- the symbolic state

    def new_state(self):
        return {"stack": [], "locals": {}, "ret": ("RET", ("c", 0), frozenset(["RET"])),
                "phis": []}

    def copy_state(self, state):
        return {"stack": list(state["stack"]), "locals": dict(state["locals"]),
                "ret": state["ret"], "phis": list(state["phis"])}

    def merge_states(self, states, block_addr):
        """The state at the entry of a block: the states of the predecessors."""
        if not states:
            return self.new_state()
        first = states[0]
        stack = list(first["stack"])
        locals_ = dict(first["locals"])
        differ = []
        for other in states[1:]:
            if len(other["stack"]) != len(stack):
                raise ValueError("the stack of the block %04X is not the same on all the paths"
                                 % block_addr)
            for i, value in enumerate(stack):
                if other["stack"][i][1] != value[1]:
                    differ.append(("stack", i))
            for key, value in locals_.items():
                if other["locals"].get(key, (None, None))[1] != value[1]:
                    differ.append(("local", key))
        merged = self.copy_state(first)
        for kind, key in differ:
            name = self.new_temp(("phi", block_addr, kind, key))
            if kind == "stack":
                merged["stack"][key] = (name, merged["stack"][key][1], frozenset())
            else:
                merged["locals"][key] = (name, merged["locals"][key][1], frozenset())
        merged["phis"] = sorted(set(differ))
        return merged

    def phi_assignments(self, succ_addr, state, phis):
        """The values that a block must put into the variables of the merge."""
        out = []
        for kind, key in phis.get(succ_addr, []):
            if kind == "stack":
                value = state["stack"][key]
            else:
                value = state["locals"][key]
            name = self.new_temp(("phi", succ_addr, kind, key))
            out.append("%s = %s" % (name, value[0]))
        return out

    def invalidate(self, source, state, out):
        """The slots of the stack and the locals that read the source:
        they must be copied.

        Every slot of the stack of the EMC holds a *copy* of the value, and
        so does every cell of the frame, so a value that is read from a cell
        that is written later must be copied before the write.
        """
        stack = state["stack"]
        for i, value in enumerate(stack):
            if source in value[2]:
                name = self.new_temp(("copy", source, i, len(out)))
                out.append("%s = %s" % (name, value[0]))
                stack[i] = (name, value[1], frozenset())
        locals_ = state["locals"]
        for key in sorted(locals_.keys()):
            value = locals_[key]
            if source in value[2]:
                name = self.new_temp(("copy", source, "l%d" % key, len(out)))
                out.append("%s = %s" % (name, value[0]))
                locals_[key] = (name, value[1], frozenset())

    # -------------------------------------------------- the instructions

    def args_of(self, stack, count, where):
        """The arguments of a call: the first one is the top of the stack.

        The EMC reads the arguments out of the stack, whatever the script
        has pushed: a call that wants more arguments than the script has
        pushed reads the cells that are deeper in the stack.
        """
        args = []
        for i in range(count):
            index = len(stack) - 1 - i
            if index < 0:
                raise ValueError("the call at %s wants %d arguments, the stack has %d"
                                 % (where, count, len(stack)))
            args.append(stack[index])
        return args

    def cells_under(self, stack, arity, locals_, formals):
        """The cells of the stack of the EMC under the arguments of a call.

        The engine reads the arguments of a call out of the frame of the
        EMC, and it reads more cells than the script has pushed: the cells
        of the frame that the script does not fill.  Their order is the
        order of the EMC: the values that the function has pushed and that
        the call does not read, the locals of the function (the local n
        first), the frame pointer that was saved, the address of the return
        and the values that the caller has pushed (the arguments of the
        call of the function).
        """
        out = []
        index = len(stack) - arity - 1
        while index >= 0:
            out.append(stack[index])
            index -= 1
        for key in sorted(locals_, reverse=True):
            value = locals_[key]
            out.append((value[0], value[1], value[2] | frozenset(["l%d" % key])))
        out.append(("sb", ("f", 0), frozenset(["sb"])))
        out.append(("ra", ("f", 0), frozenset(["ra"])))
        for k in range(1, formals + 1):
            out.append(("a%d" % k, ("a", k), frozenset(["a%d" % k])))
        return out

    def frame_of(self, addr, size, state):
        """The frame of the call: the parameters of the frame of the callee.

        The frame of a call of the EMC holds the frame pointer that was
        saved and the address of the return.  The frame pointer of the
        callee is the frame pointer of the caller less the cells of the
        frame of the caller, the cells of its locals and the cells that it
        has pushed.  The address of the return is the word after the call.
        """
        depth = 2 + len(state["locals"]) + len(state["stack"])
        return ["(bp - %d)" % depth, "bp", str(addr + size + 1)]

    def translate_block(self, block, state, out):
        """The block: the statements and the state at its end."""
        for addr, item in block.instrs:
            opcode, param, form, size = item
            stack = state["stack"]
            locals_ = state["locals"]
            if opcode in (OP_PUSH, OP_PUSHBYTE):
                # the value of the EMC is the integer of 16 bits
                value = signed16(param)
                stack.append((str(value), ("c", value), frozenset()))
            elif opcode == OP_PUSHREG:
                expr = "R[%d]" % param
                stack.append((expr, ("r", param), frozenset([expr])))
            elif opcode == OP_PUSHBPNEG:
                value = locals_.get(param)
                if value is None:
                    # the cell of the stack of the EMC that the function has
                    # not filled: it keeps the value of the run before
                    value = ("(F.l%d or 0)" % param, ("u", param), frozenset())
                stack.append((value[0], value[1], value[2] | frozenset(["l%d" % param])))
            elif opcode == OP_PUSHBPADD:
                expr = "a%d" % param
                stack.append((expr, ("a", param), frozenset([expr])))
            elif opcode == OP_PUSHRETPOS and param == 0:
                value = state["ret"]
                stack.append((value[0], value[1], frozenset(["RET"])))
            elif opcode == OP_PUSHRETPOS and param == 1:
                # the frame of the call: the arguments are the values that
                # the caller has pushed, the first argument of the call is
                # the last value that is pushed (the top of the stack)
                target = block.call
                name = "M." + self.entry_names.get(target, "sub_%04X" % target)
                count = self.arity.get(target, 0)
                # the callee writes the value of the last call, and the cells
                # of the stack hold copies: they keep the value that they
                # had before the call
                self.invalidate("RET", state, out)
                args = []
                if count:
                    args = self.args_of(stack, count, "%04X" % block.addr)
                result = self.new_temp(("call", block.addr))
                frame = self.frame_of(addr, size, state)
                out.append("%s = %s(%s)" % (result, name,
                                           ", ".join([a[0] for a in args] + frame)))
                # the value of the last call is the value that the callee
                # leaves behind
                state["ret"] = (result, ("call", target), frozenset())
            elif opcode == OP_POPRETPOS:
                if param == 0:
                    value = stack.pop() if stack else ("0", ("c", 0), frozenset())
                    self.invalidate("RET", state, out)
                    out.append("RET = i16(%s)" % value[0])
                    state["ret"] = ("RET", value[1], frozenset(["RET"]))
                else:
                    out.append("return RET")
            elif opcode == OP_POPREG:
                value = stack.pop() if stack else ("0", ("c", 0), frozenset())
                expr = "R[%d]" % param
                self.invalidate(expr, state, out)
                out.append("%s = i16(%s)" % (expr, value[0]))
            elif opcode == OP_POPBPNEG:
                value = stack.pop() if stack else ("0", ("c", 0), frozenset())
                self.invalidate("l%d" % param, state, out)
                locals_[param] = ("F.l%d" % param, value[1], value[2])
                out.append("F.l%d = i16(%s)" % (param, value[0]))
            elif opcode == OP_POPBPADD:
                value = stack.pop() if stack else ("0", ("c", 0), frozenset())
                self.invalidate("a%d" % param, state, out)
                out.append("a%d = i16(%s)" % (param, value[0]))
            elif opcode == OP_ADDSP:
                for _ in range(param):
                    if stack:
                        stack.pop()
            elif opcode == OP_SUBSP:
                for i in range(param):
                    # the cells of the stack of the EMC that the function
                    # reserves: they keep the values of the run before
                    locals_.setdefault(i + 1, ("(F.l%d or 0)" % (i + 1), ("u", i + 1), frozenset()))
            elif opcode == OP_SYSCALL:
                ident = param & 0xFF
                name = self.annot.names.get(ident, "olol_unknown_%d" % ident)
                if name == "(unimplemented)":
                    name = "olol_unimplemented_%d" % ident
                sig = self.annot.sigs.get(ident)
                arity = sig["arity"] if sig else 0
                args = []
                if arity:
                    # the first argument of the call of the engine is the top
                    # of the stack
                    args = self.args_of(stack, arity, "%s at the engine at %04X"
                                        % (name, block.addr))
                # the cells of the stack under the arguments: the engine
                # reads them as well (the dialogue of the game takes its
                # numbers from them).  They are the context of the call and
                # not arguments of it, so the trace of the calls stays the
                # same as the trace of the EMC.
                cells = sig["cells"] if sig else 1
                under = self.cells_under(stack, arity, locals_, self.entry_formals)
                need = cells - arity
                if need < 0:
                    need = 0
                kind = sig.get("list") if sig else None
                if kind == "marker":
                    # The list of the values of the call ends with the
                    # marker of the end of it (-1), and the cells of the
                    # list are taken up to the marker (the marker itself is
                    # one of them).  The marker is the value that the
                    # script of the game pushes before the list, so it is
                    # the last of the cells that the call reads.  Without
                    # it the call reads past the end of the stack, and the
                    # engine spins for ever.
                    pushed = len(stack) - arity
                    need = 0
                    for i in range(min(pushed, len(under))):
                        need += 1
                        if under[i][1] == ("c", -1):
                            break
                elif kind == "frames":
                    # The list of the frames of the animation: the engine
                    # reads the frame of the current state at the index
                    # 4 + the number of the frame, and the number of the
                    # frames is the fourth argument of the call.  The
                    # frames are the values that the script has pushed
                    # under the arguments of the call, and the engine reads
                    # them in the order of the stack: the last one that the
                    # script pushed is the first one of the list.
                    need = 0
                    if len(args) >= 4 and args[3][1][0] == "c":
                        need = int(args[3][1][1])
                    if need <= 0:
                        # The number of the frames is not a constant: every
                        # value that the script has pushed under the
                        # arguments is a cell of the list.
                        need = len(stack) - arity
                    if need < 0:
                        need = 0
                self.invalidate("RET", state, out)
                out.append("ctx = {}")
                for i in range(min(need, len(under))):
                    out.append("ctx[%d] = %s" % (i + 1, under[i][0]))
                out.append("RET = i16(%s(%s))" % (
                    name, ", ".join([a[0] for a in args] + ["ctx"])))
                state["ret"] = ("RET", ("call", name, arity), frozenset(["RET"]))
            elif opcode == OP_IFNOTJMP:
                value = stack.pop() if stack else ("0", ("c", 0), frozenset())
                out.append("if ((%s) == 0) then" % value[0])
            elif opcode == OP_NEGATE:
                value = stack.pop() if stack else ("0", ("c", 0), frozenset())
                if param == 0:
                    stack.append(("(((%s) == 0) and 1 or 0)" % value[0],
                                  vid_of(value[0]), value[2]))
                elif param == 1:
                    stack.append(("i16(-(%s))" % value[0], vid_of(value[0]), value[2]))
                else:
                    stack.append(("i16(~(%s))" % value[0], vid_of(value[0]), value[2]))
            elif opcode == OP_EVAL:
                top = stack.pop() if stack else ("0", ("c", 0), frozenset())
                under = stack.pop() if stack else ("0", ("c", 0), frozenset())
                expr = eval_expr(param, top[0], under[0])
                stack.append((expr, vid_of(expr), top[2] | under[2]))
            elif opcode == OP_SETRET:
                self.invalidate("RET", state, out)
                out.append("RET = %d" % signed16(param))
                state["ret"] = ("RET", ("c", signed16(param)), frozenset(["RET"]))
            elif opcode == OP_SETRETANDJMP:
                value = stack.pop() if stack else ("0", ("c", 0), frozenset())
                out.append("-- the computed jump of the EMC is not translated")
                out.append("error(\"the computed jump of the EMC is not translated\")")
            elif opcode == OP_JMP:
                pass
        return state

    # ------------------------------------------------------- the emission

    def translate_entry(self, entry):
        """The body of the Lua function of an entry of the code."""
        blocks = entry["blocks"]
        self.entry_temps = set()
        self.entry_formals = self.formals.get(entry["addr"], 0)
        if not blocks:
            return []
        owners = dict((b.addr, b) for b in blocks)
        preds = dict((b.addr, []) for b in blocks)
        for block in blocks:
            for succ in block.succ:
                if succ is not None and succ.addr in owners:
                    preds[succ.addr].append(block)
        entry_state = dict((b.addr, None) for b in blocks)
        exit_state = dict((b.addr, None) for b in blocks)
        for _ in range(50):
            changed = False
            for block in blocks:
                states = [exit_state[p.addr] for p in preds[block.addr]]
                states = [s for s in states if s is not None]
                state = self.merge_states(states, block.addr) if states else self.new_state()
                if entry_state[block.addr] is not None and \
                        self.same_state(entry_state[block.addr], state):
                    continue
                entry_state[block.addr] = state
                work = self.copy_state(state)
                self.translate_block(block, work, [])
                exit_state[block.addr] = work
                changed = True
            if not changed:
                break
        phis = dict((addr, st["phis"]) for addr, st in entry_state.items() if st)
        body = []
        targets = set()
        for block in blocks:
            if block.branch is not None:
                targets.add(block.branch)
            if block.goto is not None:
                targets.add(block.goto)
        for block in blocks:
            state = entry_state[block.addr] or self.new_state()
            out = []
            work = self.copy_state(state)
            self.translate_block(block, work, out)
            assignments = []
            for succ in block.succ:
                if succ is None or succ.addr not in owners:
                    continue
                for line in self.phi_assignments(succ.addr, work, phis):
                    assignments.append(line)
            if block.ret and block is not blocks[-1]:
                # the return of Lua must be the last statement of a block
                out = out[:-1] + ["do", "    " + out[-1], "end"]
            if block.branch is not None:
                out = out[:-1] + assignments + [out[-1]]
                out.append("        goto L%04X" % block.branch)
                out.append("    end")
            else:
                out.extend(assignments)
                if block.goto is not None and block.call is None:
                    out.append("        goto L%04X" % block.goto)
            body.append("    -- %04X" % block.addr)
            if block.addr in targets:
                body.append("    ::L%04X::" % block.addr)
            body.extend("    " + line for line in out)

        lines = []
        states = list(entry_state.values()) + list(exit_state.values())
        locals_ = sorted(set(k for st in states if st for k in st["locals"]))
        if locals_:
            # The locals of the function are the cells of the stack of the
            # EMC: they keep the values that the run before has left in them.
            lines.append("    local F = M.frame(%d)" % entry["addr"])
        temps = sorted(self.entry_temps)
        if temps:
            lines.append("    local %s" % ", ".join(temps))
        # the context of the calls of the engine: the cells of the stack of
        # the EMC under the arguments of the call
        lines.append("    local ctx = {}")
        lines.extend(body)
        return lines

    def same_state(self, a, b):
        if a is None or b is None:
            return False
        if [v[1] for v in a["stack"]] != [v[1] for v in b["stack"]]:
            return False
        for key, value in a["locals"].items():
            if b["locals"].get(key, (None, None))[1] != value[1]:
                return False
        for key in b["locals"]:
            if key not in a["locals"]:
                return False
        return True


def slug_of(name):
    out = []
    for ch in name:
        if ch.isalnum():
            out.append(ch.lower())
        else:
            out.append("_")
    return "".join(out).strip("_")


def lua_string(name):
    """The name of the script as a string of Lua."""
    if isinstance(name, bytes):
        name = name.decode("latin-1")
    out = ["\""]
    for ch in name:
        if ch == "\"":
            out.append("\\\"")
        elif ch == "\\":
            out.append("\\\\")
        elif 32 <= ord(ch) < 127:
            out.append(ch)
        else:
            out.append("\\%d" % ord(ch))
    out.append("\"")
    return "".join(out)

def tool_digest():
    """The digest of the tool that makes the file: the model of the translation.

    The digest goes into the header of every file that the tool makes, so
    that a file can be checked against the tool that made it.
    """
    path = os.path.abspath(__file__)
    with open(path, "rb") as fh:
        return hashlib.sha256(fh.read()).hexdigest()


def translate_script(script, annot):
    """The whole script: the Lua of every function."""
    script.slug = slug_of(script.name)
    translator = Translator(script, annot)
    translator.build()
    lines = []
    lines.append("-- Lands of Lore: the script %s (the pack %s)" % (script.name, script.pak))
    lines.append("--")
    lines.append("-- The translation of the EMC of the script into Lua.")
    lines.append("-- The tool: tools/script_lua.py")
    lines.append("-- The model of the translation: the digest of the tool that made")
    lines.append("-- this file (sha256): %s" % tool_digest())
    lines.append("--")
    lines.append("-- The names of the calls of the engine are the names of the table")
    lines.append("-- setupOpcodeTable() of lolcore/game/script/script_lol.cpp: the bridge")
    lines.append("-- of the port calls them by these names.")
    lines.append("")
    lines.append("local M = {}")
    lines.append("")
    lines.append("local R = { %s }  -- the registers of the engine" % ", ".join(["0"] * 30))
    lines.append("local RET = 0          -- the value of the last call")
    lines.append("")
    lines.append(HELPERS)
    for entry in translator.entries:
        if entry["kind"] == "function":
            region = entry["region"]
            if region["index"] is None:
                title = "the main code of the script"
            else:
                title = "the function %d: the mask of the trigger 0x%04X" % (
                    region["index"], script.words[region["descriptor"]])
        else:
            title = "the subroutine at %04X" % entry["addr"]
        lines.append("-- %s" % title)
        formals = translator.formals.get(entry["addr"], 0)
        names = ["a%d" % k for k in range(1, formals + 1)]
        names += ["bp", "sb", "ra"]
        lines.append("function M.%s(%s)" % (translator.entry_names[entry["addr"]],
                                           ", ".join(names)))
        lines.extend(translator.translate_entry(entry))
        lines.append("end")
        lines.append("")
    lines.append("-- the state of the script: the registers and the value of the last call")
    lines.append("M.R = R")
    lines.append("")
    lines.append("-- the zero of the state: the registers of the engine and the value")
    lines.append("-- of the last call")
    lines.append("function M.reset(clear)")
    lines.append("    for i = 0, 29 do")
    lines.append("        R[i] = 0")
    lines.append("    end")
    lines.append("    RET = 0")
    lines.append("    if clear then")
    lines.append("        M.frames = {}")
    lines.append("    end")
    lines.append("end")
    lines.append("")
    lines.append("-- The frames of the functions: the cells of the stack of the EMC")
    lines.append("-- that the functions do not fill keep the values that the run")
    lines.append("-- before has left in them.")
    lines.append("function M.frame(id)")
    lines.append("    M.frames = M.frames or {}")
    lines.append("    local F = M.frames[id]")
    lines.append("    if F == nil then")
    lines.append("        F = {}")
    lines.append("        M.frames[id] = F")
    lines.append("    end")
    lines.append("    return F")
    lines.append("end")
    lines.append("")
    lines.append("-- the value of the last call")
    lines.append("function M.ret()")
    lines.append("    return RET")
    lines.append("end")
    lines.append("")
    lines.append("-- the value of the last call, set from outside: a run that happens")
    lines.append("-- inside another run gives the state of the run below back")
    lines.append("function M.set_ret(v)")
    lines.append("    RET = i16(v)")
    lines.append("end")
    lines.append("")
    lines.append("-- the entries of the code: the functions of the table ORDR, the main")
    lines.append("-- code of the script and the subroutines that the code calls")
    lines.append("M.entries = {")
    for entry in translator.entries:
        region = entry["region"]
        if entry["kind"] == "function":
            index = -1 if region["index"] is None else region["index"]
            kind = "main" if region["index"] is None else "function"
        else:
            index = entry["addr"]
            kind = "subroutine"
        lines.append("    { name = \"%s\", kind = \"%s\", index = %d, formals = %d, "
                     "frame = %d }," % (
            translator.entry_names[entry["addr"]], kind, index,
            translator.formals.get(entry["addr"], 0), FRAME_PARAMS))
    lines.append("}")
    lines.append("")
    lines.append("-- the strings of the script: the names of the files and of")
    lines.append("-- the objects that the script uses (the chunk TEXT of the file")
    lines.append("-- of 1994)")
    lines.append("M.strings = {")
    for name in script.names:
        lines.append("    %s," % lua_string(name))
    lines.append("}")
    lines.append("")
    lines.append("-- the masks of the triggers of the functions: the word that")
    lines.append("-- stands before the code of every function of the table ORDR")
    lines.append("M.masks = {")
    for func in script.functions:
        lines.append("    [%d] = %d," % (func["index"], script.words[func["descriptor"]]))
    lines.append("}")
    lines.append("")
    lines.append("return M")
    return "\n".join(lines) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=REPO_DEFAULT)
    ap.add_argument("--script", default=",".join(PILOT))
    ap.add_argument("--out", default=None)
    args = ap.parse_args()

    wanted = [s.strip().upper() for s in args.script.split(",") if s.strip()]
    if "ALL" in wanted:
        wanted = []
    annot = dis.Annotator(args.repo)
    failed = []
    for name, pak, data in dis.read_scripts(args.repo):
        if wanted and name.upper() not in wanted:
            continue
        script = dis.Script(name, pak, data).decode()
        try:
            text = translate_script(script, annot)
        except ValueError as exc:
            # the script cannot be translated yet: the call of the engine
            # reads the cells of the stack of the caller, and the code of
            # the game has no such cells
            print("%-12s the translation failed: %s" % (name, exc))
            failed.append(name)
            continue
        if args.out:
            path = os.path.join(args.repo, args.out, script.name + ".lua")
            directory = os.path.dirname(path)
            if directory and not os.path.isdir(directory):
                os.makedirs(directory)
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(text)
            print("%-12s %6d words -> %s" % (script.name, len(script.words), path))
        else:
            print(text)
    if failed:
        print("the scripts that are not translated: %s" % ", ".join(failed))
    return 0


if __name__ == "__main__":
    sys.exit(main())
