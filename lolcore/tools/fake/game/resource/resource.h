/*
 * game/resource/resource.h - the resource of the game, for the oracle of the
 * scripts.
 *
 * The interpreter of the scripts opens the scripts of the game through the
 * resource of the engine.  The oracle of the scripts (the tool
 * lolcore/tools/check_emc_trace.cpp) serves the files of its own directory.
 *
 * The header shadows the header of the resource for the oracle only: the
 * build of the game never sees it.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_TOOLS_FAKE_RESOURCE_H
#define LOLCORE_TOOLS_FAKE_RESOURCE_H

#include "platform/lol_stream.h"
#include "platform/lol_util.h"

namespace Kyra {

/**
 * The resource of the game, reduced to what the interpreter of the scripts
 * asks it.
 */
class Resource {
public:
	Resource() {}
	virtual ~Resource() {}

	/** The stream of a file of the game, or null when there is no file. */
	virtual lol::ReadStream *createReadStream(const lol::Path &file) { return nullptr; }
};

} // namespace Kyra

#endif
