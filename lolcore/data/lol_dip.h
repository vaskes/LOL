/*
 * lolcore — the text of the cinematics, out of the data of the port.
 *
 * The text of the strings of a cinematic (the lines of the cinematic and the
 * name of the speaker) is in the file .DIP of the original game, and the
 * runtime read that file.  The data of the port holds the same strings, and
 * the runtime builds the table of the strings out of them: the file of the
 * original game is not read any more (the wave W21).
 *
 * The name of the file is the same in every language of the game, so the
 * data of the port holds the strings of every language under the name of
 * the file.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_DIP_H
#define LOLCORE_DIP_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * The text of the cinematics, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class Dip {
public:
	/** The index of the run. */
	static Dip &instance();

	/**
	 * Read the text of the port.
	 *
	 * @param root      the root of the assets of the game
	 * @param language  the code of the language of the run ("en", "fr", ...)
	 * @param error     the reason of the failure, when there is one
	 * @return true when the text was read
	 */
	bool load(const std::string &root, const std::string &language,
	          std::string *error = nullptr);

	/** True when the index holds the text of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * True when the index holds the member (e.g. "LOLINTRO.DIP").
	 *
	 * When it does not, the runtime reads the file of the original game, as
	 * it did in 1994.
	 */
	bool has(const std::string &member) const;

	/**
	 * The strings of the member, as the bytes of the game.
	 *
	 * Null when the index does not hold the member.
	 */
	const std::vector<std::string> *strings(const std::string &member) const;

	/**
	 * The file of 1994, rebuilt out of the strings of the port.
	 *
	 * The file of the text of the cinematics is a table of the offsets of
	 * the strings (a word per string) and the strings themselves, every one
	 * of them closed by a zero.  The runtime shows the text through the
	 * table, so the port rebuilds the file out of the strings of the JSON
	 * and the table of the offsets works the same way it worked in 1994.
	 *
	 * Null when the index does not hold the member.
	 */
	const std::vector<uint8_t> *blob(const std::string &member) const;

	/** The number of the members of the index. */
	size_t members() const { return _texts.size(); }

	/** The number of the reads out of the data of the port. */
	uint32 portReads() const { return _portReads; }

	/** The number of the reads out of the file of 1994. */
	uint32 oldReads() const { return _oldReads; }

	/** A read out of the data of the port. */
	void countPortRead() { _portReads++; }

	/** A read out of the file of 1994. */
	void countOldRead() { _oldReads++; }

private:
	/** The strings of the members, by the name of the member. */
	std::map<std::string, std::vector<std::string> > _texts;

	/** The files of 1994, rebuilt, by the name of the member. */
	std::map<std::string, std::vector<uint8_t> > _blobs;

	/** True when the text was read. */
	bool _loaded = false;

	/** The reads out of the data of the port and out of the file of 1994. */
	uint32 _portReads = 0;
	uint32 _oldReads = 0;
};

} // namespace lol

#endif // LOLCORE_DIP_H
