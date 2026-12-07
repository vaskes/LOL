#!/usr/bin/env python3
"""The independence gate of lolcore.

The core was taken out of the framework it used to sit on. What is left of
the framework must not be in the core: no framework header, no framework
namespace. This script walks lolcore/, looks at every #include and at every
framework symbol in the code, and tells the build whether the core still
stands on its own.

    exit 0 — the core is independent
    exit 1 — the core still leans on the framework; every hit is listed

The scan of the code ignores comments and string literals: a name that is
only prose in a comment is not a dependency. The scan of the includes does
not: an #include is a dependency whatever is written around it.
"""

import os
import re
import sys

# The framework namespaces the core must not name.
FORBIDDEN_NAMESPACES = ("Common", "GUI", "Graphics", "Audio", "Image", "FS", "Events")

# The namespaces of this project. A name that the framework owns may be
# ours as well, as long as it is ours: the game's own GUI class lives in
# the game's namespace, and that is the game's class, not the framework's.
OWN_NAMESPACES = ("Kyra", "lol")

# The names the core itself owns inside its own namespace. Only these may
# shadow a framework namespace.
OWN_CLASSES = {"Kyra": {"GUI"}}

# The top level directories of the framework. An include that starts with
# one of them is an include of the framework. The names of the standard C++
# library are not in this list: <map> and <list> are the standard headers.
FRAMEWORK_ROOTS = (
    "common", "graphics", "gui", "audio", "video", "image", "events", "fs",
    "midi", "engine", "engines", "backends", "base", "sound", "tokenizer",
    "utilities", "intern", "postmidisynth", "synthesizer", "coroutine",
    "multiconf", "config-manager", "memstream", "savegameloader", "unicode",
    "regexp", "mixer", "sequencer", "soundfont", "fonts", "dialogs",
    "wav", "aiff", "flac", "vorbis", "mpeg", "avi", "mp3",
)

SOURCE_SUFFIXES = (".c", ".cc", ".cpp", ".cxx", ".h", ".hh", ".hpp", ".hxx", ".inc")

# The headers that the tree generates for its own tools.  They are not in the
# tree, but they are ours: tools/script_stubs.py writes the table of the
# calls of the engine into them.
OWN_GENERATED = ("emc_stubs.h",)

INCLUDE_RE = re.compile(r'^[ \t]*#[ \t]*include[ \t]*(?:"([^"]+)"|<([^>]+)>)', re.MULTILINE)


def strip_code(text):
    """The code of a file without its comments and its string literals."""
    out = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c == '/' and i + 1 < n and text[i + 1] == '/':
            j = text.find('\n', i)
            i = n if j < 0 else j
        elif c == '/' and i + 1 < n and text[i + 1] == '*':
            j = text.find('*/', i + 2)
            i = n if j < 0 else j + 2
        elif c in ('"', "'"):
            quote = c
            i += 1
            while i < n:
                if text[i] == '\\':
                    i += 2
                    continue
                if text[i] == quote:
                    i += 1
                    break
                i += 1
            out.append(' ')
        else:
            out.append(c)
            i += 1
    return ''.join(out)


def namespace_events(code):
    """The namespace context of the code, as (position, stack) events."""
    events = []
    opens = []
    depth = 0
    pattern = re.compile(r'\bnamespace\s+([A-Za-z_]\w*)\s*\{|\{|\}')
    for m in pattern.finditer(code):
        token = m.group(0)
        if token == '{':
            depth += 1
        elif token == '}':
            depth -= 1
            while opens and opens[-1][0] > depth:
                opens.pop()
            events.append((m.start(), tuple(name for _, name in opens)))
        else:
            depth += 1
            opens.append((depth, m.group(1)))
            events.append((m.start(), tuple(name for _, name in opens)))
    return events


def stack_at(events, position):
    stack = ()
    for pos, names in events:
        if pos > position:
            break
        stack = names
    return stack


def is_ours(name, stack, prefix):
    """True when the name is this project's own and not the framework's."""
    if prefix:
        return True
    if not stack:
        return False
    outer = stack[-1]
    if outer not in OWN_NAMESPACES:
        return False
    return name in OWN_CLASSES.get(outer, ())


def check_includes(path, text, roots):
    """The framework includes of one file."""
    problems = []
    base = os.path.dirname(path)
    # A quoted include is looked up the way the compiler looks it up: in
    # the directory of the file first, then in the include paths.
    lookups = (base,) + tuple(roots)
    for m in INCLUDE_RE.finditer(text):
        target = m.group(1) if m.group(1) is not None else m.group(2)
        line = text.count('\n', 0, m.start()) + 1
        if m.group(1) is None:
            # An angle include is a system header, unless it names the
            # framework's own directory.
            first = target.split('/')[0]
            if first in FRAMEWORK_ROOTS:
                problems.append((line, "include of the framework: <%s>" % target))
            continue
        first = target.split('/')[0]
        if first in FRAMEWORK_ROOTS:
            problems.append((line, "include of the framework: \"%s\"" % target))
            continue
        if target in OWN_GENERATED:
            continue
        # A quoted include must be a file of this project.
        if not any(os.path.exists(os.path.join(root, target)) for root in lookups):
            problems.append((line, "include that is not ours: \"%s\"" % target))
    return problems


def check_symbols(path, code):
    """The framework symbols of one file."""
    problems = []
    events = namespace_events(code)
    for name in FORBIDDEN_NAMESPACES:
        token = name + "::"
        pos = 0
        while True:
            pos = code.find(token, pos)
            if pos < 0:
                break
            line = code.count('\n', 0, pos) + 1
            prefix = code[:pos]
            stack = stack_at(events, pos)
            # The name belongs to us when it is written with our own
            # namespace in front of it, or when it sits inside our own
            # namespace and we own that class there.
            ours = False
            if prefix.endswith("Kyra::") or prefix.endswith("lol::"):
                ours = True
            elif is_ours(name, stack, None):
                ours = True
            if not ours:
                problems.append((line, "framework symbol: %s" % token))
            pos += len(token)
    # A namespace of the framework declared by us is the framework's name
    # in our tree, and that is the same dependency with another spelling.
    for m in re.finditer(r'\bnamespace\s+([A-Za-z_]\w*)\s*\{', code):
        name = m.group(1)
        if name not in FORBIDDEN_NAMESPACES:
            continue
        line = code.count('\n', 0, m.start()) + 1
        stack = stack_at(events, m.start())
        if not is_ours(name, stack, None):
            problems.append((line, "framework namespace declared here: namespace %s" % name))
    return problems


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    project = os.path.dirname(root)
    roots = (root, os.path.join(project, "host", "linux"))

    files = []
    for base, dirs, names in os.walk(root):
        dirs.sort()
        for name in sorted(names):
            if name.endswith(SOURCE_SUFFIXES):
                files.append(os.path.join(base, name))

    violations = []
    for path in files:
        rel = os.path.relpath(path, project)
        with open(path, "r", encoding="utf-8", errors="replace") as handle:
            text = handle.read()
        code = strip_code(text)
        for line, message in check_includes(rel, text, roots) + check_symbols(rel, code):
            violations.append((rel, line, message))

    print("lolcore: the independence gate")
    print("  files scanned: %d" % len(files))
    if violations:
        print("  the core still leans on the framework:")
        for rel, line, message in violations:
            print("    %s:%d  %s" % (rel, line, message))
        print("  violations: %d" % len(violations))
        return 1

    print("  no framework include, no framework namespace")
    print("  violations: 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
