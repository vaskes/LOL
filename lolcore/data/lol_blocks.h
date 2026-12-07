/*
 * lolcore — the blocks of the levels, out of the data of the port.
 *
 * The properties of the blocks of a level (the four walls of every block)
 * are in the file LEVELxx.CMZ of the original game, and the runtime read
 * that file as a bitmap.  The data of the port holds the same bytes, the
 * decoded picture of the bitmap, and the runtime puts them into the page of
 * the screen the way the file of 1994 did: the file of the original game is
 * not read any more (the wave W16).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_BLOCKS_H
#define LOLCORE_BLOCKS_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * The blocks of the levels, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class Blocks {
public:
	/** The index of the run. */
	static Blocks &instance();

	/**
	 * Read the blocks of the port.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the blocks were read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the blocks of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * True when the index holds the member (e.g. "LEVEL1.CMZ").
	 *
	 * When it does not, the runtime reads the file of the original game, as
	 * it did in 1994.
	 */
	bool has(const std::string &member) const;

	/**
	 * The data of the member: the decoded picture of the bitmap of 1994.
	 *
	 * Null when the index does not hold the member.
	 */
	const std::vector<uint8> *blocks(const std::string &member) const;

	/** The number of the members of the index. */
	size_t members() const { return _blocks.size(); }

private:
	/** The data of the members, by the name of the member. */
	std::map<std::string, std::vector<uint8> > _blocks;

	/** True when the blocks were read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_BLOCKS_H
