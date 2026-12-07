/*
 * lolcore — our own utilities.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "platform/lol_util.h"

#include <cstdarg>
#include <cstdio>

namespace lol {

namespace {
LogSink g_logSink = nullptr;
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
	logTo(stdout, "", fmt, va);
	va_end(va);
}

void debug(int level, const char *fmt, ...) {
	(void)level;

	va_list va;
	va_start(va, fmt);
	logTo(stdout, "", fmt, va);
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
