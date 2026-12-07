/*
 * lolcore — the text of the port.
 *
 * The text of the game (the files LANDS.ENG and LEVELxx.ENG, and their
 * siblings in French and in German) is not read out of the original game
 * any more: the runtime reads the strings out of the file
 * port/data/text.json, where they are the text of the game in Unicode.
 *
 * The text of 1994 is a table of the offsets of the strings with the
 * strings themselves, and the strings are packed: the runtime decodes
 * them in two steps (Util::decodeString1 and Util::decodeString2).  The
 * data of the port holds the decoded strings as the text of the game, and
 * the runtime turns them back into the bytes of the game (the code page
 * DOS 850), so that the game writes on the screen the same letters it
 * wrote in 1994.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_TEXT_INDEX_H
#define LOLCORE_TEXT_INDEX_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * The text of the game, out of the data of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class TextIndex {
public:
	/** The index of the run. */
	static TextIndex &instance();

	/**
	 * Read the text of the port.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the text was read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the text of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * True when the index holds the text of the member (e.g. "LANDS.ENG").
	 *
	 * When it does not, the runtime reads the file of the original game, as
	 * it did in 1994.
	 */
	bool has(const std::string &member) const;

	/**
	 * The string of the member with the given number, null when the member
	 * has no such string.
	 *
	 * The string is the text of the game in the bytes of the game (the code
	 * page DOS 850): the font of the game takes the byte for the index of
	 * the glyph.
	 */
	const std::string *text(const std::string &member, uint16 id) const;

	/** The number of the files of the text. */
	size_t members() const { return _texts.size(); }

	/** The number of the strings of the text. */
	size_t strings() const;

	/** The number of the characters the code page of the game does not have. */
	size_t unknown() const { return _unknown; }

private:
	/** The text of the files of the game, by the name of the file. */
	std::map<std::string, std::vector<std::string> > _texts;

	/** The number of the characters the code page of the game does not have. */
	size_t _unknown = 0;

	/** True when the text was read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_TEXT_INDEX_H
