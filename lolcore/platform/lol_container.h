/*
 * lolcore — our own containers.
 *
 * The game uses three containers from the framework:
 *
 *   Common::Array   a vector: push_back, size, begin/end, clear, reserve,
 *                   erase, back, front, pop_back, resize, empty
 *   Common::List    a list: push_back, push_front, pop_front, remove,
 *                   erase, begin/end, size, empty, clear
 *   Common::HashMap a hash map
 *
 * The standard library already is a vector and a list, so this is a thin
 * set of aliases rather than a reimplementation. The one thing the standard
 * library does not have is a hash for our string type, so that is here too.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_CONTAINER_H
#define LOLCORE_CONTAINER_H

#include "platform/lol_base_types.h"
#include "platform/lol_string.h"
#include "platform/lol_types.h"

#include <functional>
#include <list>
#include <string>
#include <unordered_map>
#include <vector>

namespace lol {

/** A vector of values. */
template<class T>
using Array = std::vector<T>;

/** A list of values. */
template<class T>
using List = std::list<T>;

/** A list of names. */
using StringArray = std::vector<String>;

/**
 * A hash map.
 *
 * The hash and the equality are the parameters, so the map can be keyed by
 * a string compared case-sensitively, by a path compared case-insensitively,
 * or by a key code.
 */
template<class K, class V, class Hash = std::hash<K>, class Equal = std::equal_to<K>>
using HashMap = std::unordered_map<K, V, Hash, Equal>;

/** The hash of a string, case sensitive. */
struct StringHash {
	size_t operator()(const String &s) const {
		return std::hash<std::string>()(s.str());
	}
};

/** The equality of two strings, case sensitive. */
struct StringEqual {
	bool operator()(const String &a, const String &b) const {
		return a == b;
	}
};

/** A hash map keyed by a string. */
template<class V>
using StringHashMap = HashMap<String, V, StringHash, StringEqual>;

} // namespace lol

namespace std {

/** The hash of our string type, so it can key a hash map. */
template<>
struct hash<lol::String> {
	size_t operator()(const lol::String &s) const {
		return hash<string>()(s.str());
	}
};

} // namespace std

#endif // LOLCORE_CONTAINER_H
