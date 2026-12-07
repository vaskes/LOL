# Lua 5.4.8 — the language of the scripts of the game

The port runs the scripts of the game in Lua, so the tree carries the
interpreter of Lua: the port does not depend on the Lua of the system, and
the same sources build on every platform the port is built for.

    version   5.4.8
    source    https://www.lua.org/ftp/lua-5.4.8.tar.gz
    licence   MIT (the copyright is at the top of every source file)

The files of `src/` are the sources of Lua, with one change:

  * `luaconf.h` does not define `LUA_USE_LINUX`: the port does not want
    the dynamic loader of the system and the line editing of the shell, and
    the build has to be the same on every platform.

The libraries of the system are not built: the scripts of the game need the
base, the math, the string and the table, and the game does not want the
files, the processes, the packages, the coroutines and the debug.  The files
of these libraries are therefore not in the build: `linit.c`, `loslib.c`,
`liolib.c`, `loadlib.c`, `lcorolib.c` and `ldblib.c`.

The copyright of the game (Westwood Studios, 1994) is not here: this is the
language of the scripts, not the game.

## The licence of Lua

    Copyright (C) 1994-2025 Lua.org, PUC-Rio.

    Permission is hereby granted, free of charge, to any person obtaining a
    copy of this software and associated documentation files (the "Software"),
    to deal in the Software without restriction, including without limitation
    the rights to use, copy, modify, merge, publish, distribute, sublicense,
    and/or sell copies of the Software, and to permit persons to whom the
    Software is furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included
    in all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
    OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
    MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN
    NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
    DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
    OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE
    USE OR OTHER DEALINGS IN THE SOFTWARE.
