/*
 * script/script_lua.h
 *
 * The runtime of the scripts of the game in Lua.
 *
 * The game of 1994 keeps its logic in the pseudo assembly of Westwood (the
 * EMC) inside the .INF members of the packs of the CD.  The port translates
 * that code into Lua (tools/script_lua.py), and this runtime runs the
 * translation: it calls the functions of the table ORDR of a script, it
 * gives the scripts the calls of the engine, and it keeps the state of the
 * script the way the EMC kept it (the registers, the value of the last call,
 * and the frame of every call).
 *
 * The runtime does not know the engine: the port gives it the way to call
 * the functions of the engine and the names of them.  The names are the
 * names of the table setupOpcodeTable() of lolcore/game/script/script_lol.cpp,
 * and the translation of the scripts calls the engine by these names.
 *
 * The runtime does not read the EMC either: the port gives it the data of
 * the script that is running, and the runtime reads out of it the table of
 * the strings and the masks of the triggers, the same way the interpreter
 * of the EMC read them.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef KYRA_SCRIPT_LUA_H
#define KYRA_SCRIPT_LUA_H

#include "game/script/script.h"

#include <cstdio>
#include <map>
#include <string>
#include <vector>

struct lua_State;

namespace Kyra {

/**
 * The calls of the engine.
 *
 * The runtime calls the functions of the engine through this interface, so
 * that the runtime does not have to know the engine, and so that the gate
 * of the runtime can put the stubs of the calls in their place.
 */
class ScriptEngine {
public:
	virtual ~ScriptEngine() {}

	/** The call of the engine: the id of the call and the state of the script. */
	virtual int scriptCall(int id, EMCState *state) = 0;

	/** The name of the call of the engine: the id of the call and the name. */
	virtual const char *scriptCallName(int id) const = 0;

	/** The number of the calls of the engine. */
	virtual int scriptCallCount() const = 0;

	/**
	 * True when the game asks to stop.
	 *
	 * The interpreter of the EMC stops the script of the game when the
	 * game asks to stop, and the state of the script is lost.  The runtime
	 * of the scripts in Lua does the same.
	 */
	virtual bool shouldQuit() const = 0;

	/**
	 * True when the game waits for the player.
	 *
	 * The runtime of the scripts in Lua stops a script that makes too many
	 * calls of the engine, so that a script that runs away cannot hang the
	 * game.  A script that waits for the player is not running away: the
	 * wait can last as long as the player wants, and the script must not
	 * be stopped in the middle of it.
	 */
	virtual bool waitingForInput() const { return false; }
};

class ScriptRuntime {
public:
	ScriptRuntime();
	~ScriptRuntime();

	/** The engine: the calls of the engine and their names. */
	void setEngine(ScriptEngine *engine);

	/** The directory of the translations of the scripts. */
	bool open(const std::string &directory);
	void close();

	/** True when the translation of the script is there. */
	bool hasScript(const std::string &name);

	/**
	 * The run of one function of the table ORDR of a script.
	 *
	 * The data of the script gives the table of the strings and the masks
	 * of the triggers.  The registers are the ones that the engine writes
	 * before the call.  The mask of the trigger of the function is checked
	 * when the engine calls the function of the table ORDR, and it is not
	 * checked when the engine starts the script itself.
	 *
	 * The run returns true when the function has been run.
	 */
	bool run(EMCData *data, const std::string &name, int index, int flags,
	         const int16 *registers, int count, bool checkMask);

	/**
	 * The data of a script: the table of the strings and the masks of the
	 * triggers.
	 *
	 * The data of the script of 1994 is in the file of the original game.
	 * In the path of the port it is in the translation of the script, and
	 * the file of the original game is not read at all.
	 *
	 * @param data  the data of the script, to fill
	 * @param name  the name of the script
	 * @return true when the data of the script was filled
	 */
	bool loadData(EMCData *data, const std::string &name);

	/** The trace of the calls of the engine: the gate of the runtime. */
	void setTrace(FILE *trace);

	/** The number of the calls of the engine since the last run. */
	int calls() const { return _calls; }

	/** True when the run stopped because there were too many calls. */
	bool stopped() const { return _stopped; }

	/**
	 * True when the engine has asked the script to stop.
	 *
	 * The call of the level sets the instruction pointer of the script to
	 * zero, and the interpreter of the EMC stops the script there.  The
	 * runtime stops it as well, the same way.
	 */
	bool halted() const { return _halted; }

	/** True when the last run of a script failed. */
	bool failed() const { return _failed; }

	/** The message of the failure of the last run of a script. */
	const std::string &failure() const { return _failure; }

	/** The value of the last call and the registers of the last run. */
	int lastRet() const { return _lastRet; }
	const int16 *lastRegisters() const { return _lastRegisters; }

private:
	ScriptRuntime(const ScriptRuntime &);
	ScriptRuntime &operator=(const ScriptRuntime &);

	/** One entry of the code of a script: a function of the table ORDR. */
	struct Entry {
		std::string name;
		int kind;
		int index;
		int formals;
		int frame;
	};

	/** The state of a script that a run has to give back to the run below. */
	struct Saved {
		int16 registers[30];
		int ret;
	};

	/** One script: the module of the translation and the state of it. */
	struct Module {
		std::string name;
		int ref;
		int regRef;
		int depth;
		int ret;
		int16 registers[30];
		std::vector<Entry> entries;

		/** The strings of the script (the chunk TEXT of the file of 1994). */
		std::vector<std::string> strings;

		/** The masks of the triggers of the functions, by the index of the
		 *  function in the table ORDR. */
		std::map<int, int> masks;
	};

	/** The run that is going on: the script and its data. */
	struct Context {
		EMCData *data;
		Module *module;
	};

	Module *moduleOf(const std::string &name);
	const Entry *findEntry(const Module *module, int index);
	bool registerEngine();
	void syncEngine();
	void callReset(Module *module, bool clear);
	bool callEntry(Module *module, const Entry *entry);
	void setRegisters(Module *module, const int16 *registers, int count);
	void readRegisters(Module *module);
	int readRet(Module *module);
	void setRet(Module *module, int value);
	void saveState(Module *module, Saved &saved);
	void restoreState(Module *module, const Saved &saved);
	int callEngine(int id, lua_State *state);
	static int engineCall(lua_State *state);

	lua_State *_state;
	ScriptEngine *_engine;
	FILE *_trace;
	std::string _directory;
	std::map<std::string, Module *> _modules;
	std::map<std::string, bool> _known;
	std::vector<std::string> _names;
	std::vector<int> _canonical;
	std::vector<Context> _contexts;
	int _calls;
	bool _stopped;
	bool _quit;
	bool _halted;
	int _haltRet;
	bool _registered;
	bool _failed;
	std::string _failure;
	int _lastRet;
	int16 _lastRegisters[30];
};

} // End of namespace Kyra

#endif
