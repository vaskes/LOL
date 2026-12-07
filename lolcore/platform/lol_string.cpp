/*
 * lolcore — our own string type.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "platform/lol_string.h"

#include <cctype>
#include <cstring>
#include <vector>

namespace lol {

String String::format(const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	va_list vaCopy;
	va_copy(vaCopy, va);
	const int needed = vsnprintf(nullptr, 0, fmt, vaCopy);
	va_end(vaCopy);
	if (needed < 0) {
		va_end(va);
		return String();
	}

	std::vector<char> buffer((size_t)needed + 1);
	vsnprintf(buffer.data(), buffer.size(), fmt, va);
	va_end(va);

	return String(buffer.data(), (size_t)needed);
}

String String::vformat(const char *fmt, va_list args) {
	va_list vaCopy;
	va_copy(vaCopy, args);
	const int needed = vsnprintf(nullptr, 0, fmt, vaCopy);
	va_end(vaCopy);
	if (needed < 0)
		return String();

	std::vector<char> buffer((size_t)needed + 1);
	vsnprintf(buffer.data(), buffer.size(), fmt, args);
	return String(buffer.data(), (size_t)needed);
}

void String::toUppercase() {
	for (size_t i = 0; i < _str.size(); ++i) {
		const unsigned char c = (unsigned char)_str[i];
		if (c > 0 && c < 128)
			_str[i] = (char)std::toupper(c);
	}
}

void String::toLowercase() {
	for (size_t i = 0; i < _str.size(); ++i) {
		const unsigned char c = (unsigned char)_str[i];
		if (c > 0 && c < 128)
			_str[i] = (char)std::tolower(c);
	}
}

bool String::equalsIgnoreCase(const String &other) const {
	if (_str.size() != other._str.size())
		return false;
	for (size_t i = 0; i < _str.size(); ++i) {
		unsigned char a = (unsigned char)_str[i];
		unsigned char b = (unsigned char)other._str[i];
		if (a > 0 && a < 128)
			a = (unsigned char)std::tolower(a);
		if (b > 0 && b < 128)
			b = (unsigned char)std::tolower(b);
		if (a != b)
			return false;
	}
	return true;
}

bool String::hasSuffix(const String &suffix) const {
	if (suffix._str.size() > _str.size())
		return false;
	return _str.compare(_str.size() - suffix._str.size(), suffix._str.size(), suffix._str) == 0;
}

bool String::contains(const String &needle) const {
	return _str.find(needle._str) != std::string::npos;
}

String String::substr(uint32_t pos, uint32_t len) const {
	if (pos >= _str.size())
		return String();
	if (len == UINT32_MAX)
		return String(_str.substr(pos));
	const size_t maxLen = _str.size() - pos;
	return String(_str.substr(pos, len < maxLen ? len : maxLen));
}

size_t String::find(const String &needle, uint32_t pos) const {
	if (pos >= _str.size())
		return std::string::npos;
	return _str.find(needle._str, pos);
}

size_t String::find(char c, uint32_t pos) const {
	if (pos >= _str.size())
		return std::string::npos;
	return _str.find(c, pos);
}

void String::erase(uint32_t pos, uint32_t len) {
	if (pos >= _str.size())
		return;
	if (len == UINT32_MAX)
		_str.erase(pos);
	else
		_str.erase(pos, len);
}

void String::setChar(uint32_t index, char c) {
	if (index < _str.size())
		_str[index] = c;
}

size_t strlcpy(char *dst, const char *src, size_t size) {
	const char *const srcStart = src;

	if (!src) {
		*dst = '\0';
		return 0;
	}

	if (size != 0) {
		while (--size != 0) {
			if ((*dst++ = *src) == 0)
				break;
			++src;
		}
		if (size == 0)
			*dst = 0;
	}

	while (*src)
		++src;

	return (size_t)(src - srcStart);
}

size_t strnlen(const char *src, size_t maxSize) {
	size_t counter = 0;
	while (counter != maxSize && *src++)
		++counter;
	return counter;
}

int stricmp(const char *a, const char *b) {
	if (!a)
		a = "";
	if (!b)
		b = "";

	while (*a && *b) {
		const int left = tolower((unsigned char)*a);
		const int right = tolower((unsigned char)*b);

		if (left != right)
			return left < right ? -1 : 1;

		++a;
		++b;
	}

	if (*a)
		return 1;
	if (*b)
		return -1;
	return 0;
}

int sprintf_s(char *dst, size_t size, const char *fmt, ...) {
	va_list va;
	va_start(va, fmt);
	const int ret = vsnprintf(dst, size, fmt, va);
	va_end(va);
	return ret;
}

} // namespace lol
