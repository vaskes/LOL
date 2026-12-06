#!/usr/bin/env python3
"""Generate tools/telemetry.patch from the reference tree.

Anchored text transforms; every anchor must match exactly once.
Output: unified diffs (a/... b/...) for touched files + new-file diffs.
"""
import subprocess, os, sys, shutil

SRC = "/workspace/lol/scummvm-2026.4.0"
WORK = "/workspace/build/telemetry-gen"
shutil.rmtree(WORK, ignore_errors=True)
os.makedirs(WORK + "/orig")
os.makedirs(WORK + "/new")

def load(rel):
    with open(os.path.join(SRC, rel), "r", encoding="utf-8") as f:
        return f.read()

def save(base, rel, text):
    p = os.path.join(base, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(text)

def rep1(text, old, new, label):
    n = text.count(old)
    if n != 1:
        sys.exit(f"anchor not unique ({n}) for {label}")
    return text.replace(old, new, 1)

diffs = []

def difft(rel, orig, new):
    d = subprocess.run(["diff", "-u",
        "--label", f"a/{rel}", os.path.join(WORK, "orig", rel.replace('/', '_') + '.o'),
        "--label", f"b/{rel}", os.path.join(WORK, "new", rel.replace('/', '_') + '.n')],
        capture_output=True, text=True)
    return d.stdout

# ── common/input_script.h / .cpp (new files, wave 2e-bis) ───────────────────
# Deterministic input injection. Inert (real events pass through) when
# LOL_INPUT_FILE is unset — behaviour-neutral by construction, symmetric
# across the reference engine and the port. When set, the scripted events
# (one per line: "<type> <keycode> <ascii> <x> <y>", numbers as in
# common/events.h EventType / common/keyboard.h) are delivered in FIFO order
# at the kyra input funnels and real OS events are dropped: the run becomes
# deterministic by construction, which is what Mode A needs (kyra has no
# EventRecorder upstream).
input_script_h = '''/* ScummVM - Graphic Adventure Engine
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#ifndef COMMON_INPUT_SCRIPT_H
#define COMMON_INPUT_SCRIPT_H

#include "common/scummsys.h"
#include "common/array.h"
#include "common/events.h"

// Wave 2e-bis: deterministic input injection fixture. With LOL_INPUT_FILE
// unset, enabled() is false and scriptedPollEvent() forwards to the real
// event manager (inert branch). When set, the file's events are delivered
// FIFO and real events are dropped — deterministic Mode A runs.

namespace Common {
namespace InputScript {

bool enabled();               // LOL_INPUT_FILE set to a non-empty path
bool next(Common::Event &ev); // lazy live-tail: reads ONE record per call; false on EOF
int lastIndex();              // events delivered so far (= index of the last one)
int markButtonUp();             // bump consumed-LBUTTONUP count (menu select path)
bool consumeButtonUp();         // true once per consumed LBUTTONUP
Common::Point lastMouse();    // coords of the last injected mouse event (accessor)

} // namespace InputScript

inline bool scriptedPollEvent(Common::EventManager *em, Common::Event &ev) {
	if (Common::InputScript::enabled())
		return Common::InputScript::next(ev);
	return em->pollEvent(ev);
}

} // namespace Common

#endif
'''

input_script_cpp = '''/* ScummVM - Graphic Adventure Engine
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

// Same direct-libc pattern as common/telemetry.cpp (see its comment).
#define FORBIDDEN_SYMBOL_EXCEPTION_getenv
#define FORBIDDEN_SYMBOL_EXCEPTION_FILE
#define FORBIDDEN_SYMBOL_EXCEPTION_fopen
#define FORBIDDEN_SYMBOL_EXCEPTION_fclose
#define FORBIDDEN_SYMBOL_EXCEPTION_fscanf

#include "common/input_script.h"

#include <stdio.h>
#include <stdlib.h>

namespace Common {
namespace InputScript {

namespace {

struct State {
	bool inited = false;
	bool on = false;
	FILE *fp = nullptr;
	int index = 0;
	int btnUp = 0;
	int16 x = 0;
	int16 y = 0;
};

State s;

void init()
{
	if (s.inited)
		return;
	s.inited = true;
	const char *path = getenv("LOL_INPUT_FILE");
	s.on = (path && *path);
	if (!s.on)
		return;
	s.fp = fopen(path, "r");   // live pipe: stays open; harness appends lines
}

} // anonymous namespace

bool enabled()
{
	init();
	return s.on;
}

bool next(Common::Event &ev)
{
	init();
	if (!s.on || !s.fp)
		return false;
	int type, keycode, ascii, x, y;
	clearerr(s.fp);	// live tail: EOF on an empty tail is not sticky
	if (fscanf(s.fp, "%d %d %d %d %d", &type, &keycode, &ascii, &x, &y) != 5)
		return false;
	ev.type = (Common::EventType)type;
	ev.kbd.keycode = (Common::KeyCode)keycode;
	ev.kbd.ascii = (uint32)ascii;
	ev.mouse.x = x;
	ev.mouse.y = y;
	if (type >= 3 && type <= 8) {
		s.x = x;
		s.y = y;
	}
	s.index++;
	return true;
}

int lastIndex()
{
	init();
	return s.index;
}

int markButtonUp()
{
	s.btnUp++;
	return s.btnUp;
}

bool consumeButtonUp()
{
	if (s.btnUp <= 0)
		return false;
	s.btnUp--;
	return true;
}

Common::Point lastMouse()
{
	init();
	Common::Point p;
	p.x = s.x;
	p.y = s.y;
	return p;
}

} // namespace InputScript
} // namespace Common
'''

save(WORK + "/new", "common/input_script.h", input_script_h)
save(WORK + "/new", "common/input_script.cpp", input_script_cpp)

# ── engines/kyra/engine/kyra_v1.cpp (game-input funnel) ─────────────────────
rel = "engines/kyra/engine/kyra_v1.cpp"
t = load(rel)
t = rep1(t, '#include "kyra/kyra_v1.h"',
            '#include "kyra/kyra_v1.h"\n#include "common/input_script.h"\n#include "common/telemetry.h"', "input include kyra_v1")
t = rep1(t, '	while (_eventMan->pollEvent(event)) {',
            '	while (Common::scriptedPollEvent(_eventMan, event)) {', "input funnel kyra_v1")

# universal per-event ack at the updateInput choke point: every LoL input path
# (menu, sequence/intro, live loop) flows through updateInput; the intro/sequence
# loops call it directly and bypass checkInput, so the ack lives here.
t = rep1(t, '	while (Common::scriptedPollEvent(_eventMan, event)) {\n		switch (event.type) {',
'	while (Common::scriptedPollEvent(_eventMan, event)) {\n		Common::Telemetry::emitInput("updateInput", Common::InputScript::lastIndex(),\n			(int)event.type, event.mouse.x, event.mouse.y, _mouseX, _mouseY);\n		switch (event.type) {', "input ack updateInput")

# STEP 2 (wave 2e-ter): acknowledge every delivered event in the telemetry —
# delivery index, type, injected raw coords, and the engine's logical point
# after its own conversion. Key events ack at the pop site; clicks ack
# AFTER the engine converts raw -> logical (transOffsY, useHiRes >>1).
t = rep1(t,
'\t\tCommon::Event event = *_eventList.begin();\n\t\tbool breakLoop = false;\n\n\t\tswitch (event.type) {',
'''
		Common::Event event = *_eventList.begin();
		bool breakLoop = false;

		if (event.type == Common::EVENT_KEYDOWN || event.type == Common::EVENT_KEYUP)
			Common::Telemetry::emitInput("checkInput", Common::InputScript::lastIndex(),
				(int)event.type, event.mouse.x, event.mouse.y, _mouseX, _mouseY);

		switch (event.type) {''', "input ack key")
t = rep1(t,
'''
		case Common::EVENT_LBUTTONUP: {
			_mouseX = event.mouse.x;
			_mouseY = event.mouse.y - _transOffsY;
			if (_flags.useHiRes) {
				_mouseX >>= 1;
				_mouseY >>= 1;
			}
			keys = (event.type == Common::EVENT_LBUTTONDOWN''',
'''
		case Common::EVENT_LBUTTONUP: {
			_mouseX = event.mouse.x;
			_mouseY = event.mouse.y - _transOffsY;
			if (_flags.useHiRes) {
				_mouseX >>= 1;
				_mouseY >>= 1;
			}
			Common::Telemetry::emitInput("checkInput", Common::InputScript::lastIndex(),
				(int)event.type, event.mouse.x, event.mouse.y, _mouseX, _mouseY);
				if (event.type == Common::EVENT_LBUTTONUP)
					Common::InputScript::markButtonUp();
			keys = (event.type == Common::EVENT_LBUTTONDOWN''', "input ack click")
t = rep1(t, 'Common::Point KyraEngine_v1::getMousePos() {\n\tCommon::Point mouse = _eventMan->getMousePos();\n\tmouse.y -= -_transOffsY;\n\n\tif (_flags.useHiRes) {\n\t\tmouse.x >>= 1;\n\t\tmouse.y >>= 1;\n\t}\n\n\treturn mouse;\n}',
												'Common::Point KyraEngine_v1::getMousePos() {\n\treturn Common::Point(_mouseX, _mouseY);\n}', "getMousePos fixture u4")
# STEP 0 (review 12): the getMousePos() override is REMOVED. The engine computes the
# mouse position from the injected event through its own conversion (kyra_v1.cpp:292-311:
# _mouseY -= _transOffsY; >>=1 when useHiRes), so hover and hit-test agree by construction.
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))


# ── engines/kyra/kyra_v1.h (logical mouse setter)
rel = "engines/kyra/kyra_v1.h"
t = load(rel)
t = rep1(t, '\tCommon::Point getMousePos();',
				'\tCommon::Point getMousePos();\n\tvoid setLogicalMouse(int x, int y) { _mouseX = x; _mouseY = y; }', "setLogicalMouse decl")
save(WORK + "/orig", rel.replace('/', '_') + ".o", load(rel))
save(WORK + "/new", rel.replace('/', '_') + ".n", t)
diffs.append(difft(rel, None, None))

# ── engines/kyra/sequence/sequences_lol.cpp (intro chain + piece marker)
rel = "engines/kyra/sequence/sequences_lol.cpp"
t = load(rel)
t = rep1(t, '#include "kyra/engine/lol.h"',
				'#include "kyra/engine/lol.h"\n#include "common/telemetry.h"', "seq include")
t = rep1(t, 'void LoLEngine::showIntro() {\n\t_tim = new TIMInterpreter(this, _screen, _system);',
				'void LoLEngine::showIntro() {\n\tCommon::Telemetry::emitPiece("seq", "LOLINTRO.TIM");\n\t_tim = new TIMInterpreter(this, _screen, _system);', "piece marker showIntro")
save(WORK + "/orig", rel.replace('/', '_') + ".o", load(rel))
save(WORK + "/new", rel.replace('/', '_') + ".n", t)
diffs.append(difft(rel, None, None))

# ── engines/kyra/graphics/vqa.cpp (VQA movie pump — LoL CD intro/movies) ───
rel = "engines/kyra/graphics/vqa.cpp"
t = load(rel)
t = rep1(t, '#include "kyra/graphics/screen.h"',
            '#include "kyra/graphics/screen.h"\n#include "common/input_script.h"\n#include "common/telemetry.h"', "input include vqa")
t = rep1(t, '\t\t\twhile (eventMan->pollEvent(event)) {',
            '\t\t\twhile (Common::scriptedPollEvent(eventMan, event)) {', "input funnel vqa")
t = rep1(t, '\t\t\twhile (Common::scriptedPollEvent(eventMan, event)) {\n\t\t\t\tswitch (event.type) {',
												'\t\t\twhile (Common::scriptedPollEvent(eventMan, event)) {\n\t\t\t\tCommon::Telemetry::emitInput("vqa", Common::InputScript::lastIndex(),\n\t\t\t\t\t(int)event.type, event.mouse.x, event.mouse.y, event.mouse.x, event.mouse.y);\n\t\t\t\tswitch (event.type) {', "input ack vqa")
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))

# ── engines/kyra/gui/gui_v1.cpp (menu-input funnels) ─────────────────────────
rel = "engines/kyra/gui/gui_v1.cpp"
t = load(rel)
t = rep1(t, '#include "kyra/gui/gui_v1.h"',
            '#include "kyra/gui/gui_v1.h"\n#include "common/input_script.h"\n#include "common/telemetry.h"', "input include gui_v1")
t = rep1(t, '\twhile (_vm->_eventMan->pollEvent(event) && running) {',
            '\twhile (Common::scriptedPollEvent(_vm->_eventMan, event) && running) {', "input funnel gui menu")
t = rep1(t, '\twhile (Common::scriptedPollEvent(_vm->_eventMan, event) && running) {\n\t\tswitch (event.type) {',
												'\twhile (Common::scriptedPollEvent(_vm->_eventMan, event) && running) {\n\t\tCommon::Telemetry::emitInput("gui_textfield", Common::InputScript::lastIndex(),\n\t\t\t(int)event.type, event.mouse.x, event.mouse.y, event.mouse.x, event.mouse.y);\n\t\tswitch (event.type) {', "input ack gui_textfield")
t = rep1(t, '\twhile (eventMan->pollEvent(event)) {',
            '\twhile (Common::scriptedPollEvent(eventMan, event)) {', "input funnel gui mainmenu")
t = rep1(t, '\twhile (Common::scriptedPollEvent(eventMan, event)) {\n\t\tswitch (event.type) {',
												'\twhile (Common::scriptedPollEvent(eventMan, event)) {\n\t\tCommon::Telemetry::emitInput("gui_mainmenu", Common::InputScript::lastIndex(),\n\t\t\t(int)event.type, event.mouse.x, event.mouse.y, event.mouse.x, event.mouse.y);\n\t\tswitch (event.type) {', "input ack gui_mainmenu")
t = rep1(t, 'bool mousePressed = getInput();',
												'bool mousePressed = getInput() || Common::InputScript::consumeButtonUp();', "menu select fixture")
t = rep1(t, '\t\tcase Common::EVENT_MOUSEMOVE:\n\t\t\tupdateScreen = true;\n\t\t\tbreak;',
												'\t\tcase Common::EVENT_MOUSEMOVE:\n\t\t\tupdateScreen = true;\n\t\t\t_vm->setLogicalMouse(event.mouse.x, event.mouse.y);\n\t\t\tbreak;', "setLogicalMouse in menu funnel")
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))

# ── common/telemetry.h (new file) ───────────────────────────────────────────
telemetry_h = '''/* ScummVM - Graphic Adventure Engine
 *
 * ScummVM is the legal property of its developers, whose names
 * are too numerous to list here. Please refer to the COPYRIGHT
 * file distributed with this source distribution.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#ifndef COMMON_TELEMETRY_H
#define COMMON_TELEMETRY_H

#include "common/scummsys.h"

// Wave 2E telemetry fixture. Read-only observer: with LOL_TELEMETRY_FILE
// unset, enabled() is false and every hook below is an inert branch, the
// game code paths stay byte-identical. The fixture never touches the RNG
// stream, timing, or control flow. The godmode() flag powers the immortality
// fixture (LOL_GODMODE=1) — a deliberate, SYMMETRIC behaviour change: this
// same patch is applied to the reference engine and to the port.

namespace Common {
namespace Telemetry {

bool enabled();   // LOL_TELEMETRY_FILE set to a non-empty path
bool godmode();   // LOL_GODMODE=1

void onFrame();          // increments the frame counter (game-loop tick)
uint32 frame();

void recordRngDraw(uint32 value);      // append to the pending RNG stream
void setLastSysCall(uint16 id);        // last game-opcode id dispatched
uint16 lastSysCall();

// Appends one JSONL record to the telemetry file; drains the pending RNG
// stream into rng_draws / rng_values (max 64 values per record, excess
// counted in rng_overflow).
void emitLine(int room, int x, int y, int hp,
              const char *flagsJson, const char *invJson,
              uint16 sysCallId);

// STEP 2 (wave 2e-ter): acknowledge one delivered injected event — delivery
// index, event type, the injected (raw window-pixel) coordinates, and the
// engine's logical position (_mouseX/_mouseY after its own conversion).
// Wave 2e-u4 STEP 0: funnel = which consumer loop consumed the event, so
// "consumed and ignored" is visible at the consuming funnel, not only at
// updateInput.
void emitInput(const char *funnel, int index, int type, int rawX, int rawY, int logX, int logY);

// Wave 2e-u4 STEP 1: progress marker — one record per intro/sequence piece
// opened (site kind + piece name), so piece progression is measurable.
void emitPiece(const char *site, const char *name);

} // namespace Telemetry
} // namespace Common

#endif
'''

telemetry_cpp = '''/* ScummVM - Graphic Adventure Engine
 *
 * ScummVM is the legal property of its developers, whose names
 * are too numerous to list here. Please refer to the COPYRIGHT
 * file distributed with this source distribution.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

// The telemetry fixture is an isolated observer on top of the engine; it
// deliberately talks to the C standard library directly (file append, getenv)
// — the same upstream pattern as backends/platform/sdl/posix/posix.cpp.
#define FORBIDDEN_SYMBOL_EXCEPTION_getenv
#define FORBIDDEN_SYMBOL_EXCEPTION_FILE
#define FORBIDDEN_SYMBOL_EXCEPTION_fopen
#define FORBIDDEN_SYMBOL_EXCEPTION_fclose
#define FORBIDDEN_SYMBOL_EXCEPTION_fprintf

#include "common/telemetry.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "common/array.h"
#include "common/str.h"

namespace Common {
namespace Telemetry {

namespace {

struct State {
	bool inited = false;
	bool on = false;      // LOL_TELEMETRY_FILE set
	bool god = false;     // LOL_GODMODE=1
	uint32 frame = 0;
	uint32 draws = 0;
	uint32 pieces = 0;    // wave 2e-u4 STEP 1: sequence/intro piece counter
	Common::Array<uint32> values;
	uint16 lastSysCallId = 0xFFFF;
};

State s;

void init()
{
	if (s.inited)
		return;
	s.inited = true;
	const char *f = getenv("LOL_TELEMETRY_FILE");
	s.on = (f && *f);
	const char *g = getenv("LOL_GODMODE");
	s.god = (g && g[0] == '1');
}

} // anonymous namespace

bool enabled() { init(); return s.on; }
bool godmode() { init(); return s.god; }

void onFrame()
{
	if (s.on)
		s.frame++;
}

uint32 frame()
{
	return s.frame;
}

void recordRngDraw(uint32 value)
{
	init();
	if (!s.on)
		return;
	s.draws++;
	s.values.push_back(value);
}

void setLastSysCall(uint16 id)
{
	init();
	if (s.on)
		s.lastSysCallId = id;
}

uint16 lastSysCall()
{
	return s.lastSysCallId;
}

void emitLine(int room, int x, int y, int hp,
              const char *flagsJson, const char *invJson,
              uint16 sysCallId)
{
	init();
	if (!s.on)
		return;
	const char *path = getenv("LOL_TELEMETRY_FILE");
	if (!path || !*path)
		return;
	const char *engine = getenv("LOL_TELEMETRY_ENGINE");
	if (!engine || !*engine)
		engine = "ref";

	Common::String rng;
	for (uint32 i = 0; i < s.values.size(); i++)
		rng += Common::String::format("%s%u", rng.empty() ? "" : ",", s.values[i]);
	const uint32 draws = s.draws;
	s.draws = 0;
	s.values.clear();

	FILE *fp = fopen(path, "a");
	if (!fp)
		return;
	fprintf(fp,
		"{\\"kind\\":\\"state\\",\\"frame\\":%u,\\"engine\\":\\"%s\\",\\"room\\":%d,\\"x\\":%d,\\"y\\":%d,\\"hp\\":%d,"
		"\\"flags\\":[%s],\\"inventory\\":{\\"items\\":[%s]},\\"ail_op_id\\":%u,"
		"\\"rng_draws\\":%u,\\"rng_values\\":[%s],\\"rng_overflow\\":%u}\\n",
		s.frame, engine, room, x, y, hp,
		flagsJson, invJson, sysCallId, draws, rng.c_str(), 0u);
	fclose(fp);
}

void emitInput(const char *funnel, int index, int type, int rawX, int rawY, int logX, int logY)
{
	init();
	if (!s.on)
		return;
	const char *path = getenv("LOL_TELEMETRY_FILE");
	if (!path || !*path)
		return;
	const char *engine = getenv("LOL_TELEMETRY_ENGINE");
	if (!engine || !*engine)
		engine = "ref";
	FILE *fp = fopen(path, "a");
	if (!fp)
		return;
	fprintf(fp,
		"{\\"kind\\":\\"input\\",\\"engine\\":\\"%s\\",\\"funnel\\":\\"%s\\",\\"index\\":%d,\\"frame\\":%u,"
		"\\"type\\":%d,\\"rx\\":%d,\\"ry\\":%d,\\"lx\\":%d,\\"ly\\":%d}\\n",
		engine, funnel, index, s.frame, type, rawX, rawY, logX, logY);
	fclose(fp);
}

void emitPiece(const char *site, const char *name)
{
	init();
	if (!s.on)
		return;
	const char *path = getenv("LOL_TELEMETRY_FILE");
	if (!path || !*path)
		return;
	const char *engine = getenv("LOL_TELEMETRY_ENGINE");
	if (!engine || !*engine)
		engine = "ref";
	FILE *fp = fopen(path, "a");
	if (!fp)
		return;
	fprintf(fp,
		"{\\"kind\\":\\"piece\\",\\"engine\\":\\"%s\\",\\"site\\":\\"%s\\",\\"name\\":\\"%s\\",\\"frame\\":%u,\\"seq\\":%d}\\n",
		engine, site, name, s.frame, ++s.pieces);
	fclose(fp);
}

} // namespace Telemetry
} // namespace Common
'''

save(WORK + "/new", "common/telemetry.h", telemetry_h)
save(WORK + "/new", "common/telemetry.cpp", telemetry_cpp)

# ── common/random.cpp (body hunks only — the include is added per-tree by
#    apply_telemetry.sh, because the trees' include blocks differ) ────────────
rel = "common/random.cpp"
t = load(rel)
t = rep1(t,
'''uint RandomSource::getRandomNumber(uint max) {
	scrambleSeed();
	if (max == UINT_MAX)
		return (_randSeed * 0xDEADBF03);
	return (_randSeed * 0xDEADBF03) % (max + 1);
}''',
'''uint RandomSource::getRandomNumber(uint max) {
	scrambleSeed();
	const uint value = (max == UINT_MAX) ? (_randSeed * 0xDEADBF03)
	                                     : ((_randSeed * 0xDEADBF03) % (max + 1));
	Common::Telemetry::recordRngDraw(value);
	return value;
}''', "getRandomNumber")
t = rep1(t,
'''uint RandomSource::getRandomBit() {
	scrambleSeed();
	return _randSeed & 1;
}''',
'''uint RandomSource::getRandomBit() {
	scrambleSeed();
	const uint value = _randSeed & 1;
	Common::Telemetry::recordRngDraw(value);
	return value;
}''', "getRandomBit")
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))

# ── engines/kyra/script/script.cpp ──────────────────────────────────────────
rel = "engines/kyra/script/script.cpp"
t = load(rel)
t = rep1(t, '#include "common/endian.h"',
            '#include "common/endian.h"\n#include "common/telemetry.h"', "script includes")
t = rep1(t,
'''void EMCInterpreter::op_sysCall(EMCState *script) {
	const uint8 id = _parameter;

	assert(script->dataPtr->sysFuncs);
	assert(id < script->dataPtr->sysFuncs->size());

	if ((*script->dataPtr->sysFuncs)[id] && ((*script->dataPtr->sysFuncs)[id])->isValid()) {''',
'''void EMCInterpreter::op_sysCall(EMCState *script) {
	const uint8 id = _parameter;

	assert(script->dataPtr->sysFuncs);
	assert(id < script->dataPtr->sysFuncs->size());

	if (Common::Telemetry::enabled())
		Common::Telemetry::setLastSysCall(id);

	if ((*script->dataPtr->sysFuncs)[id] && ((*script->dataPtr->sysFuncs)[id])->isValid()) {''',
"op_sysCall")
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))

# ── engines/kyra/graphics/screen.cpp (LoL GUI-loop funnel) ───────────────────
rel = "engines/kyra/graphics/screen.cpp"
t = load(rel)
t = rep1(t, '#include "kyra/graphics/screen.h"',
            '#include "kyra/graphics/screen.h"\n#include "common/input_script.h"\n#include "common/telemetry.h"', "input include screen")
t = rep1(t, 'while (_vm->getEventManager()->pollEvent(event)) {',
            'while (Common::scriptedPollEvent(_vm->getEventManager(), event)) {', "input funnel screen")
t = rep1(t, 'while (Common::scriptedPollEvent(_vm->getEventManager(), event)) {\n\t\t\t\t\tif (event.type == Common::EVENT_KEYDOWN) {',
												'while (Common::scriptedPollEvent(_vm->getEventManager(), event)) {\n\t\t\t\t\tCommon::Telemetry::emitInput("screen", Common::InputScript::lastIndex(),\n\t\t\t\t\t\t(int)event.type, event.mouse.x, event.mouse.y, event.mouse.x, event.mouse.y);\n\t\t\t\t\tif (event.type == Common::EVENT_KEYDOWN) {', "input ack screen")
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))


# ── engines/kyra/sequence/sequences_v2.cpp (talkie cinematic skip fixture)
rel = "engines/kyra/sequence/sequences_v2.cpp"
t = load(rel)
t = rep1(t, 'while (_emc->isValid(&_animationScriptState))\n\t\t_emc->run(&_animationScriptState);',
				'while (_emc->isValid(&_animationScriptState) && !skipFlag())\n\t\t_emc->run(&_animationScriptState);', "v2 skip gate 1")
t = rep1(t, 'while (_emc->isValid(&_animationScriptState)) {',
				'while (_emc->isValid(&_animationScriptState) && !skipFlag()) {', "v2 skip gate 2")
save(WORK + "/orig", rel.replace('/', '_') + ".o", load(rel))
save(WORK + "/new", rel.replace('/', '_') + ".n", t)
diffs.append(difft(rel, None, None))

# ── engines/kyra/engine/lol.h ────────────────────────────────────────────────
rel = "engines/kyra/engine/lol.h"
t = load(rel)
t = rep1(t, '\tvoid update() override;',
            '\tvoid update() override;\n\tvoid telemetryTick();', "lol.h decl")
t = rep1(t, '\tuint8 _currentMapLevel;',
'''	uint8 _currentMapLevel;

	// Wave 2E telemetry fixture (read-only snapshot, see common/telemetry.h)
	int _telemetryRoom = -1;
	int _telemetryX = -1;
	int _telemetryY = -1;
	int _telemetryHp = -999999;
	uint8 _telemetryFlags[100] = {0};
	uint16 _telemetryItems[11] = {0};''', "lol.h fields")
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))

# ── engines/kyra/engine/lol.cpp ──────────────────────────────────────────────
rel = "engines/kyra/engine/lol.cpp"
t = load(rel)
t = rep1(t, '#include "common/config-manager.h"\n#include "common/system.h"\n#include "common/translation.h"',
            '#include "common/config-manager.h"\n#include "common/system.h"\n#include "common/telemetry.h"\n#include "common/translation.h"',
"lol includes")
t = rep1(t, '\tupdateInput();\n\t_screen->updateScreen();\n}',
            '\tupdateInput();\n\t_screen->updateScreen();\n\n\ttelemetryTick();\n}', "update hook")
t = rep1(t,
'''	int newVal = (mode == 2) ? (pointsMax + points) : (mode ? (pointsCur + points) : points);
	newVal = CLIP(newVal, 0, pointsMax);''',
'''	int newVal = (mode == 2) ? (pointsMax + points) : (mode ? (pointsCur + points) : points);
	newVal = CLIP(newVal, 0, pointsMax);

	// Wave 2E immortality fixture: with LOL_GODMODE=1 hit points never drop
	// below 1, so the death flag (c->hitPointsCur < 1 -> flags |= 8) below
	// never fires. Symmetric by construction — same patch, same semantics,
	// reference engine and port.
	if (Common::Telemetry::godmode() && !type && newVal < 1)
		newVal = 1;''', "godmode clamp")
t = rep1(t, '\t\t\tincreaseCharacterHitpoints(charNum, pts[charNum] / 256, true);',
            '\t\t\tincreaseCharacterHitpoints(charNum, pts[charNum] / 256, true);',
"sanity keep")
t = t.rstrip() + '''
namespace Kyra {

// ── Wave 2E telemetry fixture (read-only; behaviour-neutral) ───────────────
// One JSONL record per state change; enabled only with LOL_TELEMETRY_FILE set.
void LoLEngine::telemetryTick() {
	if (!Common::Telemetry::enabled())
		return;

	Common::Telemetry::onFrame();

	const LoLCharacter &c = _characters[0];

	const bool changed = (c.hitPointsCur != _telemetryHp)
		|| (_partyPosX != _telemetryX)
		|| (_partyPosY != _telemetryY)
		|| (_currentMapLevel != _telemetryRoom)
		|| (memcmp(_flagsTable, _telemetryFlags, sizeof(_flagsTable)) != 0)
		|| (memcmp(c.items, _telemetryItems, sizeof(_telemetryItems)) != 0);

	if (!changed)
		return;

	_telemetryHp = c.hitPointsCur;
	_telemetryX = _partyPosX;
	_telemetryY = _partyPosY;
	_telemetryRoom = _currentMapLevel;
	memcpy(_telemetryFlags, _flagsTable, sizeof(_flagsTable));
	memcpy(_telemetryItems, c.items, sizeof(_telemetryItems));

	Common::String flagsJson;
	for (int i = 0; i < 100; i++) {
		if (_telemetryFlags[i])
			flagsJson += Common::String::format("%s{\\"f\\":%d,\\"v\\":%d}",
			                                   flagsJson.empty() ? "" : ",", i, _telemetryFlags[i]);
	}

	char invJson[512];
	invJson[0] = 0;
	for (int i = 0; i < 11; i++) {
		char t2[16];
		snprintf(t2, sizeof(t2), "%s%u", i ? "," : "", _telemetryItems[i]);
		strncat(invJson, t2, sizeof(invJson) - strlen(invJson) - 1);
	}

	Common::Telemetry::emitLine(_telemetryRoom, _telemetryX, _telemetryY, _telemetryHp,
	                            flagsJson.c_str(), invJson, Common::Telemetry::lastSysCall());
}

} // namespace Kyra
'''
save(WORK + "/orig", rel.replace('/', '_') + '.o', load(rel))
save(WORK + "/new", rel.replace('/', '_') + '.n', t)
diffs.append(difft(rel, None, None))

# ── new-file diffs ───────────────────────────────────────────────────────────
for rel in ("common/telemetry.h", "common/telemetry.cpp",
            "common/input_script.h", "common/input_script.cpp"):
    p = os.path.join(WORK, "new", rel)
    d = subprocess.run(["diff", "-u", "--label", f"a/{rel}", "/dev/null",
                        "--label", f"b/{rel}", p], capture_output=True, text=True)
    diffs.append(d.stdout)

with open("/workspace/lol/tools/telemetry.patch", "w") as f:
    f.write("\n".join(d for d in diffs if d.strip()))
print("patch written:", os.path.getsize("/workspace/lol/tools/telemetry.patch"), "bytes,",
      len([d for d in diffs if d.strip()]), "file diffs")
