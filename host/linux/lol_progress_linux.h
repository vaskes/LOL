/*
 * lolcore — the journal of the playthrough.
 *
 * The game says what it is doing in its log: which flags it sets, which
 * items it gives, which level it loads. The host reads that log and
 * writes a journal of the playthrough: where the game is, what it has
 * picked up, what it has set.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_HOST_LINUX_PROGRESS_H
#define LOLCORE_HOST_LINUX_PROGRESS_H

#include <cstdint>
#include <string>
#include <vector>

namespace lol {

/**
 * The journal of the playthrough.
 *
 * The tracker watches the log of the game and writes down what it sees.
 */
class ProgressTracker {
public:
	/**
	 * The line the game printed.
	 *
	 * The iteration and the frame are written with it: the journal says
	 * where the game stood when it said this.
	 */
	void onGameLine(const char *line, uint32_t iteration, uint32_t frame);

	/** Write the journal to a file. */
	bool writeJournal(const std::string &path) const;

	/** The journal as text. */
	std::string journal() const;

	/** The last line of the journal with where the game stood ("" if none). */
	std::string lastLine() const;

	/** The number of the scenes the game drew. */
	uint32_t scenes() const { return _scenes; }

	/** The number of the items the game gave. */
	uint32_t items() const { return _items; }

	/** The number of the flags the game set. */
	uint32_t flags() const { return _flags; }

	/** The number of the levels the game loaded. */
	uint32_t levels() const { return _levels; }

	/** The name of the level the game is in. */
	const std::string &location() const { return _location; }

	/** The number of the room the game is in (0 when it is unknown). */
	uint32_t room() const { return _room; }

	/** The number of the level the game is in (0 when it is unknown). */
	uint32_t level() const { return _level; }

	/** The flags the game set, with their values. */
	const std::vector<std::pair<uint32_t, uint32_t> > &flagList() const { return _flagList; }

private:
	void addLine(const std::string &line, uint32_t iteration, uint32_t frame);

	struct Line {
		uint32_t iteration = 0;
		uint32_t frame = 0;
		std::string text;
	};

	std::vector<Line> _lines;
	std::vector<std::pair<uint32_t, uint32_t> > _flagList;
	uint32_t _scenes = 0;
	uint32_t _items = 0;
	uint32_t _flags = 0;
	uint32_t _levels = 0;
	uint32_t _room = 0;
	uint32_t _level = 0;
	std::string _location;
};

} // namespace lol

#endif // LOLCORE_HOST_LINUX_PROGRESS_H
