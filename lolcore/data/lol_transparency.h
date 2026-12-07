/*
 * lolcore — the transparency of the levels, out of the data of the port.
 *
 * The tables of the transparency of a level (the table of the colours, 256
 * bytes, and the table of the shapes, 5120 bytes) are in the file
 * LEVELxx.TLC of the original game, and the runtime read that file.  The
 * data of the port holds the same tables, and the runtime copies them into
 * the tables of the engine: the file of the original game is not read any
 * more (the wave W19).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_TRANSPARENCY_H
#define LOLCORE_TRANSPARENCY_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * The transparency of the levels, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class Transparency {
public:
	/** The index of the run. */
	static Transparency &instance();

	/**
	 * Read the transparency of the port.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the transparency was read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the transparency of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * True when the index holds the member (e.g. "LEVEL01.TLC").
	 *
	 * When it does not, the runtime reads the file of the original game, as
	 * it did in 1994.
	 */
	bool has(const std::string &member) const;

	/**
	 * The tables of the member: the table of the colours and the table of
	 * the shapes, one after the other.
	 *
	 * Null when the index does not hold the member.
	 */
	const std::vector<uint8> *tables(const std::string &member) const;

	/** The number of the members of the index. */
	size_t members() const { return _tables.size(); }

private:
	/** The tables of the members, by the name of the member. */
	std::map<std::string, std::vector<uint8> > _tables;

	/** True when the transparency was read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_TRANSPARENCY_H
