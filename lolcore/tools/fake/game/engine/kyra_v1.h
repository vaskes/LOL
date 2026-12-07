/*
 * game/engine/kyra_v1.h - the engine of the game, for the oracle of the
 * scripts.
 *
 * The oracle of the scripts (lolcore/tools/check_emc_trace.cpp) runs the
 * interpreter of the port without the game: the interpreter asks the engine
 * only four things - the game it runs, its flags, whether it is quitting
 * and the resource that holds the files of the game.  This header is the
 * answer of the engine to those four questions.
 *
 * The header shadows the header of the engine for the oracle only: the
 * build of the game never sees it.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_TOOLS_FAKE_KYRA_V1_H
#define LOLCORE_TOOLS_FAKE_KYRA_V1_H

#include "game/resource/resource.h"

#include "host/lol_host.h"
#include "platform/lol_types.h"

namespace Kyra {

/** The debug channels of the game code (the values of the engine). */
enum DebugLevels {
	kDebugLevelScriptFuncs = 1,
	kDebugLevelScript,
	kDebugLevelSprites,
	kDebugLevelScreen,
	kDebugLevelSound,
	kDebugLevelAnimator,
	kDebugLevelMain,
	kDebugLevelGUI,
	kDebugLevelSequence,
	kDebugLevelMovie,
	kDebugLevelTimer,
};

/**
 * The engine of the game, reduced to what the interpreter of the scripts
 * asks it.
 */
class KyraEngine_v1 {
public:
	KyraEngine_v1() {}

	const lol::GameFlags &gameFlags() const { return _flags; }
	Resource *resource() { return _res; }
	uint8 game() const { return _flags.gameID; }
	bool shouldQuit() const { return false; }

	/** The resource that holds the files of the game. */
	void setResource(Resource *res) { _res = res; }

private:
	lol::GameFlags _flags;
	Resource *_res = nullptr;
};

} // namespace Kyra

#endif
