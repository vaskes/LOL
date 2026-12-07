/*
 * lolcore — the debugger console.
 *
 * The framework had a whole console subsystem: a window, a command line,
 * a history, a script engine and a remote debugger. None of that is needed
 * here.
 *
 * What the game needs is smaller: a place to register the commands the
 * game offers, a way to print a line of output, and a way to say that the
 * console should close. That is this class.
 *
 * The commands themselves are the game's own: the engine's debugger
 * registers them, and the host runs the one the player typed.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_DEBUGGER_H
#define LOLCORE_DEBUGGER_H

#include "platform/lol_base_types.h"
#include "platform/lol_container.h"
#include "platform/lol_string.h"

#include <functional>
#include <map>

namespace lol {

/**
 * A command of the debugger console.
 *
 * The arguments are the ones the player typed, without the name of the
 * command itself.
 *
 * @return true when the command was handled
 */
using DebugCommand = std::function<bool(int argc, const char **argv)>;

/**
 * The debugger console.
 *
 * The game registers its commands in the constructor of its debugger and
 * prints its output through this class. The host runs a command when the
 * player asks for it.
 */
class Debugger {
public:
	virtual ~Debugger() = default;

	/**
	 * Register a command under a name.
	 *
	 * @param name    the name the player types
	 * @param command what the command does
	 */
	void registerCmd(const char *name, DebugCommand command);

	/**
	 * Print a line of output.
	 */
	void debugPrintf(const char *format, ...) __attribute__((format(printf, 2, 3)));

	/**
	 * Print a line of output.
	 */
	void debugPrintf(const String &text);

	/**
	 * Run a command by name, with the given arguments.
	 *
	 * @param name the name of the command
	 * @param argv the arguments, without the name
	 * @param argc how many arguments there are
	 * @return true when the command was known and handled
	 */
	bool execCommand(const char *name, int argc, const char **argv);

	/**
	 * True when the console is open.
	 */
	bool isEnabled() const { return _enabled; }

	/**
	 * Open or close the console.
	 */
	void setEnabled(bool enabled) { _enabled = enabled; }

	/**
	 * Ask the console to close.
	 */
	void detach() { _enabled = false; }

	/**
	 * The output of the console so far. The host prints it.
	 */
	const std::vector<String> &output() const { return _output; }

protected:
	/** The commands, by name. */
	std::map<String, DebugCommand> _commands;

	/** What the console has printed so far. */
	std::vector<String> _output;

	/** True while the console is open. */
	bool _enabled = false;
};

} // namespace lol

/**
 * Wrap a member function into a command.
 *
 * The game registers its commands with this macro, so the shape of the
 * command is the shape of the member function: it takes the argument
 * count and the arguments.
 */
#define WRAP_METHOD(cls, method) \
	std::bind(&cls::method, this, std::placeholders::_1, std::placeholders::_2)

#endif // LOLCORE_DEBUGGER_H
