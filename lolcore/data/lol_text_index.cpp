/*
 * lolcore — the text of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_text_index.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_text.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the text of the port. */
const char *kTextFile = "text.json";

/** The name of a file in the spelling of the index: the name of the file
 *  of the game in upper case. */
std::string memberName(const std::string &member) {
	std::string name = member;
	for (size_t i = 0; i < name.size(); i++)
		if (name[i] >= 'a' && name[i] <= 'z')
			name[i] = (char)(name[i] - 'a' + 'A');
	return name;
}

} // namespace

TextIndex &TextIndex::instance() {
	static TextIndex index;
	return index;
}

bool TextIndex::load(const std::string &root, std::string *error) {
	_texts.clear();
	_unknown = 0;
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kTextFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kTextFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the text of the port is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the text of the port could not be read: " + parseError;
		return false;
	}

	const JSONValue *text = document->member("text");
	if (!text || !text->isObject()) {
		if (error)
			*error = "the text of the port has no text in it";
		return false;
	}

	for (const auto &entry : text->members()) {
		if (!entry.second || !entry.second->isArray())
			continue;

		std::vector<std::string> strings;
		for (const auto &item : entry.second->items()) {
			if (!item || !item->isString())
				continue;

			// The JSON holds the text of the game in Unicode, and the font
			// of the game takes the byte for the index of the glyph: the
			// text goes back into the code page of the game (DOS 850).
			const U32String unicode = decodeUtf8(item->asString());
			for (uint32_t code : unicode.chars()) {
				if (code >= 0x80 && unicodeToCodePage(kDos850, code) == '?')
					_unknown++;
			}

			strings.push_back(unicode.encode(kDos850).str());
		}

		if (!strings.empty())
			_texts[memberName(entry.first)] = strings;
	}

	_loaded = !_texts.empty();
	if (error)
		*error = "the text of the port: " + std::to_string(_texts.size()) +
		         " files, " + std::to_string(strings()) + " strings";
	return true;
}

bool TextIndex::has(const std::string &member) const {
	return _texts.find(memberName(member)) != _texts.end();
}

const std::string *TextIndex::text(const std::string &member, uint16 id) const {
	std::map<std::string, std::vector<std::string> >::const_iterator it =
		_texts.find(memberName(member));
	if (it == _texts.end())
		return nullptr;
	if (id >= it->second.size())
		return nullptr;

	return &it->second[id];
}

size_t TextIndex::strings() const {
	size_t total = 0;
	for (const auto &entry : _texts)
		total += entry.second.size();
	return total;
}

} // namespace lol
