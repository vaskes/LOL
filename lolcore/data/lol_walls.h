/*
 * lolcore — the walls of the levels, out of the data of the port.
 *
 * The table of the walls of a level (the number of the wall, the value of
 * the map of the VMP, the shape of the decoration, the special type of the
 * wall, the flags of the wall and the data of the automap) is in the file
 * LEVELxx.WLL of the original game, and the runtime read that file.  The
 * data of the port holds the same table, and the runtime takes it out of
 * the index of the run: the file of the original game is not read any more
 * (the wave W17).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_WALLS_H
#define LOLCORE_WALLS_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/** One wall of a level: the six values of the record that the engine reads. */
struct Wall {
	int index = 0;   /** the number of the wall */
	int vmp = 0;     /** the value of the map of the VMP */
	int shape = 0;   /** the shape of the decoration */
	int special = 0; /** the special type of the wall */
	int flags = 0;   /** the flags of the wall */
	int automap = 0; /** the data of the automap */
};

/** The walls of one level. */
struct LevelWalls {
	/** The number of the list of the shapes of the level (the head of the file). */
	int head = 0;

	/** The walls of the level, in the order of the file of 1994. */
	std::vector<Wall> walls;
};

/**
 * The walls of the levels, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class Walls {
public:
	/** The index of the run. */
	static Walls &instance();

	/**
	 * Read the walls of the port.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the walls were read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the walls of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * True when the index holds the member (e.g. "LEVEL1.WLL").
	 *
	 * When it does not, the runtime reads the file of the original game, as
	 * it did in 1994.
	 */
	bool has(const std::string &member) const;

	/**
	 * The walls of the member: null when the index does not hold the member.
	 */
	const LevelWalls *level(const std::string &member) const;

	/** The number of the levels of the index. */
	size_t members() const { return _levels.size(); }

private:
	/** The walls of the levels, by the name of the member. */
	std::map<std::string, LevelWalls> _levels;

	/** True when the walls were read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_WALLS_H
