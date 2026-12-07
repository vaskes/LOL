/*
 * lolcore — the debugger console.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "host/lol_debugger.h"

#include <cstdarg>
#include <cstdio>

namespace lol {

void Debugger::registerCmd(const char *name, DebugCommand command) {
	if (!name || !command)
		return;
	_commands[String(name)] = command;
}

void Debugger::debugPrintf(const char *format, ...) {
	if (!format)
		return;

	char buffer[1024];
	va_list va;
	va_start(va, format);
	vsnprintf(buffer, sizeof(buffer), format, va);
	va_end(va);

	_output.push_back(String(buffer));
}

void Debugger::debugPrintf(const String &text) {
	_output.push_back(text);
}

bool Debugger::execCommand(const char *name, int argc, const char **argv) {
	if (!name)
		return false;

	std::map<String, DebugCommand>::const_iterator it = _commands.find(String(name));
	if (it == _commands.end())
		return false;

	return it->second(argc, argv);
}

} // namespace lol
