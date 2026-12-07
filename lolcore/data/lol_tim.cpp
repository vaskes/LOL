/*
 * lolcore — the data of the cinematics of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_tim.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the data of the cinematics. */
const char *kTimFile = "tim.json";

/** The name of a member in the spelling of the index: the name of the file
 *  of the game in upper case. */
std::string memberName(const std::string &member) {
	std::string name = member;
	for (size_t i = 0; i < name.size(); i++)
		if (name[i] >= 'a' && name[i] <= 'z')
			name[i] = (char)(name[i] - 'a' + 'A');
	return name;
}

/** The number of a member of the document, zero when it is not a number. */
long long number(const JSONValue *value) {
	if (!value || !value->isNumber())
		return 0;
	return value->asInteger();
}

} // namespace

TimIndex &TimIndex::instance() {
	static TimIndex index;
	return index;
}

bool TimIndex::load(const std::string &root, std::string *error) {
	_tims.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kTimFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kTimFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the data of the cinematics is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the data of the cinematics could not be read: " + parseError;
		return false;
	}

	const JSONValue *tims = document->member("tim");
	if (!tims || !tims->isObject()) {
		if (error)
			*error = "the data of the cinematics has no cinematics in it";
		return false;
	}

	for (const auto &entry : tims->members()) {
		if (!entry.second || !entry.second->isObject())
			continue;

		TimData tim;
		tim.name = memberName(entry.first);
		tim.functions = (uint32)number(entry.second->member("functions"));

		const JSONValue *strings = entry.second->member("strings");
		if (strings && strings->isArray()) {
			for (const auto &item : strings->items()) {
				if (!item || !item->isString())
					continue;
				tim.strings.push_back(item->asString());
			}
		}

		const JSONValue *chains = entry.second->member("chains");
		if (chains && chains->isArray()) {
			for (const auto &chain : chains->items()) {
				if (!chain || !chain->isArray())
					continue;

				std::vector<TimInstruction> instructions;
				for (const auto &item : chain->items()) {
					if (!item || !item->isArray() || item->items().size() < 3)
						continue;

					TimInstruction instruction;
					instruction.op = (uint8)number(item->items()[0].get());
					instruction.delay = (uint16)number(item->items()[1].get());
					instruction.flags = (uint8)number(item->items()[2].get());
					for (size_t i = 3; i < item->items().size(); i++)
						instruction.params.push_back(
							(uint16)number(item->items()[i].get()));
					instructions.push_back(instruction);
				}
				tim.chains.push_back(instructions);
			}
		}

		if (!tim.chains.empty())
			_tims[tim.name] = tim;
	}

	_loaded = !_tims.empty();
	if (error)
		*error = "the data of the cinematics: " + std::to_string(_tims.size()) +
		         " cinematics";
	return true;
}

const TimData *TimIndex::tim(const std::string &name) const {
	std::map<std::string, TimData>::const_iterator it =
		_tims.find(memberName(name));
	if (it == _tims.end())
		return nullptr;
	return &it->second;
}

} // namespace lol
