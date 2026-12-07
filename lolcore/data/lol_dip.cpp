/*
 * lolcore — the text of the cinematics, out of the data of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_dip.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_text.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the text of the cinematics. */
const char *kDipFile = "dip.json";

/** The name of a member in the spelling of the index: the name of the file
 *  of the game in upper case. */
std::string memberName(const std::string &member) {
	std::string name = member;
	for (size_t i = 0; i < name.size(); i++)
		if (name[i] >= 'a' && name[i] <= 'z')
			name[i] = (char)(name[i] - 'a' + 'A');
	return name;
}

/**
 * The file of 1994, out of the strings of the port.
 *
 * The file of the text of the cinematics is a table of the offsets of the
 * strings (a word per string) and the strings themselves, every one of them
 * closed by a zero.  The first word of the table is the size of the table,
 * and it is the offset of the first string as well: the table of 1994 and
 * the table of the port are the same table.
 */
std::vector<uint8_t> buildBlob(const std::vector<std::string> &strings) {
	const uint32 count = (uint32)strings.size();
	const uint32 tableSize = 2 * count;

	std::vector<uint8_t> blob;
	blob.reserve(tableSize);

	// the table of the offsets: the word of the string is at the place of
	// its number, and the strings follow the table, one after another
	uint32 offset = tableSize;
	for (uint32 i = 0; i < count; i++) {
		const uint16 value = (uint16)offset;
		blob.push_back((uint8)(value & 0xFF));
		blob.push_back((uint8)((value >> 8) & 0xFF));
		offset += (uint32)strings[i].size() + 1;
	}

	// the strings themselves, every one of them closed by a zero
	for (uint32 i = 0; i < count; i++) {
		const std::string &text = strings[i];
		blob.insert(blob.end(), text.begin(), text.end());
		blob.push_back(0);
	}

	return blob;
}

} // namespace

Dip &Dip::instance() {
	static Dip dip;
	return dip;
}

bool Dip::load(const std::string &root, const std::string &language,
                std::string *error) {
	_texts.clear();
	_blobs.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kDipFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kDipFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the text of the cinematics of the port is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the text of the cinematics of the port could not be read: " + parseError;
		return false;
	}

	const JSONValue *dip = document->member("dip");
	if (!dip || !dip->isObject()) {
		if (error)
			*error = "the text of the cinematics of the port has no files in it";
		return false;
	}

	for (const auto &entry : dip->members()) {
		if (!entry.second || !entry.second->isObject())
			continue;

		const JSONValue *strings = entry.second->member(language.c_str());
		if (!strings || !strings->isArray())
			continue;

		std::vector<std::string> text;
		for (const auto &item : strings->items()) {
			if (!item || !item->isString())
				continue;

			// The JSON holds the text of the game in Unicode, and the font
			// of the game takes the byte for the index of the glyph: the
			// text goes back into the code page of the game (Latin-1, the
			// code page of the Western European editions).
			text.push_back(decodeUtf8(item->asString()).encode(kIso8859_1).str());
		}

		if (text.empty())
			continue;

		const std::string name = memberName(entry.first);
		_texts[name] = text;
		_blobs[name] = buildBlob(text);
	}

	_loaded = !_texts.empty();
	if (error)
		*error = "the text of the cinematics of the port: " + std::to_string(_texts.size()) +
		         " files, the language " + language;
	return true;
}

bool Dip::has(const std::string &member) const {
	return _texts.find(memberName(member)) != _texts.end();
}

const std::vector<std::string> *Dip::strings(const std::string &member) const {
	std::map<std::string, std::vector<std::string> >::const_iterator it =
		_texts.find(memberName(member));
	if (it == _texts.end())
		return nullptr;

	return &it->second;
}

const std::vector<uint8_t> *Dip::blob(const std::string &member) const {
	std::map<std::string, std::vector<uint8_t> >::const_iterator it =
		_blobs.find(memberName(member));
	if (it == _blobs.end())
		return nullptr;

	return &it->second;
}

} // namespace lol
