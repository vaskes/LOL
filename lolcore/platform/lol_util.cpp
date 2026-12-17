/*
 * lolcore — our own utilities.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "platform/lol_util.h"

#include <cstdarg>
#include <cstdio>
#include <cstdlib>

namespace lol {

namespace {
LogSink g_logSink = nullptr;

// The debug channels of the engine print a line on every call of a script
// function: thousands of lines a minute in the field, and the terminal
// crawled under them (the operator's run of 17.12: the game lagged and then
// stopped answering, the music went on).  The lines go out only when the
// player asks for them with the environment; the sink of the log (the
// journal of --dump-progress) gets every line either way.
bool debugPrints() {
	static int state = -1;
	if (state < 0) {
		const char *e = std::getenv("LOL_DEBUG");
		state = (e && *e && *e != '0') ? 1 : 0;
	}
	return state == 1;
}

void debugTo(const char *fmt, va_list va) {
	char line[2048];
	vsnprintf(line, sizeof(line), fmt, va);
	if (debugPrints()) {
		fputs(line, stdout);
		fputs("\n", stdout);
		fflush(stdout);
	}
	if (g_logSink)
		g_logSink(line);
}
}

static void logTo(FILE *out, const char *prefix, const char *fmt, va_list va) {
	char line[2048];
	vsnprintf(line, sizeof(line), fmt, va);
	fputs(prefix, out);
	fputs(line, out);
	fputs("\n", out);
	fflush(out);
	if (g_logSink)
		g_logSink(line);
}

void setLogSink(LogSink sink) {
	g_logSink = sink;
}

void logInfo(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	logTo(stdout, "", fmt, va);
	va_end(va);
}

void debugC(int level, uint32_t channel, const char *fmt, ...) {
	// The debug channels exist so that the game code can say what it is
	// doing. The level and the channel say how loud the message is; the
	// message itself is what the log shows.
	(void)level;
	(void)channel;

	va_list va;
	va_start(va, fmt);
	debugTo(fmt, va);
	va_end(va);
}

void debug(int level, const char *fmt, ...) {
	(void)level;

	va_list va;
	va_start(va, fmt);
	debugTo(fmt, va);
	va_end(va);
}

void logWarning(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	logTo(stdout, "WARNING: ", fmt, va);
	va_end(va);
}

void logError(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	logTo(stderr, "ERROR: ", fmt, va);
	va_end(va);
}

const char *version() {
	return "1.0.0";
}

String tag2str(uint32 tag) {
	char buffer[5];

	for (int i = 0; i < 4; ++i) {
		const char c = (char)((tag >> ((3 - i) * 8)) & 0xFF);
		buffer[i] = (c >= 32 && c < 127) ? c : '?';
	}
	buffer[4] = '\0';

	return String(buffer);
}

void warning(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	logTo(stdout, "WARNING: ", fmt, va);
	va_end(va);
}

void error(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	logTo(stderr, "ERROR: ", fmt, va);
	va_end(va);
}

} // namespace lol
