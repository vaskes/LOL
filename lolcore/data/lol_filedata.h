/*
 * lolcore — the list of the files of the game, out of the data of the port.
 *
 * The list of the files of the game (the name of every file of the disc, in
 * the order of the disc) is in the file FILEDATA.FDT of the original game,
 * and the runtime read that file.  The data of the port holds the same list,
 * and the runtime loads the archives of the game out of it: the file of the
 * original game is not read any more (the wave W22).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_FILEDATA_H
#define LOLCORE_FILEDATA_H

#include "platform/lol_base_types.h"

#include <string>
#include <vector>

namespace lol {

/**
 * The list of the files of the game, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class FileData {
public:
	/** The index of the run. */
	static FileData &instance();

	/**
	 * Read the list of the files of the game.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the list was read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the list of the files of the game. */
	bool loaded() const { return _loaded; }

	/**
	 * The names of the files of the game, in the order of the disc.
	 *
	 * Null when the index does not hold the list.
	 */
	const std::vector<std::string> *files() const;

	/** The number of the names of the list. */
	size_t count() const { return _files.size(); }

	/** The number of the reads out of the data of the port. */
	uint32 portReads() const { return _portReads; }

	/** The number of the reads out of the file of 1994. */
	uint32 oldReads() const { return _oldReads; }

	/** A read out of the data of the port. */
	void countPortRead() { _portReads++; }

	/** A read out of the file of 1994. */
	void countOldRead() { _oldReads++; }

private:
	/** The names of the files of the game, in the order of the disc. */
	std::vector<std::string> _files;

	/** True when the list was read. */
	bool _loaded = false;

	/** The reads out of the data of the port and out of the file of 1994. */
	uint32 _portReads = 0;
	uint32 _oldReads = 0;
};

} // namespace lol

#endif // LOLCORE_FILEDATA_H
