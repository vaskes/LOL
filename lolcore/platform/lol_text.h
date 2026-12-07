/*
 * lolcore — our own text encoding layer.
 *
 * The game was written for DOS: its strings are 8-bit, in the code page of
 * the language edition. The engine converts between the game's code page and
 * UTF-8 in a few places (the save-slot name, the text of the GUI).
 *
 * ScummVM's U32String is a full Unicode string class with an encoding table
 * per code page. The game needs three code pages and one direction of
 * conversion, so this is our own small type: a UTF-32 string that can be
 * built from a code page and encoded back into one.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_TEXT_H
#define LOLCORE_TEXT_H

#include "platform/lol_string.h"

#include <string>
#include <vector>

namespace lol {

/**
 * The code pages the game uses.
 *
 * kDos850     the DOS code page the English game shipped with
 * kIso8859_1  Latin-1, the code page of the Western European editions
 * kUtf8       UTF-8, used when the string is already Unicode
 */
enum CodePage {
	kDos850 = 0,
	kIso8859_1 = 1,
	kUtf8 = 2,
	/** The traditional Chinese code page the game uses for its Chinese text. */
	kBig5 = 3
};

/**
 * A string of Unicode code points.
 *
 * The game builds one from an 8-bit string in a given code page and encodes
 * it back into a code page.
 */
class U32String {
public:
	U32String() = default;

	/** Build from an 8-bit string in the given code page. */
	U32String(const char *str, CodePage cp);

	/** Build from an 8-bit string in the given code page. */
	U32String(const String &str, CodePage cp);

	/** The number of code points. */
	size_t size() const { return _chars.size(); }

	bool empty() const { return _chars.empty(); }

	/** The code point at the given index. */
	uint32_t at(size_t index) const {
		return index < _chars.size() ? _chars[index] : 0;
	}

	/** The first code point, or 0 when the string is empty. */
	uint32_t firstChar() const { return at(0); }

	/** The code point at the given index, as a signed value. */
	int32_t firstCharAsInt() const { return (int32_t)firstChar(); }

	/** Encode the string into the given code page. */
	String encode(CodePage cp) const;

	/** The string as UTF-8. */
	String utf8() const { return encode(kUtf8); }

	/** The code points. */
	const std::vector<uint32_t> &chars() const { return _chars; }

	/** Add a code point to the string. */
	void append(uint32_t code) { _chars.push_back(code); }

private:
	std::vector<uint32_t> _chars;
};

/**
 * The text of the game, in the language of the player.
 *
 * This project plays the game in one language, so the text is the text
 * that is written in the source of the game.
 */
inline U32String translate(const char *text) {
	return U32String(text, kIso8859_1);
}

/**
 * Convert a byte in the given code page to its Unicode code point.
 *
 * @param cp  the code page
 * @param c   the byte
 */
uint32_t codePageToUnicode(CodePage cp, uint8_t c);

/**
 * The code points of a string in UTF-8.
 *
 * A byte that is not a part of a UTF-8 sequence is taken for the code
 * point of the Latin-1 code page, so that a string of the game is never
 * lost.
 */
U32String decodeUtf8(const std::string &text);

/**
 * Convert a Unicode code point to a byte in the given code page.
 *
 * Bytes that the code page does not have become '?'.
 */
uint8_t unicodeToCodePage(CodePage cp, uint32_t c);

} // namespace lol

#endif // LOLCORE_TEXT_H
