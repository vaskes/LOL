#ifdef ENABLE_LOL

/*
 * script/script_lua.cpp
 *
 * The runtime of the scripts of the game in Lua.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/script/script_lua.h"

// The headers of the Lua do not have the C linkage of their own: the
// library of the game is C, and the runtime of the port is C++.
extern "C" {
#include "extern/lua/src/lua.h"
#include "extern/lua/src/lauxlib.h"
#include "extern/lua/src/lualib.h"
}

#include <cstring>

namespace Kyra {

namespace {

/** The number of the registers of the script. */
const int kRegisters = 30;

/** The number of the calls of the engine that one run may take. */
const int kMaxCalls = 100000;

/** The string of a field of a table. */
std::string tableString(lua_State *state, int index, const char *field) {
	std::string out;
	if (lua_getfield(state, index, field) == LUA_TSTRING) {
		size_t length = 0;
		const char *text = lua_tolstring(state, -1, &length);
		if (text)
			out.assign(text, length);
	}
	lua_pop(state, 1);
	return out;
}

/** The number of a field of a table. */
int tableInt(lua_State *state, int index, const char *field) {
	int out = 0;
	if (lua_getfield(state, index, field) == LUA_TNUMBER)
		out = (int)lua_tointeger(state, -1);
	lua_pop(state, 1);
	return out;
}

} // namespace

ScriptRuntime::ScriptRuntime() :
	_state(nullptr), _engine(nullptr), _trace(nullptr), _calls(0), _stopped(false),
	_quit(false), _halted(false), _haltRet(0), _lastRet(0), _registered(false),
	_failed(false) {
	memset(_lastRegisters, 0, sizeof(_lastRegisters));
}

ScriptRuntime::~ScriptRuntime() {
	close();
	for (std::map<std::string, Module *>::iterator it = _modules.begin();
			it != _modules.end(); ++it)
		delete it->second;
	_modules.clear();
}

void ScriptRuntime::setEngine(ScriptEngine *engine) {
	_engine = engine;
	_names.clear();
	_canonical.clear();
	syncEngine();
}

// The table of the calls of the engine is built when the engine starts, and
// the port gives the runtime to the engine before that happens.  The names of
// the calls are read here, at the moment a script is about to run: the
// runtime asks the engine how many calls it has, and it reads their names
// only when that number has changed.
void ScriptRuntime::syncEngine() {
	if (!_engine)
		return;

	const int count = _engine->scriptCallCount();
	if (count == (int)_names.size() && _registered)
		return;

	_names.clear();
	_canonical.clear();

	for (int id = 0; id < count; ++id) {
		const char *name = _engine->scriptCallName(id);
		std::string text = name ? name : "";
		if (text.empty() || text == "(unimplemented)") {
			// the port does not implement this call: the translation
			// calls the placeholder of the name
			char buffer[32];
			snprintf(buffer, sizeof(buffer), "olol_unimplemented_%d", id);
			text = buffer;
		}
		_names.push_back(text);
	}

	// the identity of a call: the same call is in the table of the engine
	// under two ids, and the first id of the name is the identity
	for (int id = 0; id < (int)_names.size(); ++id) {
		int canonical = id;
		for (int other = 0; other < id; ++other) {
			if (_names[other] == _names[id]) {
				canonical = other;
				break;
			}
		}
		_canonical.push_back(canonical);
	}

	registerEngine();
}

bool ScriptRuntime::registerEngine() {
	if (!_state || !_engine || _names.empty()) {
		// there is no state of the Lua yet, or the engine has no calls:
		// the globals of the engine are not there
		_registered = false;
		return false;
	}

	// the calls of the engine are the globals of the translation: the
	// scripts call them by their names
	for (int id = 0; id < (int)_names.size(); ++id) {
		// a name that is in the table of the engine twice keeps the first
		// call: that call is the identity of the name
		if (_canonical[id] != id)
			continue;
		lua_pushlightuserdata(_state, this);
		lua_pushinteger(_state, id);
		lua_pushcclosure(_state, engineCall, 2);
		lua_setglobal(_state, _names[id].c_str());
	}
	_registered = true;
	return true;
}

bool ScriptRuntime::open(const std::string &directory) {
	close();
	_state = luaL_newstate();
	if (!_state) {
		error("the runtime of the scripts: there is no Lua");
		return false;
	}

	// the libraries that the translation needs: the base, the math, the
	// string and the table.  The libraries of the system (the files, the
	// processes, the packages) are not there: the scripts of the game do
	// not need them, and the game does not want them.
	luaL_requiref(_state, LUA_GNAME, luaopen_base, 1);
	lua_pop(_state, 1);
	luaL_requiref(_state, LUA_MATHLIBNAME, luaopen_math, 1);
	lua_pop(_state, 1);
	luaL_requiref(_state, LUA_STRLIBNAME, luaopen_string, 1);
	lua_pop(_state, 1);
	luaL_requiref(_state, LUA_TABLIBNAME, luaopen_table, 1);
	lua_pop(_state, 1);

	_directory = directory;
	registerEngine();
	return true;
}

void ScriptRuntime::close() {
	if (_state) {
		lua_close(_state);
		_state = nullptr;
	}
	for (std::map<std::string, Module *>::iterator it = _modules.begin();
			it != _modules.end(); ++it)
		delete it->second;
	_modules.clear();
	_known.clear();
	// the names of the calls belong to the engine, not to the state of
	// the Lua: they survive the closing of the state
	_contexts.clear();
	_calls = 0;
	_stopped = false;
	_halted = false;
	_haltRet = 0;
	_lastRet = 0;
	// the state of the Lua is gone: the globals of the engine are gone
	// with it
	_registered = false;
	memset(_lastRegisters, 0, sizeof(_lastRegisters));
}

void ScriptRuntime::setTrace(FILE *trace) {
	_trace = trace;
}

bool ScriptRuntime::hasScript(const std::string &name) {
	// the translation of a script is the file of the translation: the
	// module itself is loaded when the script runs
	std::map<std::string, bool>::iterator it = _known.find(name);
	if (it != _known.end())
		return it->second;
	const std::string path = _directory + "/" + name + ".lua";
	FILE *fh = fopen(path.c_str(), "rb");
	const bool there = fh != nullptr;
	if (fh)
		fclose(fh);
	_known[name] = there;
	return there;
}

ScriptRuntime::Module *ScriptRuntime::moduleOf(const std::string &name) {
	std::map<std::string, Module *>::iterator it = _modules.find(name);
	if (it != _modules.end())
		return it->second;
	if (!_state)
		return nullptr;

	// the file of the translation keeps the name of the script of the game
	const std::string path = _directory + "/" + name + ".lua";
	if (luaL_loadfile(_state, path.c_str()) != LUA_OK) {
		error("the runtime of the scripts: cannot load %s: %s", path.c_str(),
		      lua_tostring(_state, -1));
		lua_pop(_state, 1);
		return nullptr;
	}
	if (lua_pcall(_state, 0, 1, 0) != LUA_OK) {
		error("the runtime of the scripts: %s does not run: %s", path.c_str(),
		      lua_tostring(_state, -1));
		lua_pop(_state, 1);
		return nullptr;
	}

	Module *module = new Module();
	module->name = name;
	module->ref = luaL_ref(_state, LUA_REGISTRYINDEX);
	module->regRef = LUA_NOREF;
	module->depth = 0;
	module->ret = 0;
	memset(module->registers, 0, sizeof(module->registers));

	// the table of the registers
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, "R");
	if (lua_istable(_state, -1))
		module->regRef = luaL_ref(_state, LUA_REGISTRYINDEX);
	else
		lua_pop(_state, 1);
	lua_pop(_state, 1);

	// the entries of the code
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, "entries");
	if (lua_istable(_state, -1)) {
		lua_pushnil(_state);
		while (lua_next(_state, -2)) {
			Entry entry;
			entry.name = tableString(_state, -1, "name");
			const std::string kind = tableString(_state, -1, "kind");
			entry.kind = (kind == "main") ? 0 : ((kind == "function") ? 1 : 2);
			entry.index = tableInt(_state, -1, "index");
			entry.formals = tableInt(_state, -1, "formals");
			entry.frame = tableInt(_state, -1, "frame");
			module->entries.push_back(entry);
			lua_pop(_state, 1);
		}
	}
	lua_pop(_state, 2);

	// the strings of the script (the chunk TEXT of the file of 1994)
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, "strings");
	if (lua_istable(_state, -1)) {
		lua_pushnil(_state);
		while (lua_next(_state, -2)) {
			if (lua_isstring(_state, -1))
				module->strings.push_back(lua_tostring(_state, -1));
			else
				module->strings.push_back(std::string());
			lua_pop(_state, 1);
		}
	}
	lua_pop(_state, 2);

	// the masks of the triggers of the functions
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, "masks");
	if (lua_istable(_state, -1)) {
		lua_pushnil(_state);
		while (lua_next(_state, -2)) {
			if (lua_isnumber(_state, -2))
				module->masks[(int)lua_tointeger(_state, -2)] =
					(int)lua_tointeger(_state, -1);
			lua_pop(_state, 1);
		}
	}
	lua_pop(_state, 2);

	_modules[name] = module;
	return module;
}

const ScriptRuntime::Entry *ScriptRuntime::findEntry(const Module *module, int index) {
	for (size_t i = 0; i < module->entries.size(); ++i) {
		if (module->entries[i].kind == 1 && module->entries[i].index == index)
			return &module->entries[i];
	}
	return nullptr;
}

void ScriptRuntime::setRegisters(Module *module, const int16 *registers, int count) {
	for (int i = 0; i < kRegisters; ++i)
		module->registers[i] = (i < count && registers) ? registers[i] : 0;
	if (module->regRef == LUA_NOREF)
		return;

	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->regRef);
	for (int i = 0; i < kRegisters; ++i) {
		lua_pushinteger(_state, module->registers[i]);
		lua_rawseti(_state, -2, i);
	}
	lua_pop(_state, 1);
}

void ScriptRuntime::readRegisters(Module *module) {
	if (module->regRef == LUA_NOREF)
		return;

	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->regRef);
	for (int i = 0; i < kRegisters; ++i) {
		lua_rawgeti(_state, -1, i);
		module->registers[i] = (int16)lua_tointeger(_state, -1);
		lua_pop(_state, 1);
	}
	lua_pop(_state, 1);
}

int ScriptRuntime::readRet(Module *module) {
	int ret = 0;
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, "ret");
	if (lua_isfunction(_state, -1)) {
		if (lua_pcall(_state, 0, 1, 0) == LUA_OK) {
			ret = (int)lua_tointeger(_state, -1);
			lua_pop(_state, 1);
		} else
			lua_pop(_state, 1);
	} else
		lua_pop(_state, 1);
	lua_pop(_state, 1);
	return ret;
}

void ScriptRuntime::setRet(Module *module, int value) {
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, "set_ret");
	if (lua_isfunction(_state, -1)) {
		lua_pushinteger(_state, value);
		if (lua_pcall(_state, 1, 0, 0) != LUA_OK)
			lua_pop(_state, 1);
	} else
		lua_pop(_state, 1);
	lua_pop(_state, 1);
}

void ScriptRuntime::callReset(Module *module, bool clear) {
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, "reset");
	if (lua_isfunction(_state, -1)) {
		// The state of the script is zeroed before every run.  The cells of
		// the stack of the EMC are zeroed too, but only when the state of
		// the script is a new one: a run inside another run keeps it.
		lua_pushboolean(_state, clear);
		if (lua_pcall(_state, 1, 0, 0) != LUA_OK)
			lua_pop(_state, 1);
	} else
		lua_pop(_state, 1);
	lua_pop(_state, 1);
}

void ScriptRuntime::saveState(Module *module, Saved &saved) {
	readRegisters(module);
	for (int i = 0; i < kRegisters; ++i)
		saved.registers[i] = module->registers[i];
	saved.ret = readRet(module);
}

void ScriptRuntime::restoreState(Module *module, const Saved &saved) {
	for (int i = 0; i < kRegisters; ++i)
		module->registers[i] = saved.registers[i];
	if (module->regRef != LUA_NOREF) {
		lua_rawgeti(_state, LUA_REGISTRYINDEX, module->regRef);
		for (int i = 0; i < kRegisters; ++i) {
			lua_pushinteger(_state, saved.registers[i]);
			lua_rawseti(_state, -2, i);
		}
		lua_pop(_state, 1);
	}
	setRet(module, saved.ret);
}

bool ScriptRuntime::callEntry(Module *module, const Entry *entry) {
	bool ok = false;
	lua_rawgeti(_state, LUA_REGISTRYINDEX, module->ref);
	lua_getfield(_state, -1, entry->name.c_str());
	if (!lua_isfunction(_state, -1)) {
		error("the script %s: there is no function %s", module->name.c_str(),
		      entry->name.c_str());
		lua_pop(_state, 1);
		lua_pop(_state, 1);
		return false;
	}

	// the arguments of the call: the EMC reads them out of the frame of
	// the caller, and the frame of a function that the engine starts lies
	// outside the state of the script, so the value of the arguments is
	// zero on both sides of the gate.
	for (int i = 0; i < entry->formals; ++i)
		lua_pushinteger(_state, 0);

	// The frame of the call: the frame pointer of the function, the frame
	// pointer that was saved and the address of the return.  The state of
	// the EMC is zeroed before every run (EMCInterpreter::init), so the
	// frame pointer is the one of the entry, and the cells of the frame
	// that the entry does not have are zero.
	lua_pushinteger(_state, EMCState::kStackSize + 1);
	lua_pushinteger(_state, 0);
	lua_pushinteger(_state, 0);

	const int status = lua_pcall(_state, entry->formals + entry->frame, 1, 0);
	if (status == LUA_OK) {
		ok = true;
	} else {
		const char *message = lua_tostring(_state, -1);
		if (message && strstr(message, "STOP"))
			_stopped = true;
		else if (message && strstr(message, "HALT"))
			_halted = true;
		else if (message && strstr(message, "QUIT"))
			// the game asks to stop: the interpreter of the EMC stops the
			// script here and the state of the script is lost
			_quit = true;
		else {
			// the script of the game failed: the state that the script was
			// to make is not there, and the game cannot go on without it
			_failed = true;
			_failure = message ? message : "?";
			error("the script %s: %s", module->name.c_str(), _failure.c_str());
		}
	}
	lua_pop(_state, 1);
	lua_pop(_state, 1);
	return ok;
}

bool ScriptRuntime::loadData(EMCData *data, const std::string &name) {
	if (!data)
		return false;

	Module *module = moduleOf(name);
	if (!module)
		return false;

	// The strings of the script: the table of the offsets (16 bit big
	// endian) and the names themselves (null-terminated).  The engine reads
	// a string of the script by its index in the table.
	const std::vector<std::string> &strings = module->strings;
	size_t tableSize = (strings.size() + 1) * 2;
	std::vector<uint8_t> buffer(tableSize, 0);
	size_t at = tableSize;
	for (size_t i = 0; i < strings.size(); i++) {
		const uint16 offset = (uint16)at;
		buffer[i * 2] = (uint8)(offset >> 8);
		buffer[i * 2 + 1] = (uint8)(offset & 0xFF);
		buffer.insert(buffer.end(), strings[i].begin(), strings[i].end());
		buffer.push_back(0);
		at += strings[i].size() + 1;
	}

	delete[] data->text;
	data->text = new uint8[buffer.size()];
	memcpy(data->text, buffer.data(), buffer.size());

	// The table of the functions: the mask of the trigger of every
	// function of the table ORDR.  The code of the function is in the
	// translation, so the table of the words of the script is not needed:
	// the word of the mask is enough.
	size_t count = 0;
	for (const auto &entry : module->entries)
		if (entry.kind == 1 && (size_t)entry.index + 1 > count)
			count = (size_t)entry.index + 1;

	delete[] data->ordr;
	data->ordr = new uint16[count + 1];
	for (size_t i = 0; i <= count; i++)
		data->ordr[i] = 0xFFFF;
	data->ordrSize = (count + 1) * 2;

	delete[] data->data;
	data->data = new uint16[count + 2];
	memset(data->data, 0, (count + 2) * sizeof(uint16));
	data->dataSize = (count + 2) * 2;

	for (const auto &entry : module->entries) {
		if (entry.kind != 1 || entry.index < 0)
			continue;
		const std::map<int, int>::const_iterator it =
			module->masks.find(entry.index);
		if (it == module->masks.end())
			continue;

		data->ordr[entry.index] = (uint16)entry.index;
		data->data[entry.index] = (uint16)it->second;
	}

	return true;
}
bool ScriptRuntime::run(EMCData *data, const std::string &name, int index, int flags,
                         const int16 *registers, int count, bool checkMask) {
	if (!_state)
		return false;

	// the calls of the engine are the globals of the translation: they
	// have to be there before the script runs
	syncEngine();

	Module *module = moduleOf(name);
	if (!module)
		return false;

	// a run may happen inside another run: the state of the run below has
	// to survive it, the way the state of the EMC survived it
	const bool nested = module->depth > 0;
	Saved saved;
	if (nested) {
		saveState(module, saved);
	} else {
		// the failure belongs to the run that is on the top
		_failed = false;
		_failure.clear();
	}

	// the state of the script: the EMC state is zeroed before every run
	callReset(module, !nested);
	setRegisters(module, registers, count);
	module->ret = 0;

	if (!nested) {
		_calls = 0;
		_stopped = false;
		_quit = false;
		_halted = false;
		_haltRet = 0;
	}

	bool ok = false;

	// the entry of the code: the same checks as EMCInterpreter::start
	if (data && data->ordr && data->data && index >= 0 &&
			index < (int)(data->ordrSize / 2)) {
		const uint16 offset = data->ordr[index];
		if (offset != 0xFFFF && offset + 1 < (int)(data->dataSize / 2)) {
			const int mask = data->data[offset];
			if (!checkMask || (mask & flags)) {
				const Entry *entry = findEntry(module, index);
				if (entry) {
					Context context;
					context.data = data;
					context.module = module;
					_contexts.push_back(context);
					module->depth++;
					ok = callEntry(module, entry);
					module->depth--;
					_contexts.pop_back();

					// the state of the run: the registers and the
					// value of the last call
					readRegisters(module);
					if (_halted) {
						// The call of the engine has stopped the script: the value
						// of the call is the value of the last call, the way the
						// interpreter of the EMC keeps it, and the code of the
						// translation did not have the time to take it.
						module->ret = _haltRet;
					} else if (_stopped) {
						// the call that broke the cap of the calls
						// returns zero in the EMC, and the interpreter
						// keeps that value: the translation has to agree
						// with the oracle on it
						module->ret = 0;
					} else {
						module->ret = readRet(module);
					}
				}
			}
		}
	}

	if (nested)
		restoreState(module, saved);

	_lastRet = module->ret;
	for (int i = 0; i < kRegisters; ++i)
		_lastRegisters[i] = module->registers[i];
	return ok;
}

int ScriptRuntime::engineCall(lua_State *state) {
	ScriptRuntime *self = (ScriptRuntime *)lua_touserdata(state, lua_upvalueindex(1));
	const int id = (int)lua_tointeger(state, lua_upvalueindex(2));
	return self->callEngine(id, state);
}

int ScriptRuntime::callEngine(int id, lua_State *state) {
	const int count = lua_gettop(state);

	EMCState script;
	memset(&script, 0, sizeof(script));

	// The instruction pointer of the state of the call: the engine asks
	// the script to stop by setting it to zero (the call of the level
	// does it), and the interpreter of the EMC stops the script there.
	// The state of the call is not the state of the script that runs in
	// Lua, so the pointer is only a mark here: it says that the script
	// has not asked to stop yet.
	static const uint16 s_scriptRuns = 0;
	script.ip = &s_scriptRuns;

	// The context of the call: the cells of the stack of the EMC under the
	// arguments.  The translation puts them in a table of their own, so
	// that they are not the arguments of the call.
	int args = count;
	bool hasContext = false;
	int ctxLen = 0;
	if (count > 0 && lua_istable(state, count)) {
		hasContext = true;
		--args;
		ctxLen = (int)lua_rawlen(state, count);
	}

	// The frame of the call: the arguments of the call are the values that
	// the script has pushed, and the first argument is the top of the
	// stack, the way the EMC read them.  The cells of the context are
	// under the arguments, so they need the room of their own: the stack
	// of the EMC is a hundred cells, and the arguments and the context
	// have to fit into it.
	script.bp = EMCState::kStackSize + 1;
	const int cells = args + ctxLen;
	script.sp = EMCState::kStackLastEntry - cells;
	if (script.sp < 0)
		script.sp = 0;
	for (int i = 0; i < args; ++i) {
		const int pos = script.sp + i;
		if (pos >= 0 && pos < EMCState::kStackSize)
			script.stack[pos] = (int16)lua_tointeger(state, i + 1);
	}

	// the cells of the context: they are under the arguments, the way the
	// EMC has them (the dialogue of the game takes its numbers from them)
	if (hasContext) {
		const int len = (int)lua_rawlen(state, count);
		for (int i = 0; i < len; ++i) {
			lua_rawgeti(state, count, i + 1);
			const int pos = script.sp + args + i;
			if (pos >= 0 && pos < EMCState::kStackSize)
				script.stack[pos] = (int16)lua_tointeger(state, -1);
			lua_pop(state, 1);
		}
	}

	// the state of the script that is running: the data of the script (the
	// table of the strings) and the registers
	if (!_contexts.empty()) {
		script.dataPtr = _contexts.back().data;
		Module *module = _contexts.back().module;
		readRegisters(module);
		for (int i = 0; i < kRegisters; ++i)
			script.regs[i] = module->registers[i];
	}

	++_calls;
	if (_calls > kMaxCalls) {
		_stopped = true;
		return luaL_error(state, "STOP");
	}

	if (_trace) {
		fprintf(_trace, "CALL %d %s", id < (int)_canonical.size() ? _canonical[id] : id,
		        id < (int)_names.size() ? _names[id].c_str() : "");
		for (int i = 0; i < args; ++i)
			fprintf(_trace, " %d", (int)script.stack[script.sp + i]);
		fprintf(_trace, "\n");
	}

	int ret = 0;
	if (_engine && id >= 0 && id < (int)_names.size())
		ret = _engine->scriptCall(id, &script);
	// The script waits for the player: the wait is not a run away of the
	// script, and the cap of the calls must not stop it.
	if (_engine && _engine->waitingForInput())
		_calls = 0;
	// The game asks to stop: the interpreter of the EMC checks the flag
	// between the instructions of the script and stops it at the next
	// one, and the state of the script is lost.  The runtime stops the
	// script the same way.
	if (_engine && _engine->shouldQuit())
		return luaL_error(state, "QUIT");

	// The engine has asked the script to stop: the call of the level
	// sets the instruction pointer of the script to zero, and the
	// interpreter of the EMC stops the script there.  The runtime has to
	// stop it as well: the rest of the script would run with the state of
	// the game that the call has changed (the level of the game is another
	// one), and the game would break.
	if (!script.ip) {
		_halted = true;
		_haltRet = ret;
		return luaL_error(state, "HALT");
	}

	// the value of the call of the engine is the integer of 16 bits
	lua_pushinteger(state, (int)(int16)ret);
	return 1;
}

} // End of namespace Kyra

#endif
