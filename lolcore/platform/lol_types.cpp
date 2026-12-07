/*
 * lolcore — our own path, error, language and geometry types.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "platform/lol_types.h"

#include <cstring>

namespace lol {

// ---------------------------------------------------------------------------
// Path
// ---------------------------------------------------------------------------

void Path::_rewriteSeparator(char separator) {
	std::string result;
	result.reserve(_str.str().size());

	for (const char c : _str.str()) {
		if (c == '/' || c == '\\')
			result += separator;
		else
			result += c;
	}

	_str = String(result.c_str());
}

String Path::toString(char separator) const {
	if (separator == '/')
		return _str;
	String out = _str;
	for (size_t i = 0; i < out.str().size(); ++i) {
		if (out.str()[i] == '/')
			out.str()[i] = separator;
	}
	return out;
}

void Path::appendInPlace(const Path &other) {
	const String &s = other._str;
	if (s.empty())
		return;
	if (_str.empty()) {
		_str = s;
		return;
	}
	if (_str.str()[_str.size() - 1] == '/')
		_str.append(s);
	else {
		_str.append("/");
		_str.append(s);
	}
}

void Path::appendInPlace(const String &other) {
	appendInPlace(Path(other));
}

void Path::appendNameInPlace(const String &other) {
	_str.append(other);
}

void Path::joinInPlace(const Path &other) {
	const String &s = other._str;
	if (s.empty())
		return;
	if (_str.empty()) {
		_str = s;
		return;
	}
	if (_str.str()[_str.size() - 1] != '/')
		_str.append("/");
	// A leading separator on the joined part would double up.
	if (!s.empty() && s.str()[0] == '/')
		_str.append(s.str().substr(1));
	else
		_str.append(s);
}

String Path::baseName() const {
	const size_t pos = _str.str().rfind('/');
	if (pos == std::string::npos)
		return _str;
	return _str.substr((uint32_t)(pos + 1));
}

Path Path::getParent() const {
	const size_t pos = _str.str().rfind('/');
	if (pos == std::string::npos)
		return Path();
	return Path(_str.substr(0, (uint32_t)pos));
}

Path Path::join(const Path &other) const {
	Path result(*this);
	result.joinInPlace(other);
	return result;
}

bool Path::equalsIgnoreCase(const Path &other) const {
	return _str.equalsIgnoreCase(other._str);
}

// ---------------------------------------------------------------------------
// Language
// ---------------------------------------------------------------------------

const char *getLanguageCode(Language lang) {
	switch (lang) {
	case kLanguageEnglish: return "en";
	case kLanguageFrench: return "fr";
	case kLanguageGerman: return "de";
	case kLanguageJapanese: return "ja";
	case kLanguageChineseTraditional: return "zh";
	case kLanguageRussian: return "ru";
	case kLanguageSpanish: return "es";
	case kLanguageItalian: return "it";
	case kLanguageHebrew: return "he";
	case kLanguageCzech: return "cs";
	case kLanguagePolish: return "pl";
	default: return "en";
	}
}

RenderMode parseRenderMode(const char *name) {
	if (!name)
		return kRenderDefault;

	if (!strcmp(name, "vga"))
		return kRenderVGA;
	if (!strcmp(name, "cga"))
		return kRenderCGA;
	if (!strcmp(name, "ega"))
		return kRenderEGA;

	return kRenderDefault;
}

Language parseLanguage(const String &code) {
	return parseLanguage(code.c_str());
}

RenderMode parseRenderMode(const String &name) {
	return parseRenderMode(name.c_str());
}

Language parseLanguage(const char *code) {
	if (!code)
		return kLanguageInvalid;
	if (!strcmp(code, "fr")) return kLanguageFrench;
	if (!strcmp(code, "de")) return kLanguageGerman;
	if (!strcmp(code, "ja")) return kLanguageJapanese;
	if (!strcmp(code, "zh")) return kLanguageChineseTraditional;
	if (!strcmp(code, "ru")) return kLanguageRussian;
	if (!strcmp(code, "es")) return kLanguageSpanish;
	if (!strcmp(code, "it")) return kLanguageItalian;
	if (!strcmp(code, "he")) return kLanguageHebrew;
	if (!strcmp(code, "cs")) return kLanguageCzech;
	if (!strcmp(code, "pl")) return kLanguagePolish;
	if (!strcmp(code, "en")) return kLanguageEnglish;
	return kLanguageInvalid;
}

} // namespace lol
