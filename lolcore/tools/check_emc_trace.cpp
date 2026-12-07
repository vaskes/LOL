/*
 * check_emc_trace.cpp - the oracle of the scripts of the game.
 *
 * The tool runs the interpreter of the port (the EMC of
 * lolcore/game/script/script.cpp) over the scripts of the game and writes
 * the trace of the calls of the engine.  The translation of the scripts
 * into Lua (tools/script_lua.py) has to give the same trace, word for
 * word: that is the gate of the translation.
 *
 * The calls of the engine are the stubs of the table of
 * tools/script_stubs.py: they write the trace and they return a value
 * that is a function of the id of the call and of its arguments, so the
 * two sides have to agree on the arguments and on the value that comes
 * back.
 *
 * The state of the script is zeroed before every run, and the memory
 * around the stack of the state is zeroed as well: the parameters of the
 * functions that the engine calls are read out of the frame, and the port
 * leaves them undefined.  Zero is the value that the translation takes
 * for them too.
 *
 * Usage:
 *   check_emc_trace <the directory of the scripts> <the file of the runs>
 *
 * The file of the runs holds one line per run:
 *   <the name of the script> <the number of the function> <the flags>
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/script/script.h"

#include "game/engine/kyra_v1.h"

#include "emc_stubs.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

namespace lol {

// The stream of the platform asks the host for the files that it opens.  The
// oracle is a program of its own, so it opens the files of its directory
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

// The log of the game is not the trace of the oracle: the oracle writes
// its trace to its own file, so the log of the interpreter is dropped.
void debugC(int level, uint32_t channel, const char *fmt, ...) {
	(void)level;
	(void)channel;
	(void)fmt;
}

void debug(int level, const char *fmt, ...) {
	(void)level;
	(void)fmt;
}

void warning(const char *fmt, ...) {
	(void)fmt;
}

void error(const char *fmt, ...) {
	(void)fmt;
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

/** The directory of the scripts of the game. */
std::string g_dir;

/** The file that the trace goes to. */
FILE *g_out = stdout;

/** The number of the steps that one run may take. */
const long kMaxSteps = 2000000;

/** The number of the calls of the engine that one run may take. */
const long kMaxCalls = 100000;

/** The calls of the engine of the run that is going on. */
long g_calls = 0;

/** True when the run has to stop. */
bool g_stop = false;

/**
 * The state of the script with the memory around its stack.
 *
 * The interpreter reads the parameters of a function out of the frame of
 * the state, and the frame of a function that the engine calls is outside
 * the state.  The memory around the state is zeroed here, so that those
 * reads have a value that both sides can agree on.
 */
struct StateSlot {
	Kyra::EMCState state;
	int16 pad[16];
};

/** The resource that serves the scripts of the game out of the directory. */
class FileResource : public Kyra::Resource {
public:
	lol::ReadStream *createReadStream(const lol::Path &file) override {
		lol::Path path = g_dir.empty() ? file : lol::Path(g_dir).join(file);
		return new lol::FileReadStream(path);
	}
};

/** The trace of one call of the engine. */
void trace_call(int id, const char *name, const int *args, int n) {
	fprintf(g_out, "CALL %d %s", id, name);
	for (int i = 0; i < n; ++i)
		fprintf(g_out, " %d", args[i]);
	fprintf(g_out, "\n");
}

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

/** The table of the calls of the engine: the stubs of the oracle. */
lol::Array<const Kyra::Opcode *> build_table() {
	lol::Array<const Kyra::Opcode *> table;
	for (const Kyra::EmcStub *stub = Kyra::kEmcStubs; stub->name; ++stub) {
		if (!stub->implemented) {
			// the port does not implement this call: it returns zero and it
			// warns.  The empty callback is the same thing.
			table.push_back(new lol::Functor1<Kyra::EMCState *, int>());
			continue;
		}
		table.push_back(new lol::Functor1<Kyra::EMCState *, int>(
			[stub](Kyra::EMCState *script) -> int {
				int args[16];
				++g_calls;
				if (g_calls > kMaxCalls) {
					g_stop = true;
					return 0;
				}
				int n = stub->arity > 16 ? 16 : stub->arity;
				for (int i = 0; i < n; ++i) {
					int pos = script->sp + i;
					args[i] = (pos >= 0 && pos < Kyra::EMCState::kStackSize)
					        ? (int)script->stack[pos] : 0;
				}
				trace_call(stub->canonical, stub->name, args, n);
				// The call stops the script: the engine sets the instruction
				// pointer of the script to zero, and the interpreter of the EMC
				// stops the script there.
				if (stub->stops)
					script->ip = 0;
				return stub_value(stub->canonical, args, n);
			}));
	}
	return table;
}

/** The runs of the file of the runs. */
struct Run {
	std::string script;
	int func;
	int flags;
};

std::vector<Run> read_runs(const char *path) {
	std::vector<Run> out;
	FILE *fh = fopen(path, "r");
	if (!fh) {
		fprintf(stderr, "check_emc_trace: the file of the runs is not there: %s\n", path);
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

} // namespace

int main(int argc, char **argv) {
	if (argc < 3) {
		fprintf(stderr, "usage: check_emc_trace <the directory> <the file of the runs>\n");
		return 2;
	}

	g_dir = argv[1];
	if (argc >= 4) {
		g_out = fopen(argv[3], "w");
		if (!g_out) {
			fprintf(stderr, "check_emc_trace: the file of the trace is not there: %s\n", argv[3]);
			return 2;
		}
	}
	std::vector<Run> runs = read_runs(argv[2]);
	if (runs.empty()) {
		fprintf(stderr, "check_emc_trace: there is no run to do\n");
		return 2;
	}

	lol::Array<const Kyra::Opcode *> table = build_table();

	FileResource resource;
	Kyra::KyraEngine_v1 engine;
	engine.setResource(&resource);
	Kyra::EMCInterpreter interpreter(&engine);

	Kyra::EMCData data;
	memset(&data, 0, sizeof(data));
	std::string loaded;

	for (size_t i = 0; i < runs.size(); ++i) {
		const Run &run = runs[i];
		if (loaded != run.script) {
			if (!loaded.empty())
				interpreter.unload(&data);
			memset(&data, 0, sizeof(data));
			interpreter.load(run.script.c_str(), &data, &table);
			loaded = run.script;
		}

		fprintf(g_out, "SCRIPT %s\n", run.script.c_str());
		fprintf(g_out, "FUNC %d\n", run.func);

		StateSlot slot;
		memset(&slot, 0, sizeof(slot));
		Kyra::EMCState *state = &slot.state;
		interpreter.init(state, &data);
		interpreter.start(state, run.func);

		// the state that the engine writes before the call
		state->regs[0] = (int16)run.flags;
		state->regs[1] = 1;
		state->regs[2] = 0;
		state->regs[3] = 0;
		state->regs[4] = 0;
		state->regs[5] = 0;
		state->regs[6] = 0;

		long steps = 0;
		g_calls = 0;
		g_stop = false;
		if (state->ip && (*(state->ip - 1) & run.flags)) {
			while (interpreter.isValid(state) && steps < kMaxSteps && !g_stop) {
				interpreter.run(state);
				++steps;
			}
		}
		if (steps >= kMaxSteps)
			fprintf(g_out, "STOP steps=%ld\n", steps);
		if (g_stop)
			fprintf(g_out, "STOP calls=%ld\n", g_calls);

		fprintf(g_out, "END ret=%d regs=%d,%d,%d,%d,%d,%d,%d,%d\n", (int)state->retValue,
		       (int)state->regs[0], (int)state->regs[1], (int)state->regs[2],
		       (int)state->regs[3], (int)state->regs[4], (int)state->regs[5],
		       (int)state->regs[6], (int)state->regs[7]);
		fflush(g_out);
	}

	if (!loaded.empty())
		interpreter.unload(&data);
	if (g_out != stdout)
		fclose(g_out);
	return 0;
}
