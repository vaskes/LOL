/*
 * The save stream of the host, on its own.
 *
 * The game asks whether a save went through after the file was closed:
 * the answer must be the one the write remembered, and not the one of a
 * file that is not open any more.
 *
 * This test is not part of the game: it is the check of the fix.
 */
 */

// Build and run it (the tree of the game is the root):
//   g++ -std=c++17 -O1 -g -I . -I lolcore -I host/linux \
//       -o /tmp/save_stream_test host/linux/tests/save_stream_test.cpp \
//       $(ls build*/obj/host/linux/*.o build*/obj/lolcore/*/*.o \
//             build*/obj/lolcore/*/*/*.o | grep -v lol_main.o) -lm -lX11
//   /tmp/save_stream_test /tmp/the-place-of-the-saves

#include "host/linux/lol_host_linux.h"

#include "data/lol_settings.h"
#include "host/lol_host.h"

#include <csignal>
#include <cstdio>
#include <cstring>
#include <sys/resource.h>

int main(int argc, char **argv) {
	if (argc < 2) {
		printf("usage: save_stream_test DIR\n");
		return 2;
	}

	lol::LinuxHost host;
	setHost(&host);
	host.setSetting("path", argv[1]);

	lol::SaveFileManager *manager = lol::createLinuxSaveFileManager();
	if (!manager) {
		printf("FAIL: no save file manager\n");
		return 1;
	}

	int failures = 0;

	// 1) a save that goes through
	{
		lol::WriteStream *out = manager->openForSaving("ok.000");
		if (!out) {
			printf("FAIL: the file cannot be opened\n");
			return 1;
		}

		out->write("hello world", 11);
		out->finalize();
		const int error = out->err() ? 1 : 0;
		printf("case1: err=%d (want 0)\n", error);
		if (error)
			failures++;
		delete out;
	}

	// 2) a save that cannot be written: the size of the file is limited
	{
		struct rlimit limit;
		limit.rlim_cur = 4096;
		limit.rlim_max = 4096;
		setrlimit(RLIMIT_FSIZE, &limit);
		signal(SIGXFSZ, SIG_IGN);

		lol::WriteStream *out = manager->openForSaving("bad.000");
		if (!out) {
			printf("FAIL: the file cannot be opened\n");
			return 1;
		}

		char buffer[1024];
		memset(buffer, 'x', sizeof(buffer));
		for (int i = 0; i < 16; i++)
			out->write(buffer, sizeof(buffer));

		out->finalize();
		const int error = out->err() ? 1 : 0;
		printf("case2: err=%d (want 1)\n", error);
		if (!error)
			failures++;
		delete out;
	}

	printf("%s\n", failures ? "FAIL" : "PASS");
	return failures ? 1 : 0;
}
