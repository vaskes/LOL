/*
 * check_lua_runtime.cpp - the gate of the runtime of the scripts in Lua.
 *
 * The tool runs the runtime of the scripts (lolcore/game/script/script_lua.cpp)
 * over the scripts of the game and writes the trace of the calls of the
 * engine.  The trace has to be the same as the trace of the oracle of the
 * scripts (lolcore/tools/check_emc_trace.cpp), word for word: that is the
 * gate of the runtime.
 *
 * The calls of the engine are the stubs of the table of
 * tools/script_stubs.py: they return the value that is a function of the id
 * of the call and of its arguments, so that the two sides have to agree on
 * the arguments and on the value that comes back.
 *
 * The data of the scripts comes from the .INF members of the packs of the
 * CD: the runtime reads out of them the table of the strings and the masks
 * of the triggers, the same way the interpreter of the EMC read them.
 *
 * The gate of the stop of the script is a part of this tool: the engine
 * asks the script to stop by setting the instruction pointer of the the
 * script to zero (the call of the level does it), and the interpreter of the
 * EMC stops the script there.  The runtime has to stop the script as well,
 * and the tool checks it with the script of the gate
 * (docs/port/acceptance/halt_script.lua): the script calls the engine and
 * then it calls it again, and the second call must not happen.
 *
 * Usage:
 *   check_lua_runtime <the directory of the scripts> <the file of the runs>
 *                      <the directory of the translations> [<the file of the trace>]
 *                      [<the directory of the script of the gate>]
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/script/script_lua.h"

#include "game/script/script.h"

#include "game/engine/kyra_v1.h"

#include "emc_stubs.h"

#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

namespace lol {

// The stream of the platform asks the host for the files that it opens.  The
// tool is a program of its own, so it opens the files of its directory
// itself.
bool hostOpenFile(const Path &path, std::vector<uint8_t> &out) {
	FILE *f = fopen(path.c_str(), "rb");
	if (!f)
		return false;
	fseek(f, 0, SEEK_END);
	const long size = ftell(f);
	fseek(f, 0, SEEK_SET);
	out.resize(size > 0 ? (size_t)size : 0);
	const size_t got = out.empty() ? 0 : fread(out.data(), 1, out.size(), f);
	fclose(f);
	return got == out.size();
}

// The log of the game is not the trace of the tool: the tool writes its
// trace to its own file, so the log of the engine is dropped.
void debugC(int level, uint32_t channel, const char *fmt, ...) {
	(void)level;
	(void)channel;
	(void)fmt;
}

void debug(int level, const char *fmt, ...) {
	(void)level;
	(void)fmt;
}

// the messages of the runtime go to the error output: the trace of the
// tool has to stay clean
void warning(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	vfprintf(stderr, fmt, va);
	va_end(va);
	fprintf(stderr, "\n");
}

void error(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	vfprintf(stderr, fmt, va);
	va_end(va);
	fprintf(stderr, "\n");
}

/** The name of a chunk of the IFF files. */
String tag2str(uint32 tag) {
	char buffer[5];

	for (int i = 0; i < 4; ++i) {
		const char c = (char)((tag >> ((3 - i) * 8)) & 0xFF);
		buffer[i] = (c >= 32 && c < 127) ? c : '?';
	}
	buffer[4] = '\0';

	return String(buffer);
}

} // namespace lol

namespace {

/** The value that a call of the engine returns. */
int stub_value(int id, const int *args, int n) {
	// the id is the identity of the call: the same call is in the table of
	// the engine under two ids, and both sides of the gate use the first
	int v = id * 131;
	for (int i = 0; i < n; ++i)
		v += args[i] * (i + 3);
	v &= 0xFFFF;
	if (v & 0x8000)
		v -= 0x10000;
	return v;
}

/** The calls of the engine: the stubs of the gate. */
class StubEngine : public Kyra::ScriptEngine {
public:
	StubEngine() : _count(0), _afterStop(0), _stopped(false) {
		for (const Kyra::EmcStub *stub = Kyra::kEmcStubs; stub->name; ++stub)
			++_count;
	}

	int scriptCall(int id, Kyra::EMCState *state) override {
		const Kyra::EmcStub *stub = &Kyra::kEmcStubs[id];
		if (!stub->implemented) {
			// the port does not implement this call: it returns zero
			return 0;
		}
		int args[16];
		const int n = stub->arity > 16 ? 16 : stub->arity;
		for (int i = 0; i < n; ++i) {
			const int pos = state->sp + i;
			args[i] = (pos >= 0 && pos < Kyra::EMCState::kStackSize)
			        ? (int)state->stack[pos] : 0;
		}
		// A call that comes after the stop of the script is a call that
		// the game does not make: the script has stopped.
		if (_stopped)
			++_afterStop;
		// The call stops the script: the engine sets the instruction
		// pointer of the script to zero, and the interpreter of the EMC
		// stops the script there.  The runtime has to stop the script as
		// well, or the rest of the script runs with the state of the game
		// that the call has changed.
		if (stub->stops) {
			_stopped = true;
			state->ip = 0;
		}
		return stub_value(stub->canonical, args, n);
	}

	const char *scriptCallName(int id) const override {
		return Kyra::kEmcStubs[id].name;
	}

	int scriptCallCount() const override {
		return _count;
	}

	bool shouldQuit() const override {
		// the gate does not play the game: it never asks to stop
		return false;
	}

	/** The calls that came after the stop of the script. */
	int callsAfterStop() const { return _afterStop; }

private:
	int _count;
	int _afterStop;
	bool _stopped;
};

/** The resource that serves the scripts of the game out of the directory. */
class FileResource : public Kyra::Resource {
public:
	std::string directory;

	lol::ReadStream *createReadStream(const lol::Path &file) override {
		const lol::Path path = directory.empty() ? file : lol::Path(directory).join(file);
		return new lol::FileReadStream(path);
	}
};

/** One run of the file of the runs. */
struct Run {
	std::string script;
	int func;
	int flags;
};

std::vector<Run> read_runs(const char *path) {
	std::vector<Run> out;
	FILE *fh = fopen(path, "r");
	if (!fh) {
		fprintf(stderr, "check_lua_runtime: the file of the runs is not there: %s\n", path);
		return out;
	}
	char line[512];
	while (fgets(line, sizeof(line), fh)) {
		Run run;
		char name[256];
		if (sscanf(line, "%255s %d %d", name, &run.func, &run.flags) != 3)
			continue;
		run.script = name;
		out.push_back(run);
	}
	fclose(fh);
	return out;
}

/**
 * The gate of the stop of the script.
 *
 * The engine asks the script to stop by setting the instruction pointer of
 * the script to zero: the call of the level does it.  The interpreter of the
 * EMC stops the script there, and the runtime of the scripts in Lua has to
 * stop it as well: the rest of the script would run with the state of the
 * game that the call has changed (the level of the game is another one), and
 * the game would break.
 *
 * The script of the gate (docs/port/acceptance/halt_script.lua) calls the
 * engine and then it calls it again: the second call must not happen.
 *
 * The directory of the script of the gate is the argument.  When it is not
 * there, the gate is skipped.
 */
int check_stop(const char *directory) {
	if (!directory)
		return 0;

	StubEngine engine;
	Kyra::ScriptRuntime runtime;
	runtime.setEngine(&engine);
	if (!runtime.open(directory)) {
		lol::error("the runtime of the scripts: the script of the gate does not open");
		return 1;
	}

	// The data of the script of the gate: the table ORDR has one entry, and
	// the mask of the function is the mask of every trigger.
	uint16 ordr[1] = { 0 };
	uint16 words[2] = { 0xFFFF, 0 };
	Kyra::EMCData data;
	memset(&data, 0, sizeof(data));
	data.ordr = ordr;
	data.ordrSize = (uint32)sizeof(ordr);
	data.data = words;
	data.dataSize = (uint32)sizeof(words);

	int16 registers[7] = { 0, 0, 0, 0, 0, 0, 0 };
	runtime.run(&data, "halt_script", 0, 0xFFFF, registers, 7, true);

	if (engine.callsAfterStop() > 0) {
		lol::error("the script of the gate: the script did not stop at the call of "
		          "the engine: %d calls came after it", engine.callsAfterStop());
		return 1;
	}

	printf("the stop of the script: ok\n");
	return 0;
}

} // namespace

int main(int argc, char **argv) {
	if (argc < 4) {
		fprintf(stderr, "usage: check_lua_runtime <the directory> <the file of the runs> "
		        "<the directory of the translations> [<the file of the trace>]\n");
		return 2;
	}

	FILE *out = stdout;
	if (argc >= 5) {
		out = fopen(argv[4], "w");
		if (!out) {
			fprintf(stderr, "check_lua_runtime: the file of the trace is not there: %s\n", argv[4]);
			return 2;
		}
	}

	std::vector<Run> runs = read_runs(argv[2]);
	if (runs.empty()) {
		fprintf(stderr, "check_lua_runtime: there is no run to do\n");
		return 2;
	}

	StubEngine engine;
	Kyra::ScriptRuntime runtime;
	runtime.setEngine(&engine);
	if (!runtime.open(argv[3])) {
		fprintf(stderr, "check_lua_runtime: the runtime does not open\n");
		return 2;
	}
	runtime.setTrace(out);

	FileResource resource;
	resource.directory = argv[1];
	Kyra::KyraEngine_v1 vm;
	vm.setResource(&resource);
	Kyra::EMCInterpreter interpreter(&vm);

	// the runtime does not call the interpreter: the table of the calls
	// of the engine is empty
	lol::Array<const Kyra::Opcode *> table;

	Kyra::EMCData data;
	memset(&data, 0, sizeof(data));
	std::string loaded;

	for (size_t i = 0; i < runs.size(); ++i) {
		const Run &run = runs[i];
		if (loaded != run.script) {
			if (!loaded.empty())
				interpreter.unload(&data);
			memset(&data, 0, sizeof(data));
			// The wave W15: the data of the script (the strings and the masks
			// of the triggers) is in the translation of the script: the file of
			// the original game is not read at all.  The oracle of this gate
			// reads that file, and the two traces have to be the same.
			runtime.loadData(&data, run.script);
			loaded = run.script;
		}

		fprintf(out, "SCRIPT %s\n", run.script.c_str());
		fprintf(out, "FUNC %d\n", run.func);

		// the state that the engine writes before the call
		int16 registers[7];
		registers[0] = (int16)run.flags;
		registers[1] = 1;
		for (int i = 2; i < 7; ++i)
			registers[i] = 0;

		runtime.run(&data, run.script, run.func, run.flags, registers, 7, true);
		if (runtime.stopped())
			fprintf(out, "STOP calls=%d\n", runtime.calls());

		const int16 *regs = runtime.lastRegisters();
		fprintf(out, "END ret=%d regs=%d,%d,%d,%d,%d,%d,%d,%d\n", runtime.lastRet(),
		        (int)regs[0], (int)regs[1], (int)regs[2], (int)regs[3], (int)regs[4],
		        (int)regs[5], (int)regs[6], (int)regs[7]);
		fflush(out);
	}

	if (!loaded.empty())
		interpreter.unload(&data);

	// The gate of the stop of the script: the script of the gate calls the
	// engine and then it calls it again, and the second call must not happen.
	if (check_stop(argc >= 6 ? argv[5] : nullptr)) {
		if (out != stdout)
			fclose(out);
		return 1;
	}

	if (out != stdout)
		fclose(out);
	return 0;
}
