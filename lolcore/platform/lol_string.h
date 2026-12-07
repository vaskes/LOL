/*
 * lolcore — our own string type.
 *
 * The game code needs a string with a handful of operations: printf-style
 * formatting, case folding, suffix tests, substring extraction. ScummVM's
 * Common::String is 929 lines of its own UTF-8 machinery; we do not need
 * that, and carrying it would be a renamed copy of the framework.
 *
 * So this is our own type, built on std::string, with only the operations
 * the game actually calls. Every operation the game relies on has the same
 * observable behaviour as the one it replaces:
 *
 *   format()          printf-style, via vsnprintf, growing the buffer
 *                     until the whole result fits
 *   toUppercase()     ASCII only, in place, returns void
 *   toLowercase()     ASCII only, in place, returns void
 *   equalsIgnoreCase() ASCII only
 *   hasSuffix()       exact, case sensitive
 *   substr()          empty string when the position is past the end
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_STRING_H
#define LOLCORE_STRING_H

#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <string>

namespace lol {

class String {
public:
	String() = default;
	String(const char *str) : _str(str ? str : "") {}
	String(const char *str, size_t len) : _str(str ? str : "", str ? len : 0) {}
	String(const std::string &str) : _str(str) {}

	/** printf-style formatting. The result is the fully formatted string. */
	static String format(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
	/** The same, with the arguments already collected. */
	static String vformat(const char *fmt, va_list args);

	const char *c_str() const { return _str.c_str(); }
	const std::string &str() const { return _str; }
	std::string &str() { return _str; }

	uint32_t size() const { return (uint32_t)_str.size(); }
	bool empty() const { return _str.empty(); }
	void clear() { _str.clear(); }

	const char *begin() const { return _str.data(); }
	const char *end() const { return _str.data() + _str.size(); }

	/** ASCII-only case folding, in place. */
	void toUppercase();
	void toLowercase();

	bool equals(const String &other) const { return _str == other._str; }
	bool equalsIgnoreCase(const String &other) const;

	/** True when this string ends with the given suffix, case sensitive. */
	bool hasSuffix(const String &suffix) const;

	/** True when the given text occurs in this string. */
	bool contains(const String &needle) const;
	bool contains(char c) const { return _str.find(c) != std::string::npos; }

	/**
	 * The substring starting at pos. When pos is past the end, the result
	 * is an empty string.
	 */
	String substr(uint32_t pos, uint32_t len = UINT32_MAX) const;

	/** The position of the given text, or npos when it does not occur. */
	size_t find(const String &needle, uint32_t pos = 0) const;
	size_t find(char c, uint32_t pos = 0) const;

	void erase(uint32_t pos, uint32_t len = UINT32_MAX);

	/** The first character of the string, or 0 when it is empty. */
	char firstChar() const { return _str.empty() ? '\0' : _str[0]; }

	/** The last character of the string, or 0 when it is empty. */
	char lastChar() const { return _str.empty() ? '\0' : _str[_str.size() - 1]; }

	/** Replace the character at the given index. */
	void setChar(uint32_t index, char c);

	/** Remove the last character of the string. */
	void deleteLastChar() {
		if (!_str.empty())
			_str.pop_back();
	}
	void append(const String &other) { _str += other._str; }
	void append(const char *other) { _str += other; }

	/** The character at the given index. */
	char operator[](uint32_t index) const {
		return index < _str.size() ? _str[index] : '\0';
	}

	/** Append to the string in place. */
	void appendInPlace(const String &other) { _str += other._str; }
	void appendInPlace(const char *other) { _str += other; }
	void appendInPlace(char other) { _str += other; }

	String &operator+=(const String &other) { _str += other._str; return *this; }
	String &operator+=(const char *other) { _str += other; return *this; }
	String &operator+=(char c) { _str += c; return *this; }

	bool operator==(const String &other) const { return _str == other._str; }
	bool operator==(const char *other) const { return _str == (other ? other : ""); }
	bool operator!=(const String &other) const { return _str != other._str; }
	bool operator!=(const char *other) const { return _str != (other ? other : ""); }
	bool operator<(const String &other) const { return _str < other._str; }
	bool operator>(const String &other) const { return _str > other._str; }

private:
	std::string _str;
};

inline String operator+(const String &x, const String &y) {
	String r(x);
	r += y;
	return r;
}

inline String operator+(const char *x, const String &y) {
	String r(x);
	r += y;
	return r;
}

inline String operator+(const String &x, const char *y) {
	String r(x);
	r += y;
	return r;
}

inline String operator+(const String &x, char y) {
	String r(x);
	r += y;
	return r;
}

inline bool operator==(const char *x, const String &y) { return y == x; }
inline bool operator!=(const char *x, const String &y) { return y != x; }

/**
 * Copy a string into a fixed buffer, truncating it. The return value is
 * the length of the source, so a return value >= size means the copy was
 * truncated. This is the behaviour the game code checks for.
 */
size_t strlcpy(char *dst, const char *src, size_t size);

/** The length of a string, at most maxSize. */
size_t strnlen(const char *src, size_t maxSize);

/** printf into a fixed buffer, always NUL terminated. */
int sprintf_s(char *dst, size_t size, const char *fmt, ...) __attribute__((format(printf, 3, 4)));

/**
 * Compare two names, ignoring the case.
 *
 * @return zero when the names are the same
 */
int stricmp(const char *a, const char *b);

} // namespace lol

#endif // LOLCORE_STRING_H
