/*
 * lolcore — the Windows entry point.
 *
 * The same command line the Linux port took, so the frame can be
 * compared against it byte for byte:
 *
 *   lolcore --path=DIR [--lang=en|fr|de] [--quit-frames=N]
 *            [--quit-iterations=N] [--key=CODE]
 *            [--screenshot=PATH] [--screenshot-iteration=N]
 *            [--virtual-clock] [--interactive]
 *            [--window=WxH] [--trace-input] [--dump-palette=PATH]
 *            [--dump-audio=PATH] [--outro=N]
 *            [--input=FILE] [--dump-progress=FILE]
 *            [--scripts=DIR] [--script-runtime=lua|emc] [--saves=DIR]
 *
 * The scripts of the game run in Lua: that is the path of the game.  The
 * path of the EMC (--script-runtime=emc) is the oracle of the gates of the
 * port and nothing else: the game never falls back to it.
 *
 * With --virtual-clock the host counts the time of the game in the ticks
 * of the game instead of on the wall clock, and the frame of a run does
 * not depend on how fast the machine is.
 *
 * With --interactive the game gets a window on Win32 (320x200 by default,
 * --window gives another size) and the mouse and the keyboard of that
 * window become the input of the game, the way the X11 host of Linux
 * does it. Without the flag there is no window at all and the frame of
 * the run is the same as it always was.
 *
 * With --saves=DIR the save files of the game live in DIR instead of the
 * "saves" directory of the path of the game.  The gates of the port need
 * a game without the save files of the player.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "host/lol_host.h"
#include "lol_host_windows.h"

#include "data/lol_decomposed_archive.h"
#include "data/lol_search.h"
#include "game/engine/lol.h"
#include "game/script/script_lua.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

#ifndef LOLCORE_VERSION
#define LOLCORE_VERSION "0.0.0"
#endif

using namespace lol;

int main(int argc, char *argv[]) {
	std::string root;
	std::string lang = "en";
	std::string screenshot;
	std::string paletteDump;
	std::string inputScript;
	std::string progressDump;
	std::string scriptsDir;
	std::string scriptRuntime;
	std::string savesDir;
	uint32_t frameLimit = 0;
	uint32_t iterationLimit = 0;
	uint32_t saveRoundtripIteration = 0;
	uint32_t screenshotIteration = 0;
	int outroCharacter = -1;
	bool virtualClock = false;
	bool noPack = false;
	bool noWide = false;
	bool interactive = false;
	bool traceInput = false;
	bool verifyText = false;
	std::string dumpAudio;
	int windowWidth = 320;
	int windowHeight = 200;
	std::string contentScale;
	std::vector<uint16_t> keys;

	for (int i = 1; i < argc; ++i) {
		if (!strcmp(argv[i], "--version")) {
			printf("lolcore %s\n", LOLCORE_VERSION);
			return 0;
		}
		else if (!strncmp(argv[i], "--path=", 7))
			root = argv[i] + 7;
		else if (!strncmp(argv[i], "--lang=", 7))
			lang = argv[i] + 7;
		else if (!strncmp(argv[i], "--quit-frames=", 14))
			frameLimit = (uint32_t)strtoul(argv[i] + 14, nullptr, 10);
		else if (!strncmp(argv[i], "--quit-iterations=", 18))
			iterationLimit = (uint32_t)strtoul(argv[i] + 18, nullptr, 10);
		else if (!strncmp(argv[i], "--save-roundtrip=", 17))
			saveRoundtripIteration = (uint32_t)strtoul(argv[i] + 17, nullptr, 10);
		else if (!strncmp(argv[i], "--screenshot-iteration=", 23))
			screenshotIteration = (uint32_t)strtoul(argv[i] + 23, nullptr, 10);
		else if (!strncmp(argv[i], "--outro=", 8))
			outroCharacter = (int)strtoul(argv[i] + 8, nullptr, 10);
		else if (!strncmp(argv[i], "--key=", 6))
			keys.push_back((uint16_t)strtoul(argv[i] + 6, nullptr, 10));
		else if (!strncmp(argv[i], "--screenshot=", 13))
			screenshot = argv[i] + 13;
		else if (!strncmp(argv[i], "--dump-palette=", 15))
			paletteDump = argv[i] + 15;
		else if (!strncmp(argv[i], "--input=", 8))
			inputScript = argv[i] + 8;
		else if (!strncmp(argv[i], "--dump-progress=", 16))
			progressDump = argv[i] + 16;
		else if (!strncmp(argv[i], "--scripts=", 10))
			scriptsDir = argv[i] + 10;
		else if (!strncmp(argv[i], "--script-runtime=", 17))
			scriptRuntime = argv[i] + 17;
		else if (!strncmp(argv[i], "--saves=", 8))
			savesDir = argv[i] + 8;
		else if (!strncmp(argv[i], "--content-scale=", 16))
			contentScale = argv[i] + 16;
		else if (!strcmp(argv[i], "--virtual-clock"))
			virtualClock = true;
		else if (!strcmp(argv[i], "--interactive"))
			interactive = true;
		else if (!strcmp(argv[i], "--no-pack"))
			noPack = true;
		else if (!strcmp(argv[i], "--no-wide"))
			noWide = true;
		else if (!strncmp(argv[i], "--dump-audio=", 13))
			dumpAudio = argv[i] + 13;
		else if (!strcmp(argv[i], "--trace-input"))
			traceInput = true;
		else if (!strcmp(argv[i], "--verify-text"))
			verifyText = true;
		else if (!strncmp(argv[i], "--window=", 9)) {
			const char *size = argv[i] + 9;
			int w = 0, h = 0;
			if (sscanf(size, "%dx%d", &w, &h) != 2 || w <= 0 || h <= 0) {
				printf("lolcore: --window wants a size like 640x400\n");
				return 2;
			}
			windowWidth = w;
			windowHeight = h;
		} else {
			printf("usage: lolcore --path=DIR [--lang=en|fr|de] [--quit-frames=N] "
			       "[--quit-iterations=N] [--key=CODE] [--screenshot=PATH] "
			       "[--no-pack] [--no-wide] [--content-scale=1|4] "
			       "[--screenshot-iteration=N] [--virtual-clock] [--interactive] "
			       "[--window=WxH] [--trace-input] [--verify-text] "
			       "[--dump-palette=PATH] [--outro=N] "
			       "[--input=FILE] [--dump-progress=FILE] "
			       "[--scripts=DIR] [--script-runtime=lua|emc] [--saves=DIR]\n"
			       "[--save-roundtrip=N: the round trip of the savegame after N iterations of the field]\n"
			       "[--version: print the version of lolcore and exit]\n");
			return 2;
		}
	}

	if (root.empty()) {
		printf("lolcore: --path is required (the asset root)\n");
		return 2;
	}

	WindowsHost host;
	setHost(&host);
	// The settings of the game: where its assets are and in which
	// language it plays.
	// The settings of the command line belong to the run: they are not
	// the settings of the player and they are not written out.
	host.setRuntimeSetting("path", root);
	// The pack of the PNGs is the default of the port: the graphics of the
	// game are read out of it.  The run can switch it off (the gates that
	// compare the two paths need the graphics of 1994).
	if (noPack)
		host.setRuntimeSetting("pack", "off");
	// The field of the game: the wide field (the frame of 416x234 cells,
	// 16:9) is the field of the port.  The run can ask for the field of 1994
	// (the gates of the waves compare the pictures of the old geometry).
	if (noWide)
		host.setRuntimeSetting("wide", "off");
	if (!savesDir.empty())
		host.setRuntimeSetting("saves", savesDir);
	// The scale of the content of the screen: the run asks for the scale of
	// 1 (the game of 1994) or for the scale of 4 (the pictures of the pack
	// of the factor 4).  The scale is a setting of the run: the game does
	// not change it while it runs.
	if (!contentScale.empty())
		host.setRuntimeSetting("content-scale", contentScale);
	// The check of the wave W14: the text of the port against the text of
	// 1994.  The check reads the file of 1994 as well, so it is a run of
	// its own.
	if (verifyText)
		host.setRuntimeSetting("verify-text", "on");
	host.setSetting("language", lang);
	host.setFrameLimit(frameLimit);
	// A second way to end a run: by the iterations of the engine.
	host.setIterationLimit(iterationLimit);
	// The instrument of the wave W29: the round trip of the savegame at
	// this iteration of the run (0: never).
	host.setSaveRoundtripIteration(saveRoundtripIteration);
	if (!screenshot.empty())
		host.setScreenshotPath(screenshot);
	// The key picture of a playthrough is taken by the iteration: while
	// the game waits for the player the counter of the frames stands still.
	if (screenshotIteration != 0)
		host.setScreenshotAtIteration(screenshotIteration);
	if (!paletteDump.empty())
		host.setPaletteDumpPath(paletteDump);
	// The clock of the ticks of the game: the frame of a run does not
	// depend on how fast the machine happens to be.
	host.setVirtualClock(virtualClock);
	// The trace of the input: every event that reaches the game is
	// written to the error output.
	host.setTraceInput(traceInput);
	if (!dumpAudio.empty())
		host.setAudioDumpPath(dumpAudio);
	// The recorded input: the playthrough of the game.
	if (!inputScript.empty()) {
		std::string error;
		if (!host.setInputScript(inputScript, error)) {
			printf("lolcore: cannot read the script '%s': %s\n", inputScript.c_str(), error.c_str());
			return 2;
		}
	}

	if (!progressDump.empty())
		host.setProgressDumpPath(progressDump);

	// The window of the game. Without --interactive there is none, and
	// the host stays exactly the headless host it was.
	if (interactive) {
		std::string error;
		if (!host.openWindow(windowWidth, windowHeight, "Lands of Lore", error)) {
			printf("lolcore: cannot open the window: %s\n", error.c_str());
			return 2;
		}
	}

	// The key events are queued before the game starts, the same way the
	// previous wave's port did it.
	for (uint16_t kc : keys) {
		Event evt;
		evt.type = kEventKeyUp;
		evt.kbd.keycode = (KeyCode)kc;
		host.pushEvent(evt);
	}

	// The asset layer: the containers of the decomposed tree.
	setupDecomposedContainers(Path(root));

	// The engine data of the game lives next to the port, not in the
	// game tree: the file that holds the strings and the shapes of the
	// game is in the data directory of the port.
	Path engineData = Path(root).join(Path("port")).join(Path("data"));
	if (!lol::hostPathIsDirectory(engineData))
		engineData = Path(root).join(Path("data"));

	if (lol::hostPathIsDirectory(engineData))
		lol::SearchManager::instance().addDirectory(engineData, 5);

	Kyra::GameFlags flags;
	flags.gameID = lol::kGameLol;
	flags.lang = (lang == "fr") ? kLanguageFrench
              : (lang == "de") ? kLanguageGerman
              : kLanguageEnglish;
	flags.platform = lol::kPlatformDos;
	// The CD edition, the one the tree holds.
	flags.isTalkie = true;

	// The runtime of the scripts of the game in Lua: the engine runs the
	// scripts of the game through it, and that is the path of the game.
	// The interpreter of the EMC (the code of 1994) is off for the game:
	// the port never falls back to it, and a script of the game without a
	// translation stops the game with an error.  The path of the EMC is
	// left for the gates of the port only: they need it as their oracle.
	Kyra::ScriptRuntime runtime;

	Kyra::LoLEngine engine(&host, flags);

	// The instrument of the wave W10.16: the finale of the game.  The run
	// plays the cinematic of the end of the game instead of the prologue,
	// because no playthrough of the game reaches the finale.
	engine.setOutroCharacter(outroCharacter);

	if (!scriptRuntime.empty() && scriptRuntime != "lua" && scriptRuntime != "emc") {
		printf("lolcore: --script-runtime wants lua or emc\n");
		return 2;
	}

	if (scriptRuntime == "emc") {
		// the oracle of the gates of the port: the code of 1994 runs the
		// scripts of the game
		printf("lolcore: the scripts of the game run in the EMC of 1994\n");
	} else {
		Path dir;
		if (!scriptsDir.empty()) {
			dir = Path(scriptsDir);
		} else {
			const Path portScripts = Path(root).join(Path("port")).join(Path("data")).join(Path("scripts"));
			const Path treeScripts = Path(root).join(Path("docs")).join(Path("port")).join(Path("scripts"));
			dir = lol::hostPathIsDirectory(portScripts) ? portScripts : treeScripts;
		}
		runtime.setEngine(&engine);
		if (!runtime.open(dir.str().str())) {
			printf("lolcore: cannot open the translations of the scripts: %s\n", dir.c_str());
			return 2;
		}
		engine.setScriptRuntime(&runtime);
		printf("lolcore: the scripts of the game run in Lua\n");
	}

	const lol::Error result = engine.run();

	// A script of the game failed: the game stopped, and the reason of the
	// stop is the failure of the script.
	if (engine.scriptFailed()) {
		printf("lolcore: the script of the game failed: %s\n", engine.scriptFailure().c_str());
		return 3;
	}

	// The tree of the port is not whole: a member of the game is not there,
	// and the game stopped because of it.
	if (engine.fatalError()) {
		printf("lolcore: the tree of the port is not whole: %s\n", engine.fatalErrorReason().c_str());
		return 4;
	}

	// The screen dumps itself as soon as the frame limit is reached: the
	// engine fades the screen out while it shuts down, so a dump after
	// the engine returned would only ever show a black screen.
	if (!screenshot.empty() && host.framesPresented() < frameLimit)
		host.writeScreenshot(screenshot);

	// The palette of the host, when the run ended before the frame limit.
	if (!paletteDump.empty())
		host.writePaletteDump(paletteDump);

	// The journal of the playthrough.
	if (!progressDump.empty())
		host.progress().writeJournal(progressDump);

	if (!result.isOk())
		printf("engine exited: %s\n", result.getDesc().c_str());

	return result.isOk() ? 0 : 1;
}