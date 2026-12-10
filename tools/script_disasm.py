#!/usr/bin/env python3
"""The disassembler of the scripts of the game: the readable listing.

The scripts of the game (the .INF members of the packs of the CD) hold the
logic of the game in the pseudo assembly of Westwood (the EMC).  This tool
disassembles them into a listing that a human can read; the tool assembles
the listing back into the bytes of the code, so that the listing can be
checked against the original (the round trip).

The form of the code (the port reads it in lolcore/game/script/script.cpp):

  the word is big-endian; the high byte holds the opcode in its low five
  bits (0..18) and the form of the parameter in its three high bits:

    0x80  the absolute address (the opcode is 0, op_jmp);
    0x40  the signed byte of the low half of the word;
    0x20  the next word of DATA;
    0x00  nothing (the parameter is 0).

  the table of the functions (ORDR): for every function the index of the
  word of DATA where its descriptor stands.  The descriptor is the mask of
  the trigger of the function (the engine reads it as the word before the
  code), and the code of the function begins at the next word (the port:
  EMCInterpreter::start).

  the code before the first descriptor is the main code of the script: the
  functions of the table call it (the engine starts the functions of the
  table by their index, the main code has no index).

  the strings (TEXT): a table of the offsets of the names (16-bit,
  big-endian) and the names themselves (null-terminated).

The listing:

  <the address>: <the word> <the mnemonic> <the operand> ; <the comment>
  the mnemonic with the suffix .w takes the immediate word (the next line,
  the form 0x20); the mnemonic without a suffix takes the signed byte (the
  form 0x40); the mnemonic with the suffix .0 takes nothing (the form
  0x00); jmp takes the absolute address (the form 0x80).

Usage:
  python3 tools/script_disasm.py [--repo /opt/lol] [--script ONETIME.INF,...]
                                   [--out docs/port/scripts] [--check]
"""
import argparse
import collections
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import pak_parse
import script_inventory as inv
import script_api
import script_ids

REPO_DEFAULT = "/opt/lol"
PILOT = ["ONETIME.INF", "ITEM.INF", "LEVEL1.INF"]

# the mnemonics of the instructions (the table of the interpreter of the
# port, lolcore/game/script/script.cpp); the opcodes 3 and 4 are both the
# op_push of the table, they are told apart by the name
MNEMONICS = {0: "jmp", 1: "setRetValue", 2: "pushRetOrPos", 3: "push",
             4: "pushb", 5: "pushReg", 6: "pushBPNeg", 7: "pushBPAdd",
             8: "popRetOrPos", 9: "popReg", 10: "popBPNeg", 11: "popBPAdd",
             12: "addSP", 13: "subSP", 14: "sysCall", 15: "ifNotJmp",
             16: "negate", 17: "eval", 18: "setRetAndJmp"}
OPCODE_OF = {}
for _num, _name in MNEMONICS.items():
    OPCODE_OF.setdefault(_name, _num)
OP_JMP = 0
OP_PUSHRET = 2
OP_SYSCALL = 14
OP_IFNOTJMP = 15
OP_EVAL = 17
OP_NEGATE = 16
OP_SETRETANDJMP = 18
OP_PUSH = (3, 4)
OP_ADDSP = 12
OP_SUBSP = 13
OP_POP = (9, 10, 11)
OP_PUSHREG = (5, 6, 7)
OP_BPNEG = (6, 10)
OP_BPADD = (7, 11)

RE_LINE = re.compile(r"^([0-9A-F]{4}):\s+([0-9A-F]{4})\s+(\S+)(?:\s+(.*))?$")
RE_LABEL = re.compile(r"^L([0-9A-F]{4}):$")

# the arguments of the calls of the engine that are the names of the files
RE_TEXTARG = re.compile(r"stackPosString\((\d+)\)")
RE_FUNC = re.compile(r"^int LoLEngine::(olol_[A-Za-z0-9_]+)\(EMCState \*script\)")


def decode(words, index):
    """One instruction at the word index: the opcode, the parameter, the form.

    The high byte of the word holds the opcode in its low five bits and the
    form of the parameter in its three high bits (the port:
    EMCInterpreter::run).
    """
    code = words[index]
    high = code >> 8
    opcode = high & 0x1F
    if high & 0x80:
        return 0, code & 0x7FFF, "abs", 1
    if high & 0x40:
        param = code & 0xFF
        if param > 127:
            param -= 256
        return opcode, param, "byte", 1
    if high & 0x20:
        param = words[index + 1] if index + 1 < len(words) else 0
        return opcode, param, "word", 2
    return opcode, 0, "zero", 1


def read_scripts(repo):
    """Every .INF and every .INI of the packs of the CD.

    The .INF members are the scripts of the levels and of the game, the
    .INI members are the init scripts of the levels: the engine runs both
    of them, and the translation of the game needs both of them.
    """
    out = []
    for dirpath, dirnames, filenames in os.walk(os.path.join(repo, "game/_iso/DATA")):
        for fn in sorted(filenames):
            if fn.upper().endswith(".PAK"):
                path = os.path.join(dirpath, fn)
                with open(path, "rb") as fh:
                    raw = fh.read()
                for entry in pak_parse.parse_pak_bytes(raw):
                    if entry["name"].upper().endswith((".INF", ".INI")):
                        data = raw[entry["offset"]:entry["offset"] + entry["size"]]
                        out.append((entry["name"], os.path.basename(path), data))
    return out


def parse_text(chunk):
    """The table of the offsets and the names of the strings of the script.

    The table is a list of 16-bit big-endian offsets (the positions of the
    names in the chunk); the names follow the table, null-terminated.
    """
    if not chunk:
        return [], []
    best = None
    for count in range(0, min(len(chunk) // 2, 512) + 1):
        table = [struct.unpack(">H", chunk[2 * i:2 * i + 2])[0] for i in range(count)]
        tail = chunk[2 * count:]
        if tail and not tail.endswith(b"\x00"):
            continue
        names = tail.split(b"\x00")[:-1]
        if any(not name or not all(32 <= c < 127 for c in name) for name in names):
            continue
        pos, positions = 2 * count, []
        for name in names:
            positions.append(pos)
            pos += len(name) + 1
        if table != positions[:count]:
            continue
        if best is None or count > best[0]:
            best = (count, names, positions)
    if best is None:
        return [], []
    count, names, positions = best
    return names, positions


class Script(object):
    """One script of the game."""

    def __init__(self, name, pak, data):
        self.name = name
        self.pak = pak
        form_type, chunks = inv.read_iff(data)
        self.form_type = form_type.decode("latin1")
        self.text = chunks.get(b"TEXT", b"")
        self.ordr = inv.words_of(chunks.get(b"ORDR", b""))
        self.words = inv.words_of(chunks.get(b"DATA", b""))
        self.names, self.positions = parse_text(self.text)
        self.functions = []
        self.descriptors = {}
        self.starts = {}
        self.instructions = {}
        self.data_words = {}

    def layout(self):
        """The functions: the index, the descriptor, the code of the function.

        The code before the first descriptor is the main code of the script.
        """
        live = sorted((self.ordr[i], i) for i in range(len(self.ordr))
                      if self.ordr[i] != 0xFFFF)
        self.descriptors = dict((d, i) for d, i in live)
        self.main = {"index": None, "descriptor": None,
                     "start": 0, "end": live[0][0] if live else len(self.words)}
        for n, (descriptor, index) in enumerate(live):
            code_start = descriptor + 1
            code_end = live[n + 1][0] if n + 1 < len(live) else len(self.words)
            self.functions.append({"index": index, "descriptor": descriptor,
                                   "start": code_start, "end": code_end})
            self.starts[code_start] = index
        return self.functions

    def decode(self):
        """The instructions of the code; the descriptors are not code."""
        self.layout()
        regions = [self.main] + self.functions
        for region in regions:
            addr = region["start"]
            while addr < region["end"]:
                opcode, param, form, size = decode(self.words, addr)
                if addr + size > region["end"]:
                    break
                self.instructions[addr] = (opcode, param, form, size)
                addr += size
        covered = set()
        for addr, item in self.instructions.items():
            covered.add(addr)
            if item[3] == 2:
                covered.add(addr + 1)
        for addr in range(len(self.words)):
            if addr not in covered:
                self.data_words[addr] = self.words[addr]
        return self


def engine_text_args(repo):
    """The arguments of the calls of the engine that are the names of the files."""
    path = os.path.join(repo, "lolcore/game/script/script_lol.cpp")
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        lines = fh.read().splitlines()
    out = collections.defaultdict(set)
    current = None
    for line in lines:
        m = RE_FUNC.match(line)
        if m:
            current = m.group(1)
            continue
        if current is None:
            continue
        if line.startswith("}"):
            current = None
            continue
        for k in RE_TEXTARG.findall(line):
            out[current].add(int(k))
    return out


class Annotator(object):
    """The names of the calls of the engine, the ids and the strings."""

    def __init__(self, repo):
        self.repo = repo
        self.calls = script_ids.engine_calls(repo)
        self.names = dict((c["id"], c["name"]) for c in self.calls)
        self.sigs = dict((c["id"], c) for c in self.calls)
        self.domains = script_ids.build_domains(repo)
        self.by_id = {}
        for domain, info in self.domains.items():
            table = {}
            for entry in info["ids"]:
                for key in ("id", "file_index", "string_id"):
                    value = entry.get(key)
                    if isinstance(value, int):
                        table.setdefault(value, entry.get("name"))
            self.by_id[domain] = table
        self.strings = script_ids.Strings(repo)
        self.text_args = engine_text_args(repo)
        self.level = 1

    def resolve(self, role, value):
        """The name of a constant: by the domain of the role of the argument."""
        if value is None:
            return None
        domain = script_ids.domain_of_role(role)
        if domain and domain in self.by_id:
            name = self.by_id[domain].get(value)
            if name:
                return name
        if role and "string" in role.lower():
            text = self.strings.get(value, self.level)
            if text:
                return '"%s"' % text
        return None

    def is_text(self, call_name, pos):
        return pos in self.text_args.get(call_name, ())

    def name_of(self, script, value):
        """The name of the resource of the script: by its index in TEXT."""
        if 0 <= value < len(script.names):
            return script.names[value]
        return None


def eval_op(op, val1, val2):
    """The operation of the EMC: the interpreter of the port, op_eval.

    The port: lolcore/game/script/script.cpp, EMCInterpreter::op_eval.
    The first value is the one that was pushed last (the top of the
    stack), and the operations are not symmetric: the subtraction is
    val2 - val1, the division is val2 / val1, the shift is val2 >> val1.
    """
    if val1 is None or val2 is None:
        return None
    if op == 0:
        return 1 if (val2 and val1) else 0
    if op == 1:
        return 1 if (val2 or val1) else 0
    if op == 2:
        return 1 if val1 == val2 else 0
    if op == 3:
        return 1 if val1 != val2 else 0
    if op == 4:
        return 1 if val1 > val2 else 0
    if op == 5:
        return 1 if val1 >= val2 else 0
    if op == 6:
        return 1 if val1 < val2 else 0
    if op == 7:
        return 1 if val1 <= val2 else 0
    if op == 8:
        return val1 + val2
    if op == 9:
        return val2 - val1
    if op == 10:
        return val1 * val2
    if op == 11:
        return val2 // val1 if val1 else None
    if op == 12:
        return val2 >> val1
    if op == 13:
        return val2 << val1
    if op == 14:
        return val1 & val2
    if op == 15:
        return val1 | val2
    if op == 16:
        return val2 % val1 if val1 else None
    if op == 17:
        return val1 ^ val2
    return None


def negate_op(op, value):
    """The negation of the EMC: the interpreter of the port, op_negate."""
    if value is None:
        return None
    if op == 0:
        return 0 if value else 1
    if op == 1:
        return -value
    if op == 2:
        return ~value
    return None


def simulate(script, region, annot):
    """The arguments of the calls: the stack of the function is simulated.

    The first argument of a call is the value that was pushed last (the
    convention of the engine: the arguments are pushed in the reverse order).
    The slots of the frame are remembered, so that a value that was put into
    a slot and taken out of it again is known.
    """
    args = {}
    stack = []
    slots = {}
    addr = region["start"]
    while addr < region["end"]:
        item = script.instructions.get(addr)
        if item is None:
            break
        opcode, param, form, size = item
        if opcode in OP_PUSH:
            stack.append(param)
        elif opcode == OP_ADDSP:
            for _ in range(param):
                if stack:
                    stack.pop()
        elif opcode == OP_SUBSP:
            for _ in range(param):
                stack.append(None)
        elif opcode == OP_POP:
            value = stack.pop() if stack else None
            if opcode in (10, 11) and value is not None:
                slots[param] = value
        elif opcode in OP_PUSHREG:
            if opcode == 5:
                stack.append(None)
            else:
                stack.append(slots.get(param))
        elif opcode == OP_PUSHRET:
            if param == 0:
                stack.append(None)
            else:
                stack.append(None)
                stack.append(None)
                slots = {}
        elif opcode == 8:
            if param == 1:
                if stack:
                    stack.pop()
                if stack:
                    stack.pop()
            elif stack:
                stack.pop()
        elif opcode == OP_NEGATE:
            if stack:
                stack[-1] = negate_op(param, stack[-1])
        elif opcode == OP_EVAL:
            val1 = stack.pop() if stack else None
            val2 = stack.pop() if stack else None
            stack.append(eval_op(param, val1, val2))
        elif opcode == OP_SETRETANDJMP:
            if stack:
                stack.pop()
            if stack:
                stack.pop()
        elif opcode == OP_SYSCALL:
            ident = param & 0xFF
            sig = annot.sigs.get(ident)
            arity = sig["arity"] if sig else 0
            values = []
            for pos in range(arity):
                if len(stack) > pos:
                    values.append(stack[len(stack) - 1 - pos])
                else:
                    values.append(None)
            args[addr] = (ident, values, sig)
        addr += size
    return args


def label_of(addr):
    return "L%04X" % addr


def render(script, addr, item, annot, calls):
    """The line of the listing of one instruction."""
    opcode, param, form, size = item
    name = MNEMONICS[opcode]
    comment = ""
    if opcode == OP_JMP:
        target = param
        text = "%s %s" % (name, label_of(target))
        if target in script.starts:
            comment = "the call of the function %d" % script.starts[target]
        elif target == 0:
            comment = "the call of the main code of the script"
        else:
            comment = "the jump"
    elif opcode == OP_IFNOTJMP:
        target = param & 0x7FFF
        text = "%s.w %s" % (name, label_of(target))
        comment = "the jump to %s if the value is false" % label_of(target)
        if not param & 0x8000:
            comment += " (the bit 15 of the word is not set)"
    elif form == "word":
        text = "%s.w %d" % (name, param)
    elif form == "zero":
        text = "%s.0" % name
    else:
        text = "%s %d" % (name, param)
    if opcode == OP_SYSCALL:
        ident = param & 0xFF
        cname = annot.names.get(ident, "(unknown)")
        args = []
        for pos, value in enumerate(calls.get(addr, (0, [], None))[1]):
            role = None
            if annot.sigs.get(ident) and pos < len(annot.sigs[ident]["args"]):
                role = annot.sigs[ident]["args"][pos]["role"]
            item_txt = "?" if value is None else str(value)
            if annot.is_text(cname, pos) and value is not None:
                res = annot.name_of(script, value)
                if res:
                    item_txt += ' "%s"' % res
            else:
                name_of = annot.resolve(role, value)
                if name_of:
                    item_txt += " %s" % name_of
            args.append(item_txt)
        comment = "%s(%s)  [the id %d]" % (cname, ", ".join(args), ident)
    elif opcode == 5:
        comment = "the register %d" % param
    elif opcode in OP_BPNEG or opcode in OP_BPADD:
        comment = "the frame"
    elif opcode == OP_EVAL:
        comment = "the operation %d" % param
    return text, comment


def listing(script, annot):
    """The listing of the script: the functions, the instructions, the data."""
    out = []
    out.append("; Lands of Lore: the script %s (the pack %s), the type %s"
               % (script.name, script.pak, script.form_type))
    out.append("; the strings (TEXT): %d names" % len(script.names))
    out.append("; the code (DATA): %d words" % len(script.words))
    out.append("; the functions (ORDR): %d (%d free)"
               % (len(script.functions),
                  len([x for x in script.ordr if x == 0xFFFF])))
    out.append("; the disassembler: tools/script_disasm.py")
    out.append("")

    starts = {}
    for func in script.functions:
        starts[func["start"]] = func["index"]
    script.starts = starts
    targets = set()
    for addr, (opcode, param, form, size) in script.instructions.items():
        if opcode == OP_JMP:
            targets.add(param)
        elif opcode == OP_IFNOTJMP:
            targets.add(param & 0x7FFF)
    labels = dict((a, label_of(a)) for a in targets | set(starts))

    funcs = dict((f["start"], f) for f in script.functions)
    calls = {}
    addr = 0
    while addr < len(script.words):
        if addr == script.main["start"] and script.main["end"] > addr:
            out.append("=== the main code of the script: the words %d..%d"
                       % (script.main["start"], script.main["end"] - 1))
            calls = simulate(script, script.main, annot)
        func = funcs.get(addr)
        if func is not None:
            out.append("=== the function %d: the descriptor 0x%04X at the word %d, "
                       "the code at %d" % (func["index"], script.words[func["descriptor"]],
                                           func["descriptor"], func["start"]))
            calls = simulate(script, func, annot)
        if addr in script.descriptors:
            word = script.words[addr]
            out.append("%04X: %04X  .word %-13d ; the mask of the trigger of the function %d"
                       % (addr, word, word, script.descriptors[addr]))
            addr += 1
            continue
        item = script.instructions.get(addr)
        if item is None:
            word = script.words[addr]
            out.append("%04X: %04X  .word %-13d ; the data of the script"
                       % (addr, word, word))
            addr += 1
            continue
        if addr in labels:
            out.append("%s:" % labels[addr])
        opcode, param, form, size = item
        text, comment = render(script, addr, item, annot, calls)
        comment = " ".join(comment.split())
        line = "%04X: %04X  %-18s" % (addr, script.words[addr], text)
        if comment:
            line += "; %s" % comment
        out.append(line)
        if size == 2:
            out.append("%04X: %04X  .word %d" % (addr + 1, script.words[addr + 1],
                                                  script.words[addr + 1]))
        addr += size
    return "\n".join(out) + "\n"


def assemble(text):
    """The listing back into the words of the code.

    The words are rebuilt from the mnemonics and the operands; the column of
    the raw words of the listing is not used (it is there for the reader).
    """
    words = []
    expect = 0
    lines = [l.rstrip() for l in text.splitlines()]
    index = 0
    while index < len(lines):
        raw = lines[index]
        index += 1
        line = raw
        if not line or line.startswith(";") or line.startswith("==="):
            continue
        if RE_LABEL.match(line):
            continue
        code, sep, comment = line.partition(";")
        m = RE_LINE.match(code.strip())
        if not m:
            raise ValueError("the line is not of the listing: %r" % raw)
        addr = int(m.group(1), 16)
        mnem = m.group(3)
        operand = (m.group(4) or "").strip()
        if addr != expect:
            raise ValueError("the address %04X is not the expected %04X" % (addr, expect))
        if mnem == ".word":
            value = int(operand, 0)
            words.append(value & 0xFFFF)
            expect = addr + 1
            continue
        base = mnem[:-2] if mnem.endswith(".w") or mnem.endswith(".0") else mnem
        opcode = OPCODE_OF.get(base)
        if opcode is None:
            raise ValueError("the unknown mnemonic %r" % mnem)
        if mnem.endswith(".w"):
            # the immediate word is the next line of the listing
            if index >= len(lines):
                raise ValueError("the immediate word is missing at %04X" % addr)
            nxt = lines[index]
            index += 1
            ncode, _, _ = nxt.partition(";")
            m2 = RE_LINE.match(ncode.strip())
            if not m2 or m2.group(3) != ".word":
                raise ValueError("the immediate word is missing at %04X" % addr)
            if int(m2.group(1), 16) != addr + 1:
                raise ValueError("the immediate word is at the wrong place at %04X" % addr)
            immediate = int((m2.group(4) or "0").strip(), 0) & 0xFFFF
            if opcode == OP_IFNOTJMP:
                # the compiler keeps the bit 15 in the word of the branch
                target = int(operand[1:], 16)
                if immediate != (0x8000 | (target & 0x7FFF)):
                    raise ValueError("the word of the branch does not match at %04X" % addr)
            else:
                value = int(operand, 0) if operand else 0
                if immediate != (value & 0xFFFF):
                    raise ValueError("the immediate word does not match at %04X" % addr)
            words.append(0x2000 | (opcode << 8))
            words.append(immediate)
            expect = addr + 2
            continue
        if mnem.endswith(".0"):
            words.append(opcode << 8)
            expect = addr + 1
            continue
        if opcode == OP_JMP:
            target = int(operand.strip()[1:], 16)
            words.append(0x8000 | (target & 0x7FFF))
            expect = addr + 1
            continue
        value = int(operand.strip(), 0) if operand else 0
        if not (-128 <= value <= 127):
            raise ValueError("the parameter %d does not fit in the byte" % value)
        words.append(0x4000 | (opcode << 8) | (value & 0xFF))
        expect = addr + 1
    return words


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=REPO_DEFAULT)
    ap.add_argument("--script", default=",".join(PILOT))
    ap.add_argument("--out", default=None)
    ap.add_argument("--check", action="store_true",
                    help="assemble the listings back and compare with the original")
    args = ap.parse_args()

    wanted = [s.strip().upper() for s in args.script.split(",") if s.strip()]
    annot = Annotator(args.repo)
    scripts = []
    for name, pak, data in read_scripts(args.repo):
        if wanted and name.upper() not in wanted:
            continue
        scripts.append(Script(name, pak, data).decode())

    for script in scripts:
        text = listing(script, annot)
        words = len(script.words)
        covered = len(script.words) - len(script.data_words)
        if args.out:
            path = os.path.join(args.repo, args.out, script.name + ".asm")
            directory = os.path.dirname(path)
            if directory and not os.path.isdir(directory):
                os.makedirs(directory)
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(text)
            print("%-12s %6d words, %5d instructions, %5d words of the data -> %s"
                  % (script.name, words, len(script.instructions),
                     len(script.data_words), path))
        else:
            print(text)

    if args.check:
        print()
        print("=== the round trip: the listing back into the bytes of DATA")
        ok = True
        for script in scripts:
            text = listing(script, annot)
            words = assemble(text)
            same = words == script.words
            ok = ok and same
            print("  %-12s %d words: %s" % (script.name, len(script.words),
                                             "the same" if same else "DIFFERENT"))
            if not same:
                for i, (a, b) in enumerate(zip(words, script.words)):
                    if a != b:
                        print("    the word %d: %04X != %04X" % (i, a, b))
                        break
        print("  the round trip: %s" % ("ok" if ok else "FAILED"))
        return 0 if ok else 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
