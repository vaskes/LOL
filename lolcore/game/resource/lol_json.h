/*
 * lolcore/game/resource/lol_json.h
 *
 * A small JSON parser, for the file of the static tables of the engine.
 *
 * The parser of ScummVM (common/formats/json.{h,cpp}, the SimpleJSON
 * library) is tied to the framework: it lives in the namespace Common and
 * it needs Common::String, Common::Array, Common::HashMap and
 * Common::MemoryWriteStreamDynamic.  The core of the port stands on its own
 * (the gate of lolcore/tools/check_independence.py says so), so the parser
 * here is our own: it reads what the contract of the file of the tables
 * needs, and nothing more.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_GAME_RESOURCE_LOL_JSON_H
#define LOLCORE_GAME_RESOURCE_LOL_JSON_H

#include "platform/lol_base_types.h"

#include <cstddef>
#include <memory>
#include <string>
#include <utility>
#include <vector>

namespace lol {

/**
 * A value of a JSON document.
 *
 * The tree keeps the order of the document: the members of an object and the
 * items of an array are in the order they were read, because the file of the
 * tables of the engine is read by a person and the order of the fields of a
 * record is the order of the archive.
 */
class JSONValue {
public:
	enum Type { kNull, kBool, kNumber, kString, kArray, kObject };

	JSONValue() = default;

	Type type() const { return _type; }
	bool isNull() const { return _type == kNull; }
	bool isBool() const { return _type == kBool; }
	bool isNumber() const { return _type == kNumber; }
	bool isString() const { return _type == kString; }
	bool isArray() const { return _type == kArray; }
	bool isObject() const { return _type == kObject; }

	bool asBool() const { return _bool; }
	double asNumber() const { return _number; }
	/** The number as an integer; only meaningful when isInteger() is true. */
	long long asInteger() const { return _integer; }
	/** True when the number of the document is an integer. */
	bool isInteger() const { return _isInteger; }
	const std::string &asString() const { return _string; }

	/** The items of an array, in the order of the document. */
	const std::vector<std::unique_ptr<JSONValue>> &items() const { return _items; }

	/** The members of an object, in the order of the document. */
	const std::vector<std::pair<std::string, std::unique_ptr<JSONValue>>> &members() const { return _members; }

	/** The member of an object with this name, null when there is no such member. */
	const JSONValue *member(const std::string &name) const;

	/**
	 * Parse a document.  The result is null when the document is not valid;
	 * the reason is then in the error.
	 */
	static std::unique_ptr<JSONValue> parse(const char *data, size_t size, std::string &error);

private:
	friend class JSONParser;

	Type _type = kNull;
	bool _bool = false;
	double _number = 0.0;
	long long _integer = 0;
	bool _isInteger = false;
	std::string _string;
	std::vector<std::unique_ptr<JSONValue>> _items;
	std::vector<std::pair<std::string, std::unique_ptr<JSONValue>>> _members;
};

} // namespace lol

#endif // LOLCORE_GAME_RESOURCE_LOL_JSON_H
