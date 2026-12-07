/*
 * lolcore — the decorations of the levels, out of the data of the port.
 *
 * The data of the decorations of a level (the numbers of the ten shapes of
 * every decoration, the ten flags of the scale, the ten positions of the
 * shapes on the x and on the y, the number of the next decoration of the
 * chain and the flags of the decoration) is in the file .DAT of the
 * original game, and the runtime read that file.  The data of the port
 * holds the same records, and the runtime puts them into the table of the
 * engine: the file of the original game is not read any more (the wave
 * W20).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_DECORATIONS_H
#define LOLCORE_DECORATIONS_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/** The number of the shapes of a decoration. */
const int kDecorationShapes = 10;

/** One decoration of a level: the record of the file .DAT of 1994. */
struct Decoration {
	uint16 shape[kDecorationShapes];  /** the numbers of the shapes */
	uint8 scale[kDecorationShapes];   /** the flags of the scale */
	int16 x[kDecorationShapes];       /** the positions of the shapes on the x */
	int16 y[kDecorationShapes];       /** the positions of the shapes on the y */
	int next;                         /** the next decoration of the chain */
	int flags;                        /** the flags of the decoration */
};

/**
 * The decorations of the levels, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class Decorations {
public:
	/** The index of the run. */
	static Decorations &instance();

	/**
	 * Read the decorations of the port.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the decorations were read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the decorations of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * True when the index holds the member (e.g. "KEEP.DAT").
	 *
	 * When it does not, the runtime reads the file of the original game, as
	 * it did in 1994.
	 */
	bool has(const std::string &member) const;

	/**
	 * The decorations of the member: null when the index does not hold the
	 * member.
	 */
	const std::vector<Decoration> *decorations(const std::string &member) const;

	/** The number of the members of the index. */
	size_t members() const { return _levels.size(); }

private:
	/** The decorations of the levels, by the name of the member. */
	std::map<std::string, std::vector<Decoration> > _levels;

	/** True when the decorations were read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_DECORATIONS_H
