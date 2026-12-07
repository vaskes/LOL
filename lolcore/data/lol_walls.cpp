/*
 * lolcore — the walls of the levels, out of the data of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_walls.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the walls of the port. */
const char *kWallsFile = "walls.json";

/** The number of the values of a record of the table of the walls. */
const size_t kWallValues = 6;

/** The name of a member in the spelling of the index: the name of the file
 *  of the game in upper case. */
std::string memberName(const std::string &member) {
	std::string name = member;
	for (size_t i = 0; i < name.size(); i++)
		if (name[i] >= 'a' && name[i] <= 'z')
			name[i] = (char)(name[i] - 'a' + 'A');
	return name;
}

} // namespace

Walls &Walls::instance() {
	static Walls walls;
	return walls;
}

bool Walls::load(const std::string &root, std::string *error) {
	_levels.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kWallsFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kWallsFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the walls of the port are not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the walls of the port could not be read: " + parseError;
		return false;
	}

	const JSONValue *levels = document->member("wll");
	if (!levels || !levels->isObject()) {
		if (error)
			*error = "the walls of the port have no levels in them";
		return false;
	}

	for (const auto &entry : levels->members()) {
		if (!entry.second || !entry.second->isObject())
			continue;

		const JSONValue *head = entry.second->member("head");
		const JSONValue *records = entry.second->member("records");
		if (!head || !head->isNumber() || !records || !records->isArray())
			continue;

		LevelWalls level;
		level.head = (int)head->asInteger();

		for (const auto &item : records->items()) {
			if (!item || !item->isArray() || item->items().size() != kWallValues)
				continue;

			const std::vector<std::unique_ptr<JSONValue> > &values = item->items();
			Wall wall;
			wall.index = 0;
			wall.vmp = 0;
			wall.shape = 0;
			wall.special = 0;
			wall.flags = 0;
			wall.automap = 0;

			bool good = true;
			for (size_t i = 0; i < kWallValues; i++) {
				if (!values[i] || !values[i]->isNumber()) {
					good = false;
					break;
				}
			}
			if (!good)
				continue;

			wall.index = (int)values[0]->asInteger();
			wall.vmp = (int)values[1]->asInteger();
			wall.shape = (int)values[2]->asInteger();
			wall.special = (int)values[3]->asInteger();
			wall.flags = (int)values[4]->asInteger();
			wall.automap = (int)values[5]->asInteger();

			level.walls.push_back(wall);
		}

		if (level.walls.empty())
			continue;

		_levels[memberName(entry.first)] = level;
	}

	_loaded = !_levels.empty();
	if (error)
		*error = "the walls of the port: " + std::to_string(_levels.size()) +
		         " levels";
	return true;
}

bool Walls::has(const std::string &member) const {
	return _levels.find(memberName(member)) != _levels.end();
}

const LevelWalls *Walls::level(const std::string &member) const {
	std::map<std::string, LevelWalls>::const_iterator it =
		_levels.find(memberName(member));
	if (it == _levels.end())
		return nullptr;

	return &it->second;
}

} // namespace lol
