/*
 * lolcore — the maps of the levels, out of the data of the port.
 *
 * The map of a level (the table of the shifts, the table of the colours, the
 * palette and the blocks of the map of the .VCN, the values of the map of
 * the .VMP) is in the files .VCN and .VMP of the original game, and the
 * runtime read those files as bitmaps.  The data of the port holds the
 * decoded picture of those bitmaps, and the runtime puts it into the page
 * of the screen the way the file of 1994 did: the file of the original game
 * is not read any more (the wave W18).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_MAPS_H
#define LOLCORE_MAPS_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * The maps of the levels, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class Maps {
public:
	/** The index of the run. */
	static Maps &instance();

	/**
	 * Read the maps of the port.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the maps were read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the maps of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * True when the index holds the member (e.g. "KEEP.VCN").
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
	const std::vector<uint8> *maps(const std::string &member) const;

	/** The number of the members of the index. */
	size_t members() const { return _maps.size(); }

private:
	/** The data of the members, by the name of the member. */
	std::map<std::string, std::vector<uint8> > _maps;

	/** True when the maps were read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_MAPS_H
