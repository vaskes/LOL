/*
 * lolcore — the decorations of the levels, out of the data of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_decorations.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the decorations of the port. */
const char *kDecorationsFile = "decorations.json";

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
 * The values of a field of a record: ten numbers.
 *
 * The field is null when it does not hold ten numbers.
 */
bool field(const JSONValue *record, const char *name, int *out, size_t count) {
	const JSONValue *values = record->member(name);
	if (!values || !values->isArray() || values->items().size() != count)
		return false;

	for (size_t i = 0; i < count; i++) {
		const JSONValue *value = values->items()[i].get();
		if (!value || !value->isNumber())
			return false;
		out[i] = (int)value->asInteger();
	}

	return true;
}

/** The value of a field of a record: one number. */
bool number(const JSONValue *record, const char *name, int *out) {
	const JSONValue *value = record->member(name);
	if (!value || !value->isNumber())
		return false;

	*out = (int)value->asInteger();
	return true;
}

} // namespace

Decorations &Decorations::instance() {
	static Decorations decorations;
	return decorations;
}

bool Decorations::load(const std::string &root, std::string *error) {
	_levels.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kDecorationsFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kDecorationsFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the decorations of the port are not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the decorations of the port could not be read: " + parseError;
		return false;
	}

	const JSONValue *levels = document->member("decorations");
	if (!levels || !levels->isObject()) {
		if (error)
			*error = "the decorations of the port have no levels in them";
		return false;
	}

	for (const auto &entry : levels->members()) {
		if (!entry.second || !entry.second->isObject())
			continue;

		const JSONValue *records = entry.second->member("records");
		if (!records || !records->isArray())
			continue;

		std::vector<Decoration> level;
		for (const auto &item : records->items()) {
			if (!item || !item->isObject())
				continue;

			Decoration decoration;
			int shape[kDecorationShapes];
			int scale[kDecorationShapes];
			int x[kDecorationShapes];
			int y[kDecorationShapes];
			int next = 0;
			int flags = 0;

			if (!field(item.get(), "shape", shape, kDecorationShapes) ||
			    !field(item.get(), "scale", scale, kDecorationShapes) ||
			    !field(item.get(), "x", x, kDecorationShapes) ||
			    !field(item.get(), "y", y, kDecorationShapes) ||
			    !number(item.get(), "next", &next) ||
			    !number(item.get(), "flags", &flags))
				continue;

			for (int i = 0; i < kDecorationShapes; i++) {
				decoration.shape[i] = (uint16)shape[i];
				decoration.scale[i] = (uint8)scale[i];
				decoration.x[i] = (int16)x[i];
				decoration.y[i] = (int16)y[i];
			}
			decoration.next = next;
			decoration.flags = flags;

			level.push_back(decoration);
		}

		if (level.empty())
			continue;

		_levels[memberName(entry.first)] = level;
	}

	_loaded = !_levels.empty();
	if (error)
		*error = "the decorations of the port: " + std::to_string(_levels.size()) +
		         " levels";
	return true;
}

bool Decorations::has(const std::string &member) const {
	return _levels.find(memberName(member)) != _levels.end();
}

const std::vector<Decoration> *Decorations::decorations(const std::string &member) const {
	std::map<std::string, std::vector<Decoration> >::const_iterator it =
		_levels.find(memberName(member));
	if (it == _levels.end())
		return nullptr;

	return &it->second;
}

} // namespace lol
