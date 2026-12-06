# W10 — the game logic of Lands of Lore in Lua (the pilot: the intro, the selection of the character, Gladstone Keep)

Date: 03.12.2026.  The task of the operator: the whole logic of the game is
in the pseudo-assembly of the scripts of the game; without a readable
translation of it there is no sense to move the port to another platform or
to another engine.

## What the code is (measured)

The game logic is not in the code of the port: it is in the 31 script files
of the packs of the CD:

| the script | the pack | what it drives |
|---|---|---|
| `ITEM.INF` | STARTUP.PAK | the things of the heroes and the selection of the character (the chargen) |
| `ONETIME.INF` | STARTUP.PAK | the events that happen once: the intro and the prologue |
| `LEVEL1.INF` … `LEVEL29.INF` | L01.PAK … L29.PAK | the levels |

Every script is an IFF file of the type `EMC2` with three chunks:

* `TEXT` — the strings of the script (3 847 bytes in all);
* `ORDR` — the table of the functions: for every function the index of the word
  of `DATA` where it begins (the values `0xFFFF` are the free functions: 1026
  slots in a level script, 924…1013 of them free);
* `DATA` — the code: the words of the instructions (108 508 words in all).

The word is 16-bit and big-endian (the port reads it with `READ_BE_UINT16`).
The instruction is decoded in `EMCInterpreter::run()`
(`lolcore/game/script/script.cpp:205`): the high byte of the word holds the
opcode in the low five bits (0…18) and the form of the parameter in the
three high bits:

| the bit | the form |
|---|---|
| `0x80` | the absolute jump: the opcode is 0 (`op_jmp`), the parameter is the 15-bit address |
| `0x40` | the parameter is the signed byte of the low half of the word |
| `0x20` | the parameter is the next word of `DATA` |
| `0x00` | the parameter is 0 |

The machine is a stack machine with registers and a frame pointer (`bp`): the
stack (`push`/`pop`), the registers (`pushReg`/`popReg`), the arguments and
the locals of the frame (`pushBPAdd`/`pushBPNeg`), the call and the return
(`op_pushRetOrPos`/`op_popRetOrPos`), the arithmetic and the comparison
(`eval`).

**The shape of the program.** The engine owns the state (the scenes, the
blocks, the actors, the monsters, the timers, the dialogues, the
animations); the scripts are the behaviour layer over it. The two call each
other:

* the engine calls a function of the script **by its index** in the table
  `ORDR` (the handlers of the level: the entry, the triggers, the actions);
* the script calls the engine through `op_sysCall(id)`, where the id is the
  index in the table of the engine functions `setupOpcodeTable()`
  (`lolcore/game/script/script_lol.cpp`): 223 ids, of which the scripts call
  **167**.

So it is neither a state machine written in the script nor a generator of
events: it is a **reaction layer** — the engine is the state machine, the
script decides what happens in it and when.

The census (the tools `tools/script_inventory.py` and `tools/script_api.py`):
108 508 words of the code, about 97 600 instructions; `push` 40 915,
`addSP` 13 003, `sysCall` 11 389, `eval` 6 334, `pushRetOrPos` 6 214,
`jmp` 4 873, `ifNotJmp` 3 741.  One id of the engine (126) is called by the
scripts and is **not implemented** (one call).

## The decisions of the operator (03.12.2026)

1. **The language is Lua**: it is small, it is embedded in the port and in
   UE5, and it fits Android.
2. **The pilot is the block the operator runs in every test**: the intro, the
   selection of the character and Gladstone Keep — the scripts `ONETIME.INF`,
   `ITEM.INF` and `LEVEL1.INF` (12 095 words, about 10 700 instructions, 11 %
   of the code).  When the pilot works, the rest of the levels follow.
3. **The dictionaries of the ids come before the code**, and the numbering of
   the original game is preserved: the ids that the game keeps in hex are
   written in dec, and the cross-referencing of the assets and the objects is
   kept.
4. **The first consumer is the port of Linux**, the export to UE5 follows.

## The waves and their gates

### W10.1 — the dictionaries of the ids

The source: the 80 tables of the static resources
(`port/data/static-data-v2.json`, the build `05010001` of the CD) — the
characters (943, 953…958), the monsters (959…968), the things (970, 974,
975), the sounds (944…949), the music (946), the shapes and the animations
(951, 969, 971, 973), the spells (950), the buttons (990…998), the blocks
and the scenes (132…146, 976…985), the strings (1001, 1008).

The gate: every id of every domain has a name, a type and the number of the
original game; every number of the scripts is classified against the
dictionaries (an id of a domain, a literal, a local).

**The state (03.12.2026).** The tool `tools/script_ids.py` writes the
dictionary (`game/data/ids/ids.json`) and classifies the constants of the
scripts of the pilot against it:

| the domain | the ids | the source |
|---|---|---|
| the characters | 9 | `kLoLCharacterDefs` (the names of the heroes; the sign of the id is kept as it is) |
| the things | 46 | `kLoLItemPrices` (the prices) and the definitions of the script `ITEM.INF` |
| the sounds | 500 | `kLoLIngameSfxIndex` |
| the music | 80 | `kLoLMusicTrackMap` (the names are `LORE01a-2` and the like) |
| the shapes | 276 | `kLoLGameShapeMap` |
| the spells | 17 | `kLoLSpellProperties` (the names from the strings of the game) |
| the buttons | 95 | `kLoLButtonDefs` |
| the places of the inventory | 11 | `kLoLInventoryDesc` |
| the calls of the engine | 223 | `setupOpcodeTable()` and the signature of every call |
| the things of every hero | 36 | `kLoLCharDefsMan`…`kLoLCharDefsAkshel` |

**The things are defined by the script itself:** the call
`olol_setItemProperty` carries the id of the thing, the number of the string
of its name, its shape and its type — so the 46 things of the game are named
from the strings of the game (`Illegal Item`, `Poison dart`, `Arrow`,
`Quarrel`, `Shurikan`, `Muck`, `Spit`, `Ice Bolt`, `Spike`…).

**The ids of the domains share one numeric space:** the number 5 is a sound, a
shape, a button and a thing at the same time.  So the sense of a constant is
not in its value but in the call that takes it: the tool extracts the
**signature of every call of the engine** (the number of the arguments and the
role of every argument, from the line of the trace of the engine), and the
classification is done by the place of the call.

**The calling convention** (the same as in the trace of the operator): the
arguments are pushed in the reverse order (the first argument of the call is
pushed last), the call is `op_sysCall(id)`, and the call drops the arguments
with `op_addSP(n)`.

**The call 126.**  The scripts call it once: `LEVEL2.INF`, the word 0x01B9,
without arguments.  The port does not implement it, and the upstream of
ScummVM does not implement it either (`OpcodeUnImpl()` between
`olol_dummy1` and `olol_suspendMonster` of the table of the engine): the
gap is the same in the port and in the upstream.  The interpreter of the EMC
gives the value zero to the call, and the translation calls the placeholder
of the name (`olol_unimplemented_126`), which the runtime gives the zero
too: the two paths agree.

### W10.2 — the disassembler of the pilot

Every function of the three scripts in a readable listing: the calls of the
engine by their names, the ids by their names, the control flow with the
labels, the strings.

The gate: the listing covers 100 % of the bytes of `DATA` (the rest is marked
as the data of the script), and the assembler of the tool assembles the
listing back into the bytes of `DATA` — the bytes are equal.

**The state (03.12.2026).** The tool `tools/script_disasm.py` writes the
listing of a script and assembles it back; the check
`docs/port/acceptance/check_script_listing.py` proves that the listing loses
nothing:

| the script | the words of DATA | the instructions | the descriptors | the names |
|---|---|---|---|---|
| `ONETIME.INF` | 4 701 | 3 941 | 1 | 0 |
| `ITEM.INF` | 2 498 | 2 267 | 31 | 6 |
| `LEVEL1.INF` | 4 896 | 4 428 | 45 | 35 |

The listing of the pilot: `docs/port/scripts/ONETIME.INF.asm`, `ITEM.INF.asm`,
`LEVEL1.INF.asm` (476 KB).  The round trip is green for all the 31 scripts of
the game, not only for the pilot.

**What the wave measured about the format.**

* **The table of the functions.** `ORDR[i]` is the index of the word of `DATA`
  where the *descriptor* of the function `i` stands.  The descriptor is the
  mask of the trigger of the function: the engine reads the word before the
  code and runs the function only when the mask and the flags of the trigger
  have a common bit (`*(scriptState.ip - 1) & flags`, upstream
  `runLevelScriptCustom`).  The code of the function begins at the *next*
  word: the port starts the function at `data[ORDR[i] + 1]` — the branch of
  `kGameLol`, not the branch of `kGameKyra1` (the port keeps its own id for
  LoL: `lol::kGameLol = 4`).
* **The main code.** The words before the first descriptor are the main code
  of the script.  It has no index in the table, and the functions of the
  table call it: the function 0 of `ITEM.INF` jumps to the word 0.  The
  decode of this region is in sync in all the 31 scripts.
* **The strings.** The chunk `TEXT` is a table of the offsets of the names
  (16-bit, big-endian) and the names follow the table, null-terminated
  (`ITEM.INF`: 6 names, `LEVEL1.INF`: 35).  The engine takes a name by its
  index in the table (`stackPosString(x)`).
* **The two pushes.** The opcode 3 pushes a word (the values 128…65280, the
  form 0x20 of the byte), the opcode 4 pushes a signed byte (-100…127, the
  form 0x40).  The interpreter treats both as `op_push`.
* **The branch.** The compiler keeps the bit 15 in the word of `ifNotJmp`
  (the address of the target is in the low 15 bits); the port masks it
  (`_parameter &= 0x7FFF`).

### W10.3 — the translation to Lua

The disassembler becomes a translator: the same functions, the same calls, the
same order of the operations; the names of the engine calls and of the ids
come from the dictionaries.

The gate: the trace of the engine (the sequence of the calls and their
arguments) of the Lua path is equal to the trace of the EMC path on the
scenarios of the acceptance of the pilot.

**The state (03.12.2026).** The wave is closed.

* the translator `tools/script_lua.py` writes the translation of a script
  into `docs/port/scripts/<name>.lua`: a module with the functions of the
  code, the state of the script (the thirty registers and the value of the
  last call) and the list of the entries;
* the oracle `lolcore/tools/check_emc_trace.cpp` runs the interpreter of the
  port (the EMC of `lolcore/game/script/script.cpp`, unchanged) over the
  scripts of the game, with the calls of the engine replaced by the stubs of
  the table of `tools/script_stubs.py`, and writes the trace of the calls of
  the engine;
* the runner `docs/port/acceptance/emc_trace.lua` runs the translation and
  writes the same trace;
* the gate `docs/port/acceptance/check_script_trace.py` (the target
  `emc-trace-check` of the Makefile) compares the two traces.

| the runs | the calls of the engine | the difference |
|---|---|---|
| 153 | 796 | none |

The runs are the functions of the table `ORDR` of the three scripts of the
pilot, with the masks of the trigger that the engine uses (0xFFFF, 0x02,
0x04, 0x08, 0x40, 0x80, 0x100, 0x200, 0x400, 0x800, 0x8000): a function runs
when the mask of the function and the mask of the call have a common bit (the
port: `*(scriptState.ip - 1) & flags`).

**What the wave measured about the format.**

* **The values are the integers of 16 bits.** The stack, the frame, the
  registers and the value of the last call hold the signed 16 bits: the word
  that `push` pushes is a signed value (`push 32768` is -32768), the
  arithmetic of `eval` wraps, and the value that the engine returns is cut
  to 16 bits.  The zero is false in the EMC and true in Lua, so every
  condition is a comparison with the zero.
* **The arguments of a call are the top of the stack.** The engine reads the
  arguments of a call with `stackPos(0)`, `stackPos(1)`, ...: the first
  argument of the call is the last value that the script has pushed.  The
  formal parameters of a subroutine of the script are the same: the first
  formal parameter is the top of the stack (the port: `pushBPAdd(k)` reads
  `stack[bp + k - 1]`, and the frame begins at the last value that is
  pushed).
* **The arguments stay on the stack.** Neither the engine nor a subroutine
  drops the arguments: the caller does it with `addSP` after the call.  The
  translation keeps them on the stack until then.
* **The frame.** The locals of a function are the cells of the frame
  (`popBPNeg(k)` writes `stack[bp - k - 2]`), and they live as long as
  the call: a subroutine has its own locals.  The translation gives every
  entry of the code its own locals and its own formal parameters.
* **The registers.** Thirty of them (`regs[30]`); the pilot uses the
  registers 0…7.  The engine writes them before the call
  (`runLevelScriptCustom`).
* **The names of the calls.** The table of the engine has 223 ids, and some
  names are in it twice (`olol_dummy0` is the id 62 and the id 190): the
  name is the identity of the call, and the first id of the name is its
  number.

**What the gate found.** The traces of the oracle and of the translation were
not equal at the first run; the differences were the bugs of the translation:

* a block that ends at the address of a target lost its `jmp` (the check of
  the target came before the check of the jump), so the code fell through
  instead of jumping;
* the calls of the engine and the calls of the subroutines took their
  arguments in the reverse order (the first argument is the top of the
  stack, not the bottom);
* the arguments of a call were dropped from the stack at the call, and the
  `addSP` of the caller dropped the values that were under them;
* the formal parameters of the entries were not declared, and the values of
  the EMC were not cut to 16 bits (the constants of `push` and the
  arithmetic);
* the value of the last call after a call of a subroutine was the value
  before the call, and not the value that the subroutine leaves behind.

**What the wave did not close.** 24 of the 31 scripts of the game translate
without a difference; the seven others
(`LEVEL2`, `LEVEL3`, `LEVEL12`, `LEVEL14`, `LEVEL21`, `LEVEL22`,
`LEVEL24`) call the engine with fewer arguments than the engine function
reads (the port reads the cells that are deeper in the stack: the cells of
the caller).  The translation of a structured code does not have those cells:
it needs the stack of the EMC itself, cell by cell.  That is the work of the
next wave, together with the runtime of Lua in the port.

### W10.4 — the runtime of Lua in the port

The port loads the Lua scripts instead of the .INF; the engine calls the
functions of the scripts by their names; the scripts call the 167 functions
of the engine through the same names.

The gate: the scenario of the acceptance of the operator (the intro, the
selection of the character, Gladstone Keep) is the same as with the EMC path:
the same frames, the same log, the same sound.

**The state (03.12.2026).** The runtime is written, the port runs the scripts
in Lua when it is asked to, the gate of the operator is green, and the
translator translates 24 of the 31 scripts of the game (22 of the 29 levels
and the two scripts of the startup).

* the tree carries the interpreter of Lua 5.4.8 (`lolcore/extern/lua/`), so
  the port does not depend on the Lua of the system and builds the same way
  on every platform;
* the runtime `lolcore/game/script/script_lua.{h,cpp}` loads the
  translation of a script, keeps its state (the thirty registers and the
  value of the last call) and calls the functions of the table ORDR;
* the bridge: the scripts call the engine by their names, and the runtime
  builds the state of the EMC (the frame of the call, the table of the
  strings, the registers) and calls the function of the engine through the
  table of the engine, so the function reads the same values it reads in
  the EMC path;
* the tool `lolcore/tools/check_lua_runtime.cpp` runs the runtime over the
  runs of the acceptance and writes the trace of the calls of the engine;
* the gate `docs/port/acceptance/check_script_trace.py` compares the three
  traces: the oracle (the EMC of the port), the translation (the Lua of the
  system) and the runtime (the Lua of the port);
* the engine runs the scripts through the runtime when the port is asked for
  it (`--script-runtime=lua`): the names of the calls of the engine are in
  the table of the engine itself (`setupOpcodeTable()`), so there is one
  table of the calls and not two;
* the gate `docs/port/acceptance/check_script_runtime.py` (the target
  `lua-runtime-check` of the Makefile) runs the port twice, with the path of
  the EMC and with the path of the Lua, and compares what the two runs give;
* the translator translates the whole of the game in one run
  (`--script=ALL`); a script that cannot be translated does not break the
  run: the translator names it at the end;
* the port takes the translation of a script when the file of the translation
  is there, and falls back to the EMC when it is not
  (`ScriptRuntime::hasScript()`): the scripts that are not translated yet
  keep running in the EMC, and the other 24 run in Lua;
* the gate `docs/port/acceptance/check_script_lua.py` checks the translation
  of all the 31 scripts of the game, not only the three of the pilot.

| the gate | what it compares | the result |
|---|---|---|
| the trace | the oracle, the translation, the runtime | 2607 runs, 3 607 348 calls, no difference |
| the operator | the frames, the log, the events of the sound, the journal | the same |
| the translation | all the 31 scripts of the game | 24 translated, the 7 others are named |

The frames of the two runs are the same, byte for byte, and so are the
samples of the sound and the journal of the playthrough.  The clock of the
mixer is not a part of the game: when the mixer is late, it drops the
samples, and the gate says so instead of comparing them.  The events of the
sound (the voices, the music) are in the log, and the log is compared.

**What the wave measured.**

* **The state of a run.** The state of the EMC is zeroed before every run,
  and the registers that the engine writes before the call are the state of
  the script.  A run may happen inside another run (the engine calls a
  script from a script): the state of the run below is saved and given
  back, the way the state of the caller survived the call in the EMC.
* **The frame of a call.** The engine reads the arguments of a call out of
  the frame (`stackPos(0)` is the top of the stack), and the bridge builds
  that frame: the first argument of the call is the first argument of the
  Lua call.
* **The mask of the trigger.** The runtime reads it out of the data of the
  script, the same way the interpreter read it (`data[ORDR[i]] & flags`), so
  the runtime and the interpreter run the same functions.
* **The strings.** The engine takes a string by its index in the table of
  the strings of the script (`stackPosString`), so the runtime gives the
  function of the engine the data of the script that is running.
* **The value of the last call.** The translation keeps it in the module of
  the script; the runtime reads it and gives it back after a nested run.
* **The copies of the stack and of the frame.** Every cell of the stack of
  the EMC holds a *copy* of the value, and so does every cell of the frame:
  a value that is read from a cell that is written later has to be copied
  before the write.  The translation copies the value of the last call
  before the call of a subroutine (the callee writes that value), and the
  value of a local before the local is written.
* **The choice of the path.** The runtime is asked for the translation of a
  script before the run: the file of the translation is the sign that the
  script is translated (`hasScript()`), and the name of the file is the name
  of the script of the game (`<NAME>.INF.lua`).  The state of the EMC is
  built and kept as it was, so the fall back to the EMC does not change
  anything for the script that is not translated.

**What the gate found.** The bugs of the runtime:

* the names of the calls of the engine were lost when the state of the Lua
  was opened (the closing of the state cleared the table of the engine);
* the translation of a script was looked for under the slug of its name,
  and the translator writes the name of the script of the game;
* the state of the script was not given back after a nested run;
* the reset of the state of the script did not clear the register 0, and
  the engine writes the mask of the trigger into it;
* the headers of Lua have no C linkage of their own, and the runtime of the
  port is C++.

The gate of the trace, extended to every script that the tree has a
translation for, found two more:

* the value of the last call when the run stops at the cap of the calls:
  the EMC keeps the zero that the capped call returns, and the translation
  kept the value of the call before it;
* the cells of the stack hold copies: the translation kept a reference to
  the value of the last call, and the call of a subroutine wrote that
  value, so the cell of the stack lost the value that it had (the second
  argument of a call of the engine was zero instead of 416).

**What the wave did not close.** 24 of the 31 scripts of the game run in Lua
(the pilot and 21 more levels); the seven that the translator cannot translate
yet (`LEVEL2`, `LEVEL3`, `LEVEL12`, `LEVEL14`, `LEVEL21`, `LEVEL22`,
`LEVEL24`) fall back to the EMC: they call the engine with fewer arguments
than the engine function reads (the cells of the stack of the caller), and
the translation of a structured code has no such cells.  The gate of the
trace covers all the 24 scripts that are translated (2607 runs, 3 607 348
calls of the engine).  The path of the EMC is still the default of the port;
it becomes the path of the Lua when the interpreter of the EMC is off (the
wave W10.5).

**The crash after the selection of the hero (03.12.2026, the evening).**
The operator played the game with the path of the Lua, and the game died
after the selection of the hero:

    ERROR: the script ONETIME.INF: /opt/lol/docs/port/scripts/ONETIME.INF.lua:58:
      attempt to call a nil value (global 'olol_allocItemPropertiesBuffer')
    Segmentation fault         (core dumped) build25/bin/lolcore --path=/opt/lol --interactive --script-runtime=lua

The cause is the order of the startup.  The port gives the runtime of the
scripts to the engine before the engine starts:

    runtime.setEngine(&engine);     // the table of the calls of the engine is not there yet
    runtime.open(dir);               // the runtime has no names of the calls
    engine.setScriptRuntime(&runtime);
    engine.run();                    // the engine builds the table of the calls (setupOpcodeTable())

The runtime read the names of the calls of the engine when the port gave it
the engine, and at that moment the table of the engine was empty: the
runtime had no names, so it registered no globals, and every call of the
engine from a translation was a call of nothing.  The runtime reads the
names now, when a script is about to run (`syncEngine()`): it asks the
engine how many calls it has, and it reads their names when that number
has changed.  The order of the startup does not matter any more.

The second defect was the reaction of the port to the failure of a script.
The runtime printed the failure and went on, and the game went on without
the state that the script was to make: the buffer of the properties of the
items was never made, and the engine died on it, far away from the reason:

    #0  Kyra::LoLEngine::getItemIconShapePtr (lolcore/game/engine/lol.cpp:816)
    #1  Kyra::LoLEngine::setMouseCursorToItemInHand (lolcore/game/engine/lol.cpp:765)
    #2  Kyra::LoLEngine::startup (lolcore/game/engine/lol.cpp:986)

Now the runtime remembers the failure of a script, the engine stops the game
when a script fails (`noteScriptFailure()`), and the port says what failed
and leaves with the code 3.  A script that fails is a bug of the
translation, and the port says it instead of dying.

**The gate of the scenario.**  The gate of the runtime plays the intro of
the game (600 frames), and the script of the startup of the game
(ONETIME.INF) runs later: after the menu of the game and the selection of
the hero.  The crash was outside of the gate.  The new gate
(`docs/port/acceptance/check_script_scenario.py`) plays the scenario of the
operator: the playthrough that the port plays itself
(`docs/port/playthrough/level1.txt`) from the title screen through the menu
of the game and the selection of the hero into the first level, with both
paths of the scripts, and it compares the frames, the journal and the log.
The game plays it without the save files of the player (the option
`--saves=DIR` of the port gives the directory of the save files), so the
menu of the game is the menu of a new game.

The gate is red, and it names the two differences that are left.  Both of
them are the memory of the stack of the EMC (the wave W10.5):

  D1  the call `olol_clearDialogueField` reads the cell of the frame that
      the script of the game does not fill: the frame pointer that was
      saved (101).  The call does not use the value (the upstream of ScummVM
      does not use it either), so the game is the same and the line of the
      log is not.
  D2  the closing of the game in the middle of a dialogue: the call of the
      script of the level returns in the run of the Lua and does not return
      in the run of the EMC, so the flag 110 of the game is set in one run
      and not in the other, and the scene of the level is drawn twice in
      one run and once in the other.

**The false failure of a script (03.12.2026, the night).**  The crash was
gone, and the game stopped at another place: the operator played into the
keep of Gladstone, the guard spoke his dialogue, and the game said:

    ERROR: the script LEVEL1.INF failed: the game stops here
    lolcore: the script of the game failed: the script LEVEL1.INF failed

The failure was false, and it was the reaction of the port to the return
value of the runtime.  The runtime returns false when the script of the
game did not run at all: the mask of the trigger of the function does not
match the mask of the call, the function is not in the table ORDR, or the
index of the function is outside of the table.  None of these is a failure
of the script: the game goes on.  The sign of a failure is the flag of the
runtime (ScriptRuntime::failed()) and not the return value of run().
The four calls of the runtime in the port look at that flag now: the
script of the startup (runInitScript), the script of the level
(runLevelScriptCustom) and the script of the things of the heroes
(runItemScript).

The click of the player in the room of the keep is that case: the click
calls the script of the level with the flags of the trigger, and the mask
of the function of the script does not match them every time.

The gate of the scenario did not see it, because it looked for the error
of the script in the stdout, and the error of the port goes to the stderr.
The gate looks at both streams now.  The playthrough with a click in the
room (docs/port/playthrough/level1_click.txt) is the scenario of the
operator: it is the playthrough of the level with three clicks in the room
of the keep, and it runs 80 000 iterations.

### W10.5 — the memory of the stack of the EMC (done, 03.12.2026)

The path of the Lua is the default of the port and the interpreter of the EMC
is off for the game: a script of the game without a translation stops the game
with an error, and there is no fallback to the EMC any more.  The path
`--script-runtime=emc` is left as the oracle of the gates: the gate of the
scenario plays the same scenario twice, once with the interpreter of 1994 and
once with the translation, and the two runs have to be the same.

**The stack of the EMC (measured).**  The state of a script holds a stack of
a hundred cells of 16 bits (`EMCState::stack[100]`) and a pointer into it
(`sp`).  The stack grows down: a push takes the cell below the top
(`--sp`), and `addSP n` gives n cells back (`sp += n`) — the cells keep
the values they had, the pointer only forgets them.

The frame of a function: the call pushes the return address and the old
frame pointer (`pushRetOrPos 1`) and the frame pointer becomes `sp + 2`.
The locals of the function are the cells below the frame: the local *k* is
the cell `bp - k - 2`, and `subSP n` reserves the cells of the locals
before the temporaries are pushed.  The engine reads the arguments of a call
out of the frame: `stackPos(k) = stack[sp + k]`, so the arguments are the
cells from the top of the stack up; when the script has pushed fewer values
than the engine reads, the engine reads the cells of the frame and the cells
of the caller.

The order in which the engine reads the cells is the order of their indices:

    the temporaries of the function (the top of the stack first),
    the locals of the function (the local n first, the local 1 last),
    the frame pointer that was saved (the value of bp of the caller),
    the return address (the word of the code where the call returns to),
    the cells of the caller (the top of the caller first),
    the cells above them, and zero at the end.

**What is in the tree now.**

1. **The init scripts of the levels are translated as well.**  The engine runs
   `LEVEL1.INI` … `LEVEL29.INI` (the packs `L01.PAK` … `L29.PAK`) at the start
   of every level, so the game does not start without them.  With them
   **60 of the 60 scripts of the game are in Lua** (31 `.INF` and 29 `.INI`).
2. **The frame of a call is modelled.**  The translator gives the callee the
   frame pointer of the callee (`bp`), the frame pointer that was saved
   (`sb`) and the address of the return (`ra`), the way the EMC keeps them:
   the frame pointer of the callee is the frame pointer of the caller less
   two, less the number of the arguments and less the number of the
   temporaries.
3. **The cell under the arguments of a call of the engine is a context of its
   own.**  The translator collects the cells that the engine reads under the
   arguments (the temporaries of the caller, its locals, the frame pointer
   that was saved, the address of the return, the arguments of the caller) and
   gives them to the runtime as the table `ctx`: the context is not an
   argument, and the trace of the calls stays the same as the trace of the
   EMC.
4. **The locals of a function survive the calls.**  The table of the frame
   (`M.frame(id)`) keeps them between the calls of the function, the way the
   cells of the stack of the EMC keep their values when the script gives them
   back (`addSP`).
5. **The runtime puts the arguments and the context into the frame of the
   call.**  The arguments are the cells from the top of the stack up, the
   context is under them, and the room for the context is taken out of the
   stack of the EMC (a hundred cells).  Without that room the context fell
   out of the stack, the engine read zeros under the arguments, and the
   script of the game did not see the state of the machine: the gate of the
   scenario found it on `olol_initMonster` (the arguments of the call were
   right, the cells under them were zero).

**The gates (03.12.2026).**

| the gate | the result |
|---|---|
| `check_script_lua.py` | ok: 60 of the 60 scripts are translated, the translations are fresh, their syntax is good |
| `check_script_trace.py` | ok: 3 232 runs, 3 809 884 calls of the engine, the trace of the oracle and the trace of the translation are the same word for word |
| `check_script_runtime.py` | ok: the frames, the journal and the events of the sound of the two runs are the same |
| `check_script_scenario.py` | ok: the game reaches Gladstone Keep with both paths of the scripts, and the frames, the journal and the logs of the two runs are the same |

**The two differences of the gate of the scenario are closed.**

* **D1** — the cell of the frame that the script of the game does not fill
  (the frame pointer that was saved, 101) is in the model of the frame.
* **D2** — the flags of the game (the closing of the game in the middle of a
  dialogue) stop the script of the game in the EMC: the interpreter of the
  EMC checks the flag between the instructions of the script and loses the
  state of the script.  The runtime of Lua does the same: the engine says
  that the game asks to close (`ScriptEngine::shouldQuit()`), and the runtime
  stops the script with the error "QUIT".

**What is not modelled.**  The chain of the cells under the arguments is
modelled as far as the frame of the caller: the cells that are deeper (the
cells of the caller of the caller) are zero in the runtime of Lua.  The gate
of the trace compares the arguments of the calls and not the cells under
them; the cells under them are compared by the gate of the scenario, through
the log of the engine, which prints them for the calls that it logs
(`olol_initMonster` prints eleven values).  A call of the game that reads
deeper than the frame of the caller would see zeros where the EMC sees the
state of the machine; no such call is in the game today.

### The defect of the shop (03.12.2026) — the ids of the calls and the cell under the arguments

The operator went through the whole of Gladstone Keep and found the defect of
the shop: every price was zero, on the buy and on the sell ("OK my friend, I
pay you 0").  Two causes, both in the translation and neither in the engine:

1. **The table of the ids of the engine was read wrongly.**  The tools read
   the table of the engine (`setupOpcodeTable()`) with a regular expression
   that wants the line to end after the call.  One line of the table carries a
   comment at its end (`Opcode(olol_dummy1); // anim buffer select?`), so the
   tools lost `olol_disableControls` and every id from 178 on was one too low:
   the id 188 was the name of `olol_getItemPrice` in the tools and
   `olol_queueSpeech` in the engine, and the id 189 was the name of
   `olol_getLanguage` in the tools and `olol_getItemPrice` in the engine.
   The translation of the shop therefore asked the engine for the language of
   the game where the script of the game asks for the price, and the language
   of the game is zero.  The engine reads the table as the compiler reads it:
   the tools read it now the same way, and the table of the tools ends where
   the table of the calls of the timer begins (192 ids).

2. **The cell of the stack under the arguments was not modelled.**  The
   dialogue of the game takes its numbers from the cell under the arguments of
   the call (`preprocessString()` reads `stack[sp + 1]`), and the runtime of
   Lua built the frame of the call out of the arguments alone: the cell under
   them was always zero.  The translation passes the cell under the arguments
   as the context of the call (a table of its own, so that the trace of the
   calls stays the same as the trace of the EMC), and the runtime puts the
   context under the arguments of the frame.

The shop of Gladstone Keep (Victor, the Royal Armory) is the check of both:
the script of the level asks for the value of the item (`getItemPara(item,
14)`), takes the price of it (`getItemPrice(value)` for the buy and
`getItemPrice(value >> 1)` for the sell), and gives the price to the
dialogue of the shop.  In the translation of the level the price is now the
value of the cell under the dialogue.

The seven scripts that could not be translated before (the arity of the calls
was read from the wrong names) are translated now, and with them the 29 init
scripts of the levels: **60 of the 60 scripts of the game are in Lua**, and the
gate of the trace is green (3 809 884 calls of the engine, 3 232 runs, the trace
of the oracle and the trace of the translation are the same word for word).

The gate of the scenario is green as well: the game reaches Gladstone Keep with
both paths of the scripts, and the frames, the journal and the logs of the two
runs are the same.  The wave W10.5 is closed: the model of the frame and the
cell under the arguments are in the tree (the section above).

## The tools

* `tools/script_inventory.py` — the census of the scripts: the volume of the
  code, the number of the functions, the histogram of the instructions and of
  the calls of the engine.
* `tools/script_api.py` — the names of the engine functions against the ids
  that the scripts call, and the ids that the scripts call but the engine
  does not implement.
* `tools/script_ids.py` — the dictionaries of the ids of the objects and of
  the subjects of the game, and the signatures of the calls of the engine.
* `tools/script_disasm.py` — the disassembler of the scripts: the listing
  with the names of the calls of the engine, the ids and the names of the
  resources; and the assembler of the listing (the round trip).
* `docs/port/acceptance/check_script_listing.py` — the check of the listings:
  the coverage of the code, the round trip, the descriptors, the strings and
  the freshness of the committed listing.
* `tools/script_lua.py` — the translator of the scripts into Lua: the
  functions of the code, the calls of the engine by their names, the
  arithmetic of the EMC in the arithmetic of 16 bits; `--script=ALL` translates
  the whole of the game and names the scripts that cannot be translated.
* `tools/script_stubs.py` — the table of the calls of the engine for the
  oracle: the names, the number of the arguments and the value that every
  call returns (the same value on both sides of the gate).
* `lolcore/tools/check_emc_trace.cpp` — the oracle of the scripts: the
  interpreter of the port with the calls of the engine replaced by the
  stubs; it writes the trace of the calls of the engine.
* `lolcore/tools/fake/` — the engine of the game reduced to what the
  interpreter of the scripts asks it (the header of the engine and the header
  of the resource are shadowed for the oracle only).
* `docs/port/acceptance/emc_trace.lua` — the runner of the translation: it
  writes the same trace as the oracle.
* `docs/port/acceptance/check_script_lua.py` — the check of the translation:
  the freshness, the syntax, the whole of the code and the names of the
  calls of the engine; it checks all the 60 scripts of the game.
* `docs/port/acceptance/check_script_trace.py` — the gate of the
  translation and of the runtime: the trace of the oracle, the trace of the
  translation and the trace of the runtime have to be the same, word for word.
  It covers every script that the tree has a translation for (60 of the 60
  scripts of the game).
* `lolcore/game/script/script_lua.{h,cpp}` — the runtime of the scripts of
  the game in Lua: the state of the script, the functions of the table ORDR
  and the bridge to the calls of the engine.
* `lolcore/tools/check_lua_runtime.cpp` — the gate of the runtime: the
  runtime with the stubs of the calls of the engine; it writes the trace of
  the calls of the engine.
* `lolcore/extern/lua/` — the interpreter of Lua 5.4.8 that the tree
  carries, so the port does not depend on the Lua of the system.
* `docs/port/acceptance/check_script_runtime.py` — the gate of the runtime:
  the port runs the scripts of the game in two ways, and the two runs have
  to give the same frames, the same log, the same events of the sound and
  the same journal.  The mixed sound of the mixer is on the wall clock, so
  it is only reported.
* `docs/port/acceptance/check_script_scenario.py` — the gate of the
  scenario of the operator: the playthrough from the title screen through
  the menu of the game and the selection of the hero into the first level,
  with both paths of the scripts.  It is the gate that sees the failure of
  a script of the game: the script of the startup runs after the menu of
  the game, and the gate of the runtime stops before it.
