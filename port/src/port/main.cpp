/*
 * port shim: standalone port main() for the Lands of Lore port.
 *
 * Replaces the ScummVM base/main.cpp bootstrap: constructs the port's own
 * OSystem (headless screen + null mixer + manifest-backed filesystem),
 * applies CLI settings, and runs the LoLEngine directly.
 *
 * CLI:
 *   --path=DIR        extracted asset root (repo root containing extracted/)
 *   --lang=en|fr|de   game language
 *   --quit-frames=N   auto-quit after N presented frames
 *   --key=CODE        push a key event (decimal keycode), repeatable
 *   --screenshot=PATH BMP framebuffer dump after the engine exits
 *   --virtual-clock run the clock of the game on its ticks, not on the wall clock
 *   --check-index     verify the container index against the tree and exit
 *   --lookup=LAYER/CONTAINER/MEMBER
 *                     print the file of one member and exit
 *   --check-archive=LAYER/CONTAINER
 *                     open a container of the index, read three of its
 *                     members and exit
 *   --dump-member=LAYER/CONTAINER/MEMBER
 *                     write the bytes of one member to stdout and exit
 */

#define FORBIDDEN_SYMBOL_ALLOW_ALL

#include <cstdio>
#include <cstring>

#include "common/archive.h"
#include "common/array.h"
#include "common/config-manager.h"
#include "common/language.h"
#include "common/path.h"
#include "common/stream.h"
#include "common/tokenizer.h"
#include "common/translation.h"

#include "base/plugins.h"

#include "port/container_index.h"
#include "port/decomposed_archive.h"
#include "port/engine_data.h"
#include "port/system.h"
#include "port/sound.h"

#include "engines/kyra/engine/lol.h"

static Common::Language langFromCode(const char *code) {
	if (!strcmp(code, "fr"))
		return Common::FR_FRA;
	if (!strcmp(code, "de"))
		return Common::DE_DEU;
	return Common::EN_ANY;
}

int main(int argc, char *argv[]) {
	Common::Path root;
	const char *lang = "en";
	uint32 frameLimit = 0;
	bool virtualClock = false;
#ifdef _WIN32
	// The default dump of the Windows oracle lands next to the run, not in
	// the build directory of the Linux checkout.
	Common::Path screenshot("last_screen.bmp");
#else
	Common::Path screenshot("/workspace/lol/port/build/last_screen.bmp");
#endif
	Common::Array<uint16> keys;
	bool checkIndex = false;
	Common::String lookup;
	Common::String checkArchive;
	Common::String dumpMember;
	bool listContainers = false;

	for (int i = 1; i < argc; ++i) {
		if (!strncmp(argv[i], "--path=", 7))
			root = Common::Path(argv[i] + 7);
		else if (!strncmp(argv[i], "--lang=", 7))
			lang = argv[i] + 7;
		else if (!strncmp(argv[i], "--quit-frames=", 14))
			frameLimit = (uint32)strtoul(argv[i] + 14, nullptr, 10);
		else if (!strncmp(argv[i], "--key=", 6))
			keys.push_back((uint16)strtoul(argv[i] + 6, nullptr, 10));
		else if (!strncmp(argv[i], "--screenshot=", 13))
			screenshot = Common::Path(argv[i] + 13);
		else if (!strcmp(argv[i], "--virtual-clock"))
			virtualClock = true;
		else if (!strcmp(argv[i], "--check-index"))
			checkIndex = true;
		else if (!strncmp(argv[i], "--lookup=", 9))
			lookup = argv[i] + 9;
		else if (!strncmp(argv[i], "--check-archive=", 16))
			checkArchive = argv[i] + 16;
		else if (!strncmp(argv[i], "--dump-member=", 14))
			dumpMember = argv[i] + 14;
		else if (!strcmp(argv[i], "--list-containers"))
			listContainers = true;
		else {
			printf("usage: lolport --path=DIR [--lang=en|fr|de] [--quit-frames=N] [--key=CODE] [--screenshot=PATH] [--virtual-clock] [--check-index] [--lookup=LAYER/CONTAINER/MEMBER] [--check-archive=LAYER/CONTAINER] [--dump-member=LAYER/CONTAINER/MEMBER] [--list-containers]\n");
			return 2;
		}
	}

	if (root.empty()) {
		printf("lolport: --path is required (extracted asset root)\n");
		return 2;
	}

	// Verify the container index against the tree and exit. This is the check
	// of wave 2D step 1.0: every member of every container must be present.
	if (checkIndex) {
		PortContainerIndex index(root);
		Common::String report;
		const bool ok = index.verify(report);
		printf("lolport: container index: %s\n", report.c_str());
		return ok ? 0 : 1;
	}

	// Look a member up in the index: --lookup=LAYER/CONTAINER/MEMBER.
	// The lookup key is (layer, container, member), never the bare member
	// name: "LORESFX.ADL" exists in data/general.pak and in
	// data/eng/general.pak with different bytes.
	if (!lookup.empty()) {
		Common::Array<Common::String> parts;
		Common::StringTokenizer tokenizer(lookup, "/");
		while (!tokenizer.empty())
			parts.push_back(tokenizer.nextToken());

		if (parts.size() != 3) {
			printf("lolport: --lookup wants LAYER/CONTAINER/MEMBER\n");
			return 2;
		}

		PortContainerIndex index(root);
		const Common::Path path = index.findMember(parts[0], parts[1], parts[2]);
		if (path.empty()) {
			printf("lolport: not found: %s\n", lookup.c_str());
			return 1;
		}
		printf("lolport: %s -> %s\n", lookup.c_str(), path.toString().c_str());
		return 0;
	}

	// The namespace of the virtual containers: the names the engine uses to
	// address them. One line per container:
	//   NAME|LAYER|CONTAINER|MEMBERS
	// The common layer is addressed by the bare container name, a language
	// layer by the language directory in front of it.
	if (listContainers) {
		PortContainerIndex index(root);
		DecomposedContainerArchive containers(&index);

		for (unsigned i = 0; i < containers.containerCount(); ++i) {
			DecomposedArchive archive(&index, containers.layer(i), containers.container(i));
			Common::ArchiveMemberList members;
			const int count = archive.listMembers(members);
			printf("%s|%s|%s|%d\n", containers.containerName(i).c_str(),
			       containers.layer(i).c_str(), containers.container(i).c_str(), count);
		}

		return 0;
	}

	// The check of wave 2D step 2.0: open a container of the index and read
	// its members. The members are the separate files below extracted/, no
	// container file is opened and nothing is assembled.
	if (!checkArchive.empty() || !dumpMember.empty()) {
		const bool dump = !dumpMember.empty();
		Common::Array<Common::String> parts;
		Common::StringTokenizer tokenizer(dump ? dumpMember : checkArchive, "/");
		while (!tokenizer.empty())
			parts.push_back(tokenizer.nextToken());

		if (parts.size() != (dump ? 3 : 2)) {
			fprintf(stderr, "lolport: wants LAYER/CONTAINER%s\n", dump ? "/MEMBER" : "");
			return 2;
		}

		PortContainerIndex index(root);
		DecomposedArchive archive(&index, parts[0], parts[1]);

		if (dump) {
			Common::SeekableReadStream *stream = archive.createReadStreamForMember(Common::Path(parts[2]));
			if (!stream) {
				fprintf(stderr, "lolport: no such member: %s/%s/%s\n",
				        parts[0].c_str(), parts[1].c_str(), parts[2].c_str());
				return 1;
			}

			// Only the bytes of the member go to stdout: the caller hashes
			// them and compares the digest with the manifest.
			byte buffer[65536];
			uint32 remaining = stream->size();
			while (remaining > 0) {
				const uint32 chunk = remaining < sizeof(buffer) ? remaining : (uint32)sizeof(buffer);
				stream->read(buffer, chunk);
				fwrite(buffer, 1, chunk, stdout);
				remaining -= chunk;
			}
			delete stream;
			fflush(stdout);
			return 0;
		}

		Common::ArchiveMemberList members;
		const int count = archive.listMembers(members);
		printf("container: %s/%s\n", parts[0].c_str(), parts[1].c_str());
		printf("members: %d\n", count);

		Common::Array<Common::String> names;
		for (Common::ArchiveMemberList::const_iterator it = members.begin(); it != members.end(); ++it)
			names.push_back((*it)->getPathInArchive().toString());

		// Read the first, the middle and the last member of the container.
		const int picks[3] = {0, count / 2, count - 1};
		for (int i = 0; i < 3; ++i) {
			if (count <= 0)
				break;

			const int pick = picks[i];
			Common::SeekableReadStream *stream = archive.createReadStreamForMember(Common::Path(names[pick]));
			if (!stream) {
				fprintf(stderr, "lolport: cannot read member: %s\n", names[pick].c_str());
				return 1;
			}

			printf("member: %s %u\n", names[pick].c_str(), (unsigned)stream->size());
			delete stream;
		}

		return 0;
	}

	PortEventSource events;
	events.setFrameLimit(frameLimit);
	// The clock of the ticks of the game: the frame of a run does not
	// depend on how fast the machine happens to be.
	events.setVirtualClock(virtualClock);

	PortMixerManager mixer;

	// Upstream base/main.cpp loads the static plugin set (music drivers among
	// them) before the engine starts. Without it MusicMan.getPlugins() is
	// empty and MidiDriver::detectDevice() aborts the run.
	PluginManager::instance().init();
	PluginManager::instance().loadAllPlugins();

	PortOSystem sys(&events, &mixer);
	g_system = &sys;
	sys.initBackend();
	sys.screen()->setScreenshotPath(screenshot);

	for (uint16 kc : keys)
		events.pushKey(kc);

	// The virtual containers of the decomposed tree: the engine asks for a
	// container by name ("GENERAL.PAK", "ENG/GENERAL.PAK") and gets the
	// members of that container as the separate files below extracted/.
	// This replaces the old basename-only archive, which could not tell the
	// common layer from the language layer.
	portSetupDecomposedContainers(root);

	// Engine data (KYRA.DAT) and GUI themes (translations.dat, gui-icons.dat)
	// live next to the port, not in the game directory. Upstream registers the
	// equivalent directories with the search manager - see base/main.cpp:280-291
	// and the "extrapath"/"themepath" defaults in base/commandLine.cpp:2370.
	portSetupEngineData(portFindRoot(root));

	ConfMan.createDomain("Application");
	ConfMan.setActiveDomain("Application");
	// Kyra Resource ctor scans ConfMan 'path' (subdirectory matching).
	ConfMan.setPath("path", root);
	// Headless port: quit requests quit directly, no confirm dialog.
	ConfMan.setBool("confirm_exit", false);
	ConfMan.set("language", Common::getLanguageCode(langFromCode(lang)));
	Common::MainTranslationManager::instance().setLanguage(langFromCode(lang));
	// The theme directory is registered so that translations.dat and
	// gui-icons.dat are found, but the port's theme engine is the era form
	// that has no SVG/scalable chain, so it cannot parse the modern
	// "scummremastered" theme. Upstream falls back to the built-in theme
	// when a theme fails to load (gui/gui-manager.cpp:93-99); ask for it
	// directly instead of parsing a theme that is known to fail.
	ConfMan.set("gui_theme", "builtin");
	// The music device of the headless oracle is the AdLib emulator on
	// EVERY platform, so the frame of a run does not depend on the host.
	// Without this the Windows build selects the winmm MIDI device: it is
	// the only MT_GM device of its plugin set (backends/midi/windows.cpp,
	// kept in the source set for the plugin table and the WINMM import),
	// MidiDriver::detectDevice(MDT_..._PREFER_GM) returns it, the engine
	// takes the SoundMidiPC path and waits for the title track in
	// SoundMidiPC::init() (engines/kyra/sound/sound_pc_midi.cpp: the
	// "while (isPlaying() && !shouldQuit())" loop presents a frame per
	// iteration): the whole --quit-frames budget is spent there, before
	// the prologue, and the intro is skipped (C020). On Linux no MT_GM
	// device exists, the detection falls back to the AdLib emulator and
	// the wait never runs - the two platforms diverged here. With the
	// device named, both resolve the same AdLib device (SoundPC_v1) and
	// the frames are the frames of the Linux oracle.
	ConfMan.set("music_driver", "adlib");

	Kyra::GameFlags flags = {};
	flags.gameID = Kyra::GI_LOL;
	flags.lang = langFromCode(lang);
	flags.platform = Common::kPlatformDOS;
	// Upstream detection table (LOL_CD_FLAGS): isTalkie for the CD edition,
	// everything else off. The struct is a bitfield aggregate, so it must be
	// zero-initialized - garbage here makes setResolution() pick the
	// hi-color path and abort the engine with "Unsupported color mode".
	flags.isTalkie = true;
	flags.isDemo = false;
	flags.useAltShapeHeader = false;
	flags.isOldFloppy = false;
	flags.useHiRes = false;
	flags.use16ColorMode = false;
	flags.useHiColorMode = false;
	flags.useDigSound = false;
	flags.useInstallerPackage = false;

	Kyra::LoLEngine engine(&sys, flags);
	Common::Error result = engine.runGame();

	// The screen dumps itself as soon as the frame limit is reached: the
	// engine fades the screen out while it shuts down, so a dump after the
	// engine returned would only ever show a black screen.
	if (!sys.screen()->screenshotTaken())
		sys.screen()->dumpBmp(screenshot.toString().c_str());

	if (result.getCode() != Common::kNoError)
		printf("engine exited: %s\n", result.getDesc().c_str());

	return result.getCode() == Common::kNoError ? 0 : 1;
}
