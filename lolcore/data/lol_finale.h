/*
 * lolcore — the data of the finale of the game, out of the data of the port.
 *
 * The finale of the game (the cinematic of the end of the game) reads four
 * members of the original delivery: the two tables of the overlay of the
 * fade of a scene (BLEND.TAB and BLEND2.TAB), the text of the credits
 * (CREDITS.TXT) and the palette of the monsters of the credits
 * (MONSTERS.PAL).  The data of the port holds them, and the runtime serves
 * them out of it: the files of the original delivery are not read any more
 * (the wave W10.17).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_FINALE_H
#define LOLCORE_FINALE_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * The data of the finale of the game, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class Finale {
public:
	/** The index of the run. */
	static Finale &instance();

	/**
	 * Read the data of the finale of the port.
	 *
	 * @param root      the root of the assets of the game
	 * @param error     the reason of the failure, when there is one
	 * @return true when the data was read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the data of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * The table of the overlay of the name (e.g. "BLEND.TAB"), null when
	 * the index does not hold it.
	 */
	const std::vector<uint8_t> *overlay(const std::string &name) const;

	/**
	 * The text of the credits, null when the index does not hold it.
	 */
	const std::vector<uint8_t> *credits() const;

	/**
	 * The palette of the monsters of the credits, null when the index does
	 * not hold it.
	 */
	const std::vector<uint8_t> *monstersPalette() const;

	/** The number of the reads out of the data of the port. */
	uint32 portReads() const { return _portReads; }

	/** The number of the reads out of the file of 1994. */
	uint32 oldReads() const { return _oldReads; }

	/** A read out of the data of the port. */
	void countPortRead() { _portReads++; }

	/** A read out of the file of 1994. */
	void countOldRead() { _oldReads++; }

private:
	/** The tables of the overlay, by the name of the member. */
	std::map<std::string, std::vector<uint8_t> > _overlays;

	/** The text of the credits. */
	std::vector<uint8_t> _credits;

	/** The palette of the monsters of the credits. */
	std::vector<uint8_t> _monstersPalette;

	/** True when the data was read. */
	bool _loaded = false;

	/** The reads out of the data of the port and out of the file of 1994. */
	uint32 _portReads = 0;
	uint32 _oldReads = 0;
};

} // namespace lol

#endif // LOLCORE_FINALE_H
