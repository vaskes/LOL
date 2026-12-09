/*
 * lolcore — the data of the finale of the game, out of the data of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_finale.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <memory>
#include <string.h>

namespace lol {

namespace {

/** The name of the file of the data of the finale. */
const char *kFinaleFile = "finale.json";

/** The name of a member in the spelling of the index. */
std::string memberName(const std::string &member) {
	std::string name = member;
	for (size_t i = 0; i < name.size(); i++)
		if (name[i] >= 'a' && name[i] <= 'z')
			name[i] = (char)(name[i] - 'a' + 'A');
	return name;
}

/** The bytes of a base64 string, empty when the string is not one. */
std::vector<uint8_t> decodeBase64(const std::string &text) {
	static const char *alphabet =
		"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

	std::vector<uint8_t> out;
	out.reserve(text.size() / 4 * 3);

	uint32 buffer = 0;
	int bits = 0;
	for (size_t i = 0; i < text.size(); i++) {
		const char c = text[i];
		if (c == '=' || c == '\n' || c == '\r')
			continue;

		const char *at = strchr(alphabet, c);
		if (!at)
			return std::vector<uint8_t>();

		buffer = (buffer << 6) | (uint32)(at - alphabet);
		bits += 6;
		if (bits >= 8) {
			bits -= 8;
			out.push_back((uint8)((buffer >> bits) & 0xFF));
		}
	}

	return out;
}

} // namespace

Finale &Finale::instance() {
	static Finale finale;
	return finale;
}

bool Finale::load(const std::string &root, std::string *error) {
	_overlays.clear();
	_credits.clear();
	_monstersPalette.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kFinaleFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kFinaleFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the data of the finale of the port is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the data of the finale of the port could not be read: " + parseError;
		return false;
	}

	const JSONValue *overlays = document->member("overlays");
	if (overlays && overlays->isObject()) {
		for (const auto &entry : overlays->members()) {
			if (!entry.second || !entry.second->isString())
				continue;

			std::vector<uint8_t> blob = decodeBase64(entry.second->asString());
			if (!blob.empty())
				_overlays[memberName(entry.first)] = blob;
		}
	}

	const JSONValue *credits = document->member("credits");
	if (credits && credits->isString())
		_credits = decodeBase64(credits->asString());

	const JSONValue *palette = document->member("monsters_palette");
	if (palette && palette->isString())
		_monstersPalette = decodeBase64(palette->asString());

	_loaded = !_overlays.empty() || !_credits.empty() || !_monstersPalette.empty();
	if (error)
		*error = "the data of the finale of the port: " +
		         std::to_string(_overlays.size()) + " tables of the overlay, " +
		         std::to_string(_credits.size()) + " bytes of the text of the credits, " +
		         std::to_string(_monstersPalette.size()) + " bytes of the palette of the monsters";
	return true;
}

const std::vector<uint8_t> *Finale::overlay(const std::string &name) const {
	std::map<std::string, std::vector<uint8_t> >::const_iterator it =
		_overlays.find(memberName(name));
	if (it == _overlays.end())
		return nullptr;

	return &it->second;
}

const std::vector<uint8_t> *Finale::credits() const {
	return _credits.empty() ? nullptr : &_credits;
}

const std::vector<uint8_t> *Finale::monstersPalette() const {
	return _monstersPalette.empty() ? nullptr : &_monstersPalette;
}

} // namespace lol
