/*
 * lolcore — the transparency of the levels, out of the data of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_transparency.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the transparency of the port. */
const char *kTransparencyFile = "transparency.json";

/** The name of a member in the spelling of the index: the name of the file
 *  of the game in upper case. */
std::string memberName(const std::string &member) {
	std::string name = member;
	for (size_t i = 0; i < name.size(); i++)
		if (name[i] >= 'a' && name[i] <= 'z')
			name[i] = (char)(name[i] - 'a' + 'A');
	return name;
}

/** The value of a digit of the hexadecimal. */
int hexDigit(char c) {
	if (c >= '0' && c <= '9')
		return c - '0';
	if (c >= 'a' && c <= 'f')
		return c - 'a' + 10;
	if (c >= 'A' && c <= 'F')
		return c - 'A' + 10;
	return -1;
}

/** The bytes of a string of the hexadecimal digits. */
std::vector<uint8> hexBytes(const std::string &text) {
	std::vector<uint8> bytes;
	bytes.reserve(text.size() / 2);
	for (size_t i = 0; i + 1 < text.size(); i += 2) {
		const int high = hexDigit(text[i]);
		const int low = hexDigit(text[i + 1]);
		if (high < 0 || low < 0)
			return std::vector<uint8>();
		bytes.push_back((uint8)((high << 4) | low));
	}
	return bytes;
}

} // namespace

Transparency &Transparency::instance() {
	static Transparency transparency;
	return transparency;
}

bool Transparency::load(const std::string &root, std::string *error) {
	_tables.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kTransparencyFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kTransparencyFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the transparency of the port is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the transparency of the port could not be read: " + parseError;
		return false;
	}

	const JSONValue *tables = document->member("transparency");
	if (!tables || !tables->isObject()) {
		if (error)
			*error = "the transparency of the port has no levels in them";
		return false;
	}

	for (const auto &entry : tables->members()) {
		if (!entry.second || !entry.second->isObject())
			continue;

		const JSONValue *data = entry.second->member("data");
		if (!data || !data->isString())
			continue;

		const std::vector<uint8> table = hexBytes(data->asString());
		if (table.empty())
			continue;

		_tables[memberName(entry.first)] = table;
	}

	_loaded = !_tables.empty();
	if (error)
		*error = "the transparency of the port: " + std::to_string(_tables.size()) +
		         " levels";
	return true;
}

bool Transparency::has(const std::string &member) const {
	return _tables.find(memberName(member)) != _tables.end();
}

const std::vector<uint8> *Transparency::tables(const std::string &member) const {
	std::map<std::string, std::vector<uint8> >::const_iterator it =
		_tables.find(memberName(member));
	if (it == _tables.end())
		return nullptr;

	return &it->second;
}

} // namespace lol
